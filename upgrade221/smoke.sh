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
expect audio 'Podcast' 'AI Phone' 'Shadowing' 'كتب مسموعة' 'دفتر صوتي'
tap audio 'Podcast'
capture podcast
expect podcast 'الاستماع الطويل' 'Einheit 1' 'فتح الحلقة'
tap podcast 'فتح الحلقة'
capture long-player
expect long-player 'الشريط البشري الكامل' 'نزّل التسجيل أولًا'
adb shell input keyevent 4
sleep 1
adb shell input keyevent 4
sleep 1
capture audio2
tap audio2 'Shadowing'
capture shadow
expect shadow 'Shadowing Studio Pro' 'البطيء' 'المتزامن' 'التكرار'
tap shadow 'ابدأ البطيء'
capture slow-list
tap slow-list 'فتح التدريب'
capture slow
expect slow '0.75×' 'Guten Morgen'
adb logcat -c
tap slow 'تشغيل / إيقاف مؤقت'
sleep 2
adb logcat -d -s KhutwaSpeak:I '*:S' > ui-results/playback.log
grep -q 'reference playback started' ui-results/playback.log
echo 'PASS: local human reference started'
adb shell input keyevent 4
sleep 1
adb shell input keyevent 4
sleep 1
capture audio3
tap audio3 'دفتر صوتي'
capture notebook
expect notebook 'الدفتر الصوتي' 'لا توجد تسجيلات محفوظة'
adb shell input keyevent 4
sleep 1
adb shell input keyevent 4
sleep 1
capture audio4
tap audio4 'AI Phone'
capture phone
expect phone 'AI Phone' 'HTTPS' 'بدء مكالمة تجريبية'
tap phone 'بدء مكالمة تجريبية'
capture phone-blocked
expect phone-blocked 'أدخل رابط HTTPS'
adb shell input keyevent 4
sleep 1
capture audio5
tap audio5 'كتب مسموعة'
capture books
expect books 'الكتب المسموعة' 'Märchen 1'
adb shell wm size reset
adb shell wm density reset
