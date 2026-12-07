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
query=sys.argv[2]
matched=[n for n in nodes if n.get('text')==query or n.get('content-desc')==query]
if not matched:matched=[n for n in nodes if query in n.get('text','') or query in n.get('content-desc','')]
assert matched,(query,'not found')
matched.sort(key=lambda n:n.get('clickable')!='true')
x1,y1,x2,y2=map(int,re.findall(r'\d+',matched[0].get('bounds')))
assert x2>x1 and y2>y1,(query,'empty bounds')
print((x1+x2)//2,(y1+y2)//2)
PY
)"
  adb shell input tap $xy
  sleep 1
}
assert_home(){
  python3 - "$1" <<'PY'
import xml.etree.ElementTree as E,sys
nodes=list(E.parse('ui-results/'+sys.argv[1]+'.xml').iter('node'))
s=' '.join(n.get('text','')+' '+n.get('content-desc','') for n in nodes)
for t in ['مرحبًا بك في خطوة','تابع التعلّم','هدف اليوم','للمراجعة','تعلّم','راجع','استمع','الرئيسية','مساري','المكتبة','الأدوات']:
 assert t in s,(t,'not visible')
assert not any(n.get('class')=='android.widget.ScrollView' and n.get('scrollable')=='true' for n in nodes),('home scrolls',sys.argv[1])
print('PASS: all compact home controls visible without scrolling',sys.argv[1])
PY
}
capture home-360x760
assert_home home-360x760
tap home-360x760 الأدوات
capture tools
python3 - <<'PY'
import xml.etree.ElementTree as E
s=' '.join(n.get('text','')+' '+n.get('content-desc','') for n in E.parse('ui-results/tools.xml').iter('node'))
for v in ['خرائط ذهنية','اختبارات','النطق','الكاميرا','خطتي','دفتري','درّس','المصادر']:assert v in s,(v,'missing')
print('PASS: eight illustrated bilingual tools visible')
PY
tap tools مساري
capture path
python3 - <<'PY'
import xml.etree.ElementTree as E
s=' '.join(n.get('text','') for n in E.parse('ui-results/path.xml').iter('node'))
for v in ['مسار تعلّمي الألمانية','الوحدة 1','التعارف']:assert v in s,(v,'missing')
print('PASS: real grouped study path visible')
PY
tap path الرئيسية
capture home-before-lesson
tap home-before-lesson 'تابع التعلّم'
capture lesson
tap lesson 'خريطة ذهنية · افهم وتذكّر'
sleep 2
capture map
python3 - <<'PY'
import xml.etree.ElementTree as E
s=' '.join(n.get('text','')+' '+n.get('content-desc','') for n in E.parse('ui-results/map.xml').iter('node'))
for v in ['التعارف','التحية','الاسم','العمر','الجنسية','العمل']:assert v in s,(v,'missing')
print('PASS: five-node introduction mind map visible')
PY
tap map الاسم
capture map-selected
python3 - <<'PY'
import xml.etree.ElementTree as E
s=' '.join(n.get('text','') for n in E.parse('ui-results/map-selected.xml').iter('node'))
assert 'Ich heiße Samir.' in s
print('PASS: mind-map node opens authentic examples')
PY
adb shell am force-stop app.khutwa.deutsch.lernen
adb shell wm size 780x1688
adb shell am start -W -n app.khutwa.deutsch.lernen/.MainActivity
sleep 3
capture home-390x844
assert_home home-390x844
adb shell wm size reset
adb shell wm density reset
adb logcat -d -t 1000 > ui-results/logcat.txt
