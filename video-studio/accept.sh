#!/usr/bin/env bash
set -euo pipefail
mkdir -p ui-results
trap 'adb logcat -d -t 3500 > ui-results/device.log || true' EXIT
adb install -r "$(find apk -name '*.apk' -type f | head -1)"
adb shell settings put system font_scale 1.0
adb shell wm size 720x1520
adb shell wm density 320
adb shell input keyevent KEYCODE_WAKEUP
adb shell wm dismiss-keyguard
adb shell am start -W -n app.khutwa.deutsch.lernen/.MainActivity
sleep 3
# Capture the actual app, never a system dialog. Recover just the known external Pixel Launcher ANR.
capture(){
 local out="$1" i state
 for i in $(seq 1 9); do
  if adb shell uiautomator dump /sdcard/khutwa-studio.xml >/dev/null 2>&1 && adb pull /sdcard/khutwa-studio.xml "ui-results/$out.xml" >/dev/null 2>&1; then
   adb exec-out screencap -p > "ui-results/$out.png"
   state="$(python3 - "ui-results/$out.xml" <<'PY'
import sys,re,xml.etree.ElementTree as E
nodes=list(E.parse(sys.argv[1]).iter('node'))
if any(n.get('package')=='app.khutwa.deutsch.lernen' for n in nodes):print('ready')
elif any(n.get('package')=='android' and n.get('text')=="Pixel Launcher isn't responding" for n in nodes):
 n=next((n for n in nodes if n.get('resource-id')=='android:id/aerr_close'),None)
 if n is not None:
  b=list(map(int,re.findall(r'\d+',n.get('bounds',''))))
  if len(b)==4:print('launcher',(b[0]+b[2])//2,(b[1]+b[3])//2)
  else:print('blocked')
 else:print('blocked')
else:print('blocked')
PY
)"
   if [[ "$state" == ready ]]; then return 0
   elif [[ "$out" == home && "$state" == launcher\ * ]];then adb shell input tap ${state#launcher };adb shell am start -W -n app.khutwa.deutsch.lernen/.MainActivity;fi
  fi
  sleep 2
 done
 echo "FAIL: inaccessible app tree $out";return 1
}
xy(){
 python3 - "$1" "$2" <<'PY'
import sys,re,xml.etree.ElementTree as E
nodes=list(E.parse('ui-results/'+sys.argv[1]+'.xml').iter('node'));q=sys.argv[2]
hits=[n for n in nodes if q in (n.get('text',''),n.get('content-desc',''))]
if not hits:hits=[n for n in nodes if q in n.get('text','') or q in n.get('content-desc','')]
for n in hits:
 b=list(map(int,re.findall(r'\d+',n.get('bounds',''))))
 if len(b)==4 and b[2]>b[0] and b[3]>b[1]:print((b[0]+b[2])//2,(b[1]+b[3])//2);sys.exit(0)
sys.exit(1)
PY
}
tap(){ local pt;pt="$(xy "$1" "$2")";adb shell input tap $pt;sleep 1; }
seek(){ local tag="$1" q="$2" i;for i in $(seq 0 12);do capture "$tag-$i";if xy "$tag-$i" "$q" >/dev/null;then tap "$tag-$i" "$q";return;fi;adb shell input swipe 350 1120 350 420 400;sleep 1;done;echo "FAIL: could not find $q";exit 1; }
capture home
tap home 'الأدوات'
seek tool 'الإعدادات وحفظ تقدمك'
seek settings 'استوديو خطوة · صناعة الفيديو'
capture studio
grep -q 'استوديو خطوة' ui-results/studio.xml
# Switch to a deliberately explicit music-only render to exercise real AVC/AAC output
# without pretending emulator TTS voice packs are installed.
seek mode 'نمط التعليق الصوتي'
capture voices
tap voices 'موسيقى فقط — دون تعليق صوتي'
capture chosen
seek generate 'إنشاء ومعاينة الفيديو'
for i in $(seq 1 150); do
 adb logcat -d -s KhutwaVideoStudio:I '*:S' > ui-results/studio.log
 if grep -q 'MP4 verified video=720x1280 audio=AAC' ui-results/studio.log;then break;fi
 if grep -q 'تعذّر إنشاء الفيديو' ui-results/studio.log;then cat ui-results/studio.log;exit 1;fi
 sleep 2
done
grep -q 'MP4 verified video=720x1280 audio=AAC' ui-results/studio.log
sleep 4
adb logcat -d -s KhutwaVideoStudio:I '*:S' > ui-results/studio.log
grep -q 'preview prepared duration_ms=' ui-results/studio.log
grep -q 'preview playback position_ms=' ui-results/studio.log
capture ready
file="$(adb shell run-as app.khutwa.deutsch.lernen ls cache | tr -d '\r' | grep '^khutwa-studio-.*\.mp4$' | head -1)"
test -n "$file"
adb exec-out run-as app.khutwa.deutsch.lernen cat "cache/$file" > ui-results/preview.mp4
ffprobe -v error -show_streams -show_format -of json ui-results/preview.mp4 > ui-results/ffprobe.json
python3 - <<'PY'
import json
f=json.load(open('ui-results/ffprobe.json'))
v=next(s for s in f['streams'] if s['codec_type']=='video')
a=next(s for s in f['streams'] if s['codec_type']=='audio')
assert (v['width'],v['height'],v['codec_name'])==(720,1280,'h264'),v
assert a['codec_name']=='aac' and int(a['sample_rate'])==48000,a
assert 30<float(f['format']['duration'])<55,f['format']
assert float(a['duration'])>30
print('PASS: native MP4 + AAC track')
PY
ffmpeg -hide_banner -i ui-results/preview.mp4 -vn -af volumedetect -f null - 2> ui-results/levels.log
python3 - <<'PY'
import re
s=open('ui-results/levels.log').read()
m=re.search(r'max_volume:\s*(-?\d+(?:\.\d+)?) dB',s);assert m and float(m[1])>-45,s
print('PASS: decoded audio is non-silent:',m[1])
PY
echo "PASS: internal owner route, editor, AVC/AAC export, decoded soundtrack, actual preview playback"
