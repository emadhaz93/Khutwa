#!/usr/bin/env bash
set -euo pipefail
mkdir -p ui-results
trap 'adb logcat -d -t 2500 > ui-results/device.log || true' EXIT
adb install -r "$(find apk -name '*.apk' -type f | head -1)"
adb shell settings put system font_scale 1.0
adb shell wm size 720x1520
adb shell wm density 320
adb shell input keyevent KEYCODE_WAKEUP
adb shell wm dismiss-keyguard
adb shell am start -W -n app.khutwa.deutsch.lernen/.MainActivity
sleep 3
capture(){
 local out="$1"
 adb exec-out screencap -p > "ui-results/$out.png"
 for i in $(seq 1 5); do
   adb shell rm -f /sdcard/khutwa.xml
   if adb shell uiautomator dump /sdcard/khutwa.xml >"ui-results/$out-dump.log" 2>&1 && adb pull /sdcard/khutwa.xml "ui-results/$out.xml" >/dev/null 2>&1 && python3 -c 'import xml.etree.ElementTree as E,sys; assert len(list(E.parse(sys.argv[1]).iter("node")))>0' "ui-results/$out.xml";then return 0;fi
   sleep 2
 done
 adb shell dumpsys activity activities > "ui-results/$out-activity.log"
 return 1
}
tap(){
 local xy
 xy="$(python3 - "$1" "$2" <<'PY'
import xml.etree.ElementTree as E,re,sys
nodes=list(E.parse('ui-results/'+sys.argv[1]+'.xml').iter('node'));q=sys.argv[2]
matched=[n for n in nodes if q==n.get('text','') or q==n.get('content-desc','')]
if not matched:matched=[n for n in nodes if q in n.get('text','') or q in n.get('content-desc','')]
assert matched,(q,'not visible')
matched.sort(key=lambda n:n.get('clickable')!='true')
x1,y1,x2,y2=map(int,re.findall(r'\d+',matched[0].get('bounds')))
assert x2>x1 and y2>y1,(q,'empty bounds')
print((x1+x2)//2,(y1+y2)//2)
PY
)"
 adb shell input tap $xy
 sleep 1
}
expect(){
 python3 - "$@" <<'PY'
import xml.etree.ElementTree as E,sys
s=' '.join(n.get('text','')+' '+n.get('content-desc','') for n in E.parse('ui-results/'+sys.argv[1]+'.xml').iter('node'))
for q in sys.argv[2:]:assert q in s,(sys.argv[1],q)
print('PASS:',sys.argv[1],sys.argv[2:])
PY
}
case "${1:-}" in
  journey)
    capture home
    expect home 'درس اليوم' 'تابع التعلّم' 'خطتك اليوم' 'مهارة اليوم'
    tap home 'تابع التعلّم'
    capture lesson
    expect lesson 'التعارف'
    adb shell input keyevent 4
    sleep 1
    capture home2
    tap home2 'استمع'
    capture hub
    expect hub 'استمع وتحدّث' 'افتح المشغل' 'Podcast' 'Shadowing' 'كتب مسموعة'
    tap hub 'افتح المشغل'
    capture player
    expect player '87 تسجيلًا بشريًا' 'تشغيل' 'إخفاء المعنى'
    adb shell input keyevent 4
    sleep 1
    capture hub2
    tap hub2 'مكالمة تدريبية'
    capture call
    expect call 'مكالمة خطوة' 'بدء المكالمة التدريبية' 'المحادثة السحابية الحرة غير مفعّلة'
    python3 - <<'PY'
import xml.etree.ElementTree as E
s=' '.join(n.get('text','')+' '+n.get('content-desc','') for n in E.parse('ui-results/call.xml').iter('node'))
assert 'your-server.example' not in s and 'رمز دخول الخادم (' not in s
print('PASS: no server fields on student call')
PY
    ;;
  audio)
    # Disable connectivity to prove bundled playback is independent of downloads.
    adb shell svc wifi disable
    adb shell svc data disable
    capture home
    tap home 'استمع'
    capture hub
    tap hub 'كتب مسموعة'
    capture books
    expect books 'مكتبة خطوة المسموعة' 'Rotkäppchen' 'متاح دون إنترنت'
    tap books 'استمع إلى الكتاب'
    capture book
    expect book 'Rotkäppchen' 'تشغيل الكتاب'
    adb logcat -c
    tap book 'تشغيل الكتاب'
    for i in $(seq 1 12);do
      adb logcat -d -s KhutwaBook:D '*:S' > ui-results/audio.log
      if grep -q 'human audiobook playback started' ui-results/audio.log;then break;fi
      sleep 2
    done
    grep -q 'human audiobook playback started' ui-results/audio.log
    sleep 5
    adb exec-out screencap -p > ui-results/playing.png
    # Use coordinates from the unchanged play control before capturing the paused tree.
    tap book 'تشغيل الكتاب'
    capture paused
    expect paused 'متوقف مؤقتًا' 'متابعة'
    adb logcat -d -s KhutwaBook:D '*:S' > ui-results/audio.log
    python3 - <<'PY'
import re
s=open('ui-results/audio.log').read()
positions=[int(x) for x in re.findall(r'KhutwaBook: position_ms=(\d+)',s)]
p=re.search(r'paused position_ms=(\d+)',s)
assert len(positions)>=2 and positions[-1]-positions[0]>=1000,positions
assert p and int(p.group(1))>0,p
print('PASS: elapsed audio advanced',positions,'pause',p.group(1))
PY
    tap paused 'متابعة'
    sleep 4
    adb exec-out screencap -p > ui-results/resumed.png
    tap paused 'متابعة'
    capture paused2
    expect paused2 'متوقف مؤقتًا'
    adb logcat -d -s KhutwaBook:D '*:S' > ui-results/audio.log
    python3 - <<'PY'
import re
s=open('ui-results/audio.log').read()
p=[int(x) for x in re.findall(r'paused position_ms=(\d+)',s)]
r=[int(x) for x in re.findall(r'resumed position_ms=(\d+)',s)]
assert len(p)>=2 and len(r)>=1 and p[-1]-p[0]>=1000,(p,r)
print('PASS: actual pause and resume advanced',p)
PY
    adb shell input keyevent 4
    sleep 1
    capture books2
    expect books2 'تابع استماعك' 'متابعة الكتاب'
    ;;
  reader)
    adb shell svc wifi disable
    adb shell svc data disable
    capture home
    tap home 'المكتبة'
    capture library
    expect library 'مكتبة خطوة' '25 ملف PDF'
    adb shell input swipe 350 1150 350 380 350
    capture shelf
    tap shelf 'فتح الملف'
    sleep 3
    capture reader
    expect reader 'قارئ خطوة' 'صفحة 1 من'
    adb logcat -d -s KhutwaReader:I '*:S' > ui-results/reader.log
    grep -q 'rendered page 0' ui-results/reader.log
    tap reader 'التالي'
    sleep 3
    capture reader2
    expect reader2 'صفحة 2 من'
    adb logcat -d -s KhutwaReader:I '*:S' > ui-results/reader.log
    grep -q 'rendered page 1' ui-results/reader.log
    adb shell input keyevent 4
    sleep 1
    capture shelf2
    # Scroll to first PDF again if the previous view was repainted.
    adb shell input swipe 350 350 350 1160 350
    adb shell input swipe 350 1150 350 380 350
    capture reopen
    tap reopen 'فتح الملف'
    sleep 3
    capture restored
    expect restored 'صفحة 2 من'
    echo 'PASS: offline PDF render, navigation and persisted bookmark'
    ;;
  *) echo 'unknown suite' >&2;exit 2;;
esac
adb shell wm size reset
adb shell wm density reset
