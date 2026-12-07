#!/usr/bin/env bash
set -euo pipefail
mkdir -p ui-results
apk="$(find apk -name '*.apk' -type f | head -1)"
test -n "$apk"
adb install -r "$apk"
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
expect home 'تابع التعلّم' 'إجراءات سريعة'
tap home 'استمع'
capture audio
expect audio 'استوديو الاستماع' 'Speak & Live'
tap audio 'Speak & Live'
capture speak
expect speak 'Podcast' 'Shadowing' 'الإملاء الصوتي'
tap speak 'Podcast'
capture episodes
expect episodes 'التحية والتعارف' 'فتح التدريب'
tap episodes 'فتح التدريب'
capture episode
expect episode 'التحية والتعارف' 'Guten Morgen, Herr Becker.' 'تشغيل / إيقاف مؤقت'
adb logcat -c
tap episode 'تشغيل / إيقاف مؤقت'
sleep 2
adb logcat -d -s KhutwaSpeak:I '*:S' > ui-results/playback.log
grep -q 'reference playback started' ui-results/playback.log
echo 'PASS: reference audio prepared and started (not acoustic quality test)'
adb shell input keyevent 4
sleep 1
capture speak2
tap speak2 'Shadowing'
capture shadow-list
tap shadow-list 'فتح التدريب'
capture shadow
expect shadow 'التحية والتعارف' 'تشغيل / إيقاف مؤقت'
# verify local recording permission UI, without asserting acoustic or mic quality
adb shell pm grant app.khutwa.deutsch.lernen android.permission.RECORD_AUDIO
adb shell input swipe 350 1100 350 400 350
capture shadow-scroll
expect shadow-scroll 'ابدأ التسجيل مع المرجع' 'استمع إلى تسجيلك'
adb shell input keyevent 4
sleep 1
capture speak3
tap speak3 'الإملاء الصوتي'
capture dictation-list
tap dictation-list 'فتح التدريب'
capture dictation
expect dictation 'استمع أولًا' 'النص مخفي'
adb shell input keyevent 4
sleep 1
capture speak4
adb shell input swipe 350 1100 350 400 350
capture speak-bottom
tap speak-bottom 'Khutwa Live'
capture live
expect live 'المحادثة الحرة غير متاحة بعد'
adb shell wm size reset
adb shell wm density reset
