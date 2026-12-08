#!/usr/bin/env bash
set -euo pipefail
mkdir -p ui-results
adb install -r "$(find apk -name '*.apk' -type f | head -1)"
adb shell settings put system font_scale 1.0
adb shell wm size 720x1520
adb shell wm density 320
adb shell am start -W -n app.khutwa.deutsch.lernen/.MainActivity
sleep 2
capture(){
 adb shell uiautomator dump /sdcard/khutwa.xml >/dev/null
 adb pull /sdcard/khutwa.xml "ui-results/$1.xml" >/dev/null
 adb exec-out screencap -p > "ui-results/$1.png"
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
assert x2>x1 and y2>y1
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
capture home
tap home 'استمع'
capture audio
expect audio 'Podcast' 'AI Phone' 'Shadowing' 'كتب مسموعة'
tap audio 'AI Phone'
capture phone
expect phone 'مكالمة خطوة' 'بدء المكالمة التدريبية' 'المحادثة السحابية الحرة غير مفعّلة'
python3 - <<'PY'
import xml.etree.ElementTree as E
nodes=list(E.parse('ui-results/phone.xml').iter('node'))
s=' '.join(n.get('text','')+' '+n.get('content-desc','') for n in nodes)
assert 'your-server.example' not in s and 'رمز دخول الخادم (' not in s
print('PASS: student phone has no server fields')
PY
adb shell input keyevent 4
sleep 1
capture audio2
tap audio2 'كتب مسموعة'
capture books
expect books 'مكتبة خطوة المسموعة' 'Rotkäppchen' 'متاح دون إنترنت' 'استمع إلى الكتاب'
tap books 'استمع إلى الكتاب'
capture player
expect player 'Rotkäppchen' 'جاهز للاستماع دون إنترنت' 'تشغيل الكتاب'
adb logcat -c
tap player 'تشغيل الكتاب'
# Allow a bounded prepare period, and always preserve diagnostics before assertions.
for i in $(seq 1 12); do
  adb logcat -d -s KhutwaBook:I '*:S' > ui-results/book-playback.log
  if grep -q 'human audiobook playback started' ui-results/book-playback.log; then break; fi
  sleep 2
done
capture playback
adb logcat -d -t 1800 > ui-results/device.log
expect playback 'جارٍ الاستماع' 'إيقاف مؤقت'
adb logcat -d -s KhutwaBook:I '*:S' > ui-results/book-playback.log
grep -q 'human audiobook playback started' ui-results/book-playback.log
echo 'PASS: actual original audiobook asset played in native activity'
tap playback 'إيقاف مؤقت'
capture paused
expect paused 'متوقف مؤقتًا' 'متابعة'
adb shell input keyevent 4
sleep 1
capture books2
adb shell input swipe 350 1220 350 300 400
adb shell input swipe 350 1220 350 300 400
capture books-bottom
expect books-bottom 'Bergkristall' 'تنزيل داخل التطبيق'
adb shell input keyevent 4
sleep 1
capture audio3
expect audio3 'Podcast' 'Shadowing'
adb shell wm size reset
adb shell wm density reset
