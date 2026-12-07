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
capture home-360x760
python3 - <<'PY'
import xml.etree.ElementTree as E,re
r=E.parse('ui-results/home-360x760.xml')
nodes=list(r.iter('node'))
for title in ['تابع التعلّم','هدف اليوم','بطاقات للمراجعة','تعلّم','راجع','استمع','الرئيسية','مساري','المكتبة','الأدوات']:
    found=[n for n in nodes if title in n.get('text','') or title in n.get('content-desc','')]
    assert found,('not visible',title)
for n in nodes:
    if n.get('class')=='android.widget.ScrollView':
        assert n.get('scrollable')=='false',('home unexpectedly scrollable',n.attrib)
print('PASS: compact home fits 360x760 dp at default font scale')
PY
tap(){
  local xy
  xy="$(python3 - "$1" "$2" <<'PY'
import xml.etree.ElementTree as E,re,sys
nodes=[n for n in E.parse('ui-results/'+sys.argv[1]+'.xml').iter('node') if n.get('text')==sys.argv[2] and n.get('clickable')=='true']
assert nodes,(sys.argv[2], 'not clickable')
x1,y1,x2,y2=map(int,re.findall(r'\d+',nodes[-1].get('bounds')))
print((x1+x2)//2,(y1+y2)//2)
PY
)"
  adb shell input tap $xy
  sleep 1
}
tap home-360x760 الأدوات
capture tools
python3 - <<'PY'
import xml.etree.ElementTree as E
r=E.parse('ui-results/tools.xml')
s=' '.join((n.get('text','')+' '+n.get('content-desc','')) for n in r.iter('node'))
assert 'أدوات خطوة' in s and 'خرائط ذهنية' in s and 'دفتري' in s
print('PASS: separate tools hub opens and notebook remains reachable')
PY
tap tools مساري
capture path
python3 - <<'PY'
import xml.etree.ElementTree as E
r=E.parse('ui-results/path.xml')
s=' '.join(n.get('text','') for n in r.iter('node'))
assert 'مسار A1' in s and 'التعارف' in s
print('PASS: separate lesson path opens')
PY
tap path الرئيسية
adb shell wm size 780x1688
sleep 2
capture home-390x844
python3 - <<'PY'
import xml.etree.ElementTree as E
r=E.parse('ui-results/home-390x844.xml')
assert not any(n.get('class')=='android.widget.ScrollView' and n.get('scrollable')=='true' for n in r.iter('node'))
print('PASS: home fits 390x844 dp')
PY
adb shell wm size reset
adb shell wm density reset
