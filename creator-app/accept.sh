#!/usr/bin/env bash
set -euo pipefail
mkdir -p creator-results
trap 'adb logcat -d -t 3500 > creator-results/device.log || true' EXIT
adb install -r "$(find creator-apk -name '*.apk' -type f | head -1)"
adb shell settings put system font_scale 1.0
adb shell wm size 720x1520
adb shell wm density 320
adb shell input keyevent KEYCODE_WAKEUP
adb shell wm dismiss-keyguard
adb shell am start -W -n app.khutwa.creator/app.khutwa.deutsch.lernen.VideoStudioActivity
sleep 3

capture(){
  local name="$1"
  adb shell uiautomator dump /sdcard/creator.xml >/dev/null
  adb pull /sdcard/creator.xml "creator-results/$name.xml" >/dev/null
  adb exec-out screencap -p > "creator-results/$name.png"
}
xy(){
  python3 - "$1" "$2" <<'PY'
import re,sys,xml.etree.ElementTree as E
nodes=list(E.parse('creator-results/'+sys.argv[1]+'.xml').iter('node')); q=sys.argv[2]
for n in nodes:
    if q in (n.get('text',''),n.get('content-desc','')) or q in n.get('text',''):
        b=list(map(int,re.findall(r'\d+',n.get('bounds',''))))
        if len(b)==4 and b[2]>b[0] and b[3]>b[1]: print((b[0]+b[2])//2,(b[1]+b[3])//2);sys.exit()
sys.exit(1)
PY
}
tap(){ local p; p="$(xy "$1" "$2")"; adb shell input tap $p; sleep 1; }
seek(){ local tag="$1" q="$2"; for i in $(seq 0 12); do capture "$tag-$i"; if xy "$tag-$i" "$q" >/dev/null; then tap "$tag-$i" "$q"; return; fi; adb shell input swipe 350 1120 350 420 400; sleep 1; done; exit 1; }
reveal(){ local tag="$1" q="$2"; for i in $(seq 0 12); do capture "$tag-$i"; if xy "$tag-$i" "$q" >/dev/null; then return; fi; adb shell input swipe 350 1120 350 420 400; sleep 1; done; exit 1; }

capture launch
grep -q 'استوديو خطوة' creator-results/launch.xml
seek mode 'نمط التعليق الصوتي'
capture voices
tap voices 'موسيقى فقط — دون تعليق صوتي'
seek generate 'إنشاء ومعاينة الفيديو'
for i in $(seq 1 150); do
  adb logcat -d -s KhutwaVideoStudio:I '*:S' > creator-results/studio.log
  grep -q 'MP4 verified video=720x1280 audio=AAC' creator-results/studio.log && break
  sleep 2
done
grep -q 'MP4 verified video=720x1280 audio=AAC' creator-results/studio.log
sleep 4
reveal ready 'مشاركة'
file="$(adb shell run-as app.khutwa.creator ls cache | tr -d '\r' | grep '^khutwa-studio-.*\.mp4$' | head -1)"
adb exec-out run-as app.khutwa.creator cat "cache/$file" > creator-results/preview.mp4
ffprobe -v error -show_streams -show_format -of json creator-results/preview.mp4 > creator-results/ffprobe.json
python3 - <<'PY'
import json
f=json.load(open('creator-results/ffprobe.json'))
v=next(s for s in f['streams'] if s['codec_type']=='video')
a=next(s for s in f['streams'] if s['codec_type']=='audio')
assert (v['width'],v['height'],v['codec_name'])==(720,1280,'h264')
assert a['codec_name']=='aac' and int(a['sample_rate'])==48000
print('PASS: standalone creator exported AVC/AAC MP4')
PY
