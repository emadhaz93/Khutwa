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
# An accessibility tree from a system overlay is not evidence that the app
# is ready. Only recover the specific external launcher ANR seen in CI;
# a Khutwa crash/ANR or any other dialog must remain a test failure.
inspect_tree(){
 python3 - "$1" "$2" <<'PY'
import re,sys,xml.etree.ElementTree as E
nodes=list(E.parse(sys.argv[1]).iter('node'))
pkg='app.khutwa.deutsch.lernen'
app=[n for n in nodes if n.get('package')==pkg]
labels=' '.join(n.get('text','')+' '+n.get('content-desc','') for n in app)
if app and (sys.argv[2]!='home' or all(q in labels for q in ('درس اليوم','المكتبة','تابع التعلّم'))):
    print('ready')
elif sys.argv[2]=='home' and any(n.get('package')=='android' and n.get('text')=="Pixel Launcher isn't responding" for n in nodes):
    close=next((n for n in nodes if n.get('package')=='android' and n.get('resource-id')=='android:id/aerr_close'),None)
    if close is not None:
        b=list(map(int,re.findall(r'\d+',close.get('bounds',''))))
        if len(b)==4 and b[2]>b[0] and b[3]>b[1]:
            print('launcher', (b[0]+b[2])//2, (b[1]+b[3])//2)
            sys.exit(0)
    print('blocked')
else:
    print('blocked')
PY
}
capture(){
 local out="$1" state recovery=0 attempts=5 i
 if [[ "$out" == home ]];then attempts=12;fi
 for i in $(seq 1 "$attempts"); do
   adb shell rm -f /sdcard/khutwa.xml
   if adb shell uiautomator dump /sdcard/khutwa.xml >"ui-results/$out-dump.log" 2>&1 && adb pull /sdcard/khutwa.xml "ui-results/$out.xml" >/dev/null 2>&1;then
     adb exec-out screencap -p > "ui-results/$out.png"
     state="$(inspect_tree "ui-results/$out.xml" "$out")" || state=blocked
     if [[ "$state" == ready ]];then return 0;fi
     cp "ui-results/$out.xml" "ui-results/$out-blocked-$i.xml"
     cp "ui-results/$out.png" "ui-results/$out-blocked-$i.png"
     if [[ "$state" == launcher\ * && "$recovery" -lt 2 ]];then
       recovery=$((recovery+1))
       echo "External Pixel Launcher ANR at startup; recovery $recovery/2 (not a Khutwa test pass)"
       adb shell input tap ${state#launcher }
       sleep 2
       adb shell am start -W -n app.khutwa.deutsch.lernen/.MainActivity
     fi
   fi
   sleep 2
 done
 adb exec-out screencap -p > "ui-results/$out-final.png"
 adb shell dumpsys activity activities > "ui-results/$out-activity.log"
 echo "FAIL: Khutwa UI not ready for $out after $attempts attempts" >&2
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
    expect lesson 'التعارف' 'الخطوة 1 من 4'
    tap lesson 'الشرح'
    capture explanation
    expect explanation 'الخطوة 2 من 4'
    adb shell input keyevent 4
    sleep 1
    capture home2
    # The new daily quiz is real: navigate to it, answer, and verify feedback
    # and the next question, not just the presence of a decorative button.
    adb shell input swipe 350 1120 350 420 350
    capture daily_entry
    expect daily_entry 'اختبار اليوم'
    tap daily_entry 'اختبار اليوم'
    capture daily_first
    expect daily_first 'اختبار اليوم الفردي' 'السؤال 1 من 5'
    answer="$(python3 - <<'PY'
import xml.etree.ElementTree as E,re
nodes=list(E.parse('ui-results/daily_first.xml').iter('node'))
marker=next(i for i,n in enumerate(nodes) if 'السؤال 1 من 5' in n.get('text',''))
nav={'الرئيسية','مساري','استمع','المكتبة','الأدوات'}
opts=[n for n in nodes[marker+1:] if n.get('package')=='app.khutwa.deutsch.lernen' and n.get('clickable')=='true' and n.get('text') and n.get('text') not in nav]
assert len(opts)>=2,'daily question answer options missing'
b=list(map(int,re.findall(r'\d+',opts[0].get('bounds',''))))
assert len(b)==4 and b[2]>b[0] and b[3]>b[1]
print((b[0]+b[2])//2,(b[1]+b[3])//2)
PY
)"
    adb shell input tap $answer
    sleep 1
    capture daily_second
    expect daily_second 'السؤال 2 من 5'
    python3 - <<'PY'
import xml.etree.ElementTree as E
s=' '.join(n.get('text','') for n in E.parse('ui-results/daily_second.xml').iter('node'))
assert 'إجابة صحيحة' in s or 'الإجابة الصحيحة:' in s,'no answer feedback'
print('PASS: real level-specific quiz answer and feedback')
PY
    adb shell input keyevent 4
    sleep 1
    capture after_daily
    tap after_daily 'استمع'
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
