#!/usr/bin/env bash
set -euo pipefail
mkdir -p ui-results
apk="$(find apk -name '*.apk' -type f | head -1)"
test -n "$apk"
adb install -r "$apk"
adb shell settings put system font_scale 1.0
adb shell wm size 720x1520
adb shell wm density 320
adb shell am force-stop app.khutwa.deutsch.lernen
adb shell am start -W -n app.khutwa.deutsch.lernen/.MainActivity
sleep 3
capture(){
  adb shell uiautomator dump /sdcard/khutwa.xml >/dev/null
  adb pull /sdcard/khutwa.xml "ui-results/$1.xml" >/dev/null
  adb exec-out screencap -p > "ui-results/$1.png"
}
tap(){
  local xy
  xy="$(python3 - "$1" "$2" <<'PY'
import xml.etree.ElementTree as E,re,sys
nodes=list(E.parse('ui-results/'+sys.argv[1]+'.xml').iter('node'))
q=sys.argv[2]
matched=[n for n in nodes if n.get('text')==q or n.get('content-desc')==q]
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
nodes=list(E.parse('ui-results/'+sys.argv[1]+'.xml').iter('node'))
s=' '.join(n.get('text','')+' '+n.get('content-desc','') for n in nodes)
for q in sys.argv[2:]:assert q in s,(sys.argv[1],q)
print('PASS:',sys.argv[1],sys.argv[2:])
PY
}
capture home
expect home 'تابع التعلّم' 'هدف اليوم' 'إجراءات سريعة' 'المكتبة' 'الأدوات'
python3 - <<'PY'
import xml.etree.ElementTree as E
assert not any(n.get('class')=='android.widget.ScrollView' and n.get('scrollable')=='true' for n in E.parse('ui-results/home.xml').iter('node'))
print('PASS: compact home at 360x760')
PY
tap home 'هدف اليوم'
capture daily
expect daily 'رفيق خطوة' 'تحدّي اليوم' 'اختبار اليوم' 'كلمة اليوم'
adb shell input keyevent 4
sleep 1
capture home2
# the bottom tab and quick action both reach the new player
tap home2 'استمع'
capture audio
expect audio 'استوديو الاستماع' '87 تسجيلًا بشريًا' 'تشغيل' 'تكرار: لا' 'إخفاء المعنى'
tap audio 'تشغيل'
sleep 1
capture playback
expect playback 'إيقاف مؤقت'
tap playback 'إخفاء المعنى'
capture hidden
expect hidden 'المعنى مخفي للتدريب' 'عرض المعنى'
tap hidden 'تكرار: لا'
capture repeat
expect repeat 'تكرار: نعم'
tap repeat 'المكتبة'
capture library
expect library 'مكتبة خطوة' '25 ملف PDF' 'أوراق العمل' 'المعلم'
tap library 'المعلم'
capture teacher-filter
expect teacher-filter 'المعلم · 7 ملفًا' 'دليل المعلم'
tap teacher-filter 'الأدوات'
capture tools
expect tools 'خرائط ذهنية' 'اختبارات'
tap tools 'خرائط ذهنية'
sleep 2
capture maps
expect maps '22 خريطة ذهنية'
adb shell input keyevent 4
sleep 1
adb shell am force-stop app.khutwa.deutsch.lernen
adb shell wm size 780x1688
adb shell am start -W -n app.khutwa.deutsch.lernen/.MainActivity
sleep 2
capture home-large
expect home-large 'تابع التعلّم' 'إجراءات سريعة'
python3 - <<'PY'
import xml.etree.ElementTree as E
assert not any(n.get('class')=='android.widget.ScrollView' and n.get('scrollable')=='true' for n in E.parse('ui-results/home-large.xml').iter('node'))
print('PASS: compact home at 390x844')
PY
adb shell wm size reset
adb shell wm density reset
adb logcat -d -t 1000 > ui-results/logcat.txt
