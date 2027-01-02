"""Drive only the isolated CI emulator. The installed release contains no test hooks."""
from pathlib import Path
import os
import re
import subprocess
import time
import unicodedata
import xml.etree.ElementTree as ET

PACKAGE = os.environ.get('KHUTWA_TEST_PACKAGE', 'app.khutwa.lina.v07.studio')
ACADEMY_PACKAGES = {'app.khutwa.lina.world.studio', 'app.khutwa.lina.academy.studio', 'app.khutwa.validation.lina'}
MODE = os.environ.get('KHUTWA_TEST_MODE', 'full')
assert MODE in {'full', 'core', 'ocr', 'games', 'media'}, MODE
OUT = Path('evidence')
OUT.mkdir(exist_ok=True)


def adb(*args):
    return subprocess.check_output(['adb', *map(str, args)], timeout=24)


def shell(*args):
    return adb('shell', *args).decode().strip()


def capture(name):
    raw = adb('exec-out', 'screencap', '-p')
    assert raw.startswith(b'\x89PNG') and len(raw) > 4000
    (OUT / (name + '.png')).write_bytes(raw)


def clean(text):
    return ''.join(c for c in unicodedata.normalize('NFC', text)
                   if unicodedata.category(c) not in {'Mn', 'Cf'}).strip()


def nodes(package=PACKAGE):
    shell('uiautomator', 'dump', '/sdcard/view.xml')
    raw = adb('exec-out', 'cat', '/sdcard/view.xml')
    root = ET.fromstring(raw)
    result = []
    for element in root.iter('node'):
        attrs = element.attrib
        if attrs.get('package') != package:
            continue
        label = clean(attrs.get('content-desc') or attrs.get('text') or '')
        bounds = [int(x) for x in re.findall(r'\d+', attrs['bounds'])]
        if label and len(bounds) == 4:
            result.append((label, bounds))
    return result


def locate(needle, *, scroll=False, attempts=8, package=PACKAGE, min_height=1):
    target = clean(needle)
    items = []
    for attempt in range(attempts):
        try:
            items = nodes(package)
        except (subprocess.CalledProcessError, subprocess.TimeoutExpired, ET.ParseError):
            time.sleep(1)
            continue
        for label, (x, y, right, bottom) in sorted(items, key=lambda v: len(v[0])):
            # Ignore clipped slivers of scrolling cards; their center may
            # lie outside the interactive control even if accessibility lists them.
            if target in label and bottom > y and right > x and bottom-y >= min_height:
                print('Found', needle, flush=True)
                return (x + right) // 2, (y + bottom) // 2
        if scroll and items and attempt >= 1:
            shell('input', 'swipe', 370, 1190, 370, 550, 420)
        time.sleep(.6)
    raise AssertionError(f'Cannot locate {needle!r}. Visible controls: {items!r}')


def tap(needle, *, scroll=False, package=PACKAGE, min_height=1):
    shell('input', 'tap', *locate(needle, scroll=scroll, package=package, min_height=min_height))
    time.sleep(.65)


def video_progress(items):
    percentages = [int(m.group(1)) for label, _ in items
                   if (m := re.fullmatch(r'التشغيل:\s*(\d{1,3})[%٪]', label))]
    assert percentages, f'Explicit played-position label unavailable: {items!r}'
    assert all(0 <= p <= 100 for p in percentages), percentages
    assert len(set(percentages)) == 1, percentages
    return percentages[0]


def verify_video():
    # UIAutomator waits for an idle accessibility tree. A short video can
    # finish before the first dump, so verify advancement and completion
    # rather than requiring a transient pause label.
    start = locate('شغل الفيديو', scroll=True)
    initial = video_progress(nodes())
    assert initial == 0, f'Video must initially be at zero: {initial}'
    capture('15-video-before')
    shell('input', 'tap', *start)
    for _ in range(12):
        items = nodes()
        percent = video_progress(items)
        print(f'Offline video playback: {percent}%', flush=True)
        assert not any(clean('حدث خطأ في تشغيل الفيديو') in x[0] or
                       clean('تعذّر تشغيل الفيديو') in x[0] for x in items), items
        if percent == 100 and any(clean('شغل الفيديو') in x[0] for x in items):
            capture('16-video-complete')
            print('Offline video advanced from 0% to 100% and returned to play.', flush=True)
            return
        time.sleep(1)
    raise AssertionError('Video did not complete with the expected play control')


def launch():
    # The release applicationId need not equal the Kotlin namespace.
    # Resolve the exported launcher exactly as Android does.
    result = shell('cmd', 'package', 'resolve-activity', '--brief',
                   '-a', 'android.intent.action.MAIN',
                   '-c', 'android.intent.category.LAUNCHER', PACKAGE)
    matches = [line.strip() for line in result.splitlines()
               if line.strip().startswith(PACKAGE + '/')]
    assert len(matches) == 1, f'Cannot resolve launcher: {result}'
    component = matches[0]
    print('Resolved launcher:', component, flush=True)
    started = shell('am', 'start', '-W', '-n', component)
    print(started, flush=True)
    assert 'Status: ok' in started, started
    time.sleep(2)


def verify_game_city_and_focus():
    # On the CI emulator only, grant the ordinary runtime permission rather
    # than relying on locale-specific Android permission-dialog labels.
    shell('pm', 'grant', PACKAGE, 'android.permission.POST_NOTIFICATIONS')
    tap('تدرّب')
    tap('العالم والألعاب', scroll=True)
    tap('Lina Game City', scroll=True, min_height=60)
    locate('Meine Stadt')
    capture('70-game-city')
    # Exercise the actual shipped map, not just the menu or a test hook.
    tap('Zuhause', min_height=40)
    locate('وصلت إلى المنزل', scroll=True)
    capture('73-city-arrival')
    # Arrival and mission actions are now adjacent; search forward from
    # arrival rather than jumping back across the full map and room list.
    tap('ابدأ جولة البريد', scroll=True, min_height=45)
    # The clue, translation and action now share a single card.
    locate('Hole den Brief zu Hause ab.', scroll=True)
    tap('نفّذ المهمة هنا', scroll=True, min_height=45)
    locate('Hier ist dein Brief!', scroll=True)
    capture('74-city-first-delivery')
    # Return to the map and exercise a wrong destination before the next
    # correct one. The clue must not advance on the wrong destination.
    for _ in range(4):
        shell('input', 'swipe', 370, 490, 370, 1250, 400)
    tap('Spielpark', min_height=40)
    for _ in range(2):
        shell('input', 'swipe', 370, 490, 370, 1250, 400)
    tap('نفّذ المهمة هنا', scroll=True, min_height=45)
    locate('هذا ليس المكان المطلوب', scroll=True)
    capture('75-city-wrong-destination')
    for _ in range(4):
        shell('input', 'swipe', 370, 490, 370, 1250, 400)
    tap('Akademie', min_height=40)
    for _ in range(2):
        shell('input', 'swipe', 370, 490, 370, 1250, 400)
    tap('نفّذ المهمة هنا', scroll=True, min_height=45)
    locate('Danke! Hier ist der nächste Hinweis.', scroll=True)
    capture('76-city-second-delivery')
    # Close and reopen the real screen to verify saved progress.
    shell('input', 'keyevent', 'BACK')
    tap('Lina Game City', scroll=True, min_height=60)
    locate('Gehe zum Radio und frage nach der Nachricht.', scroll=True)
    capture('77-city-resumed')
    for _ in range(4):
        shell('input', 'swipe', 370, 490, 370, 1250, 400)
    tap('سؤال التركيز اليومي', min_height=40)
    locate('تفعيل السؤال اليومي')
    tap('تفعيل السؤال اليومي')
    tap('جرّب إشعارًا الآن', scroll=True)
    locate('أرسلنا سؤالًا تجريبيًا', scroll=True)
    shell('cmd', 'statusbar', 'expand-notifications')
    time.sleep(1)
    systemui='com.android.systemui'
    locate('سؤال تجريبي', package=systemui)
    # Android may show the actions only after expanding the notification.
    try:
        answer=locate('habe',package=systemui,attempts=2)
    except AssertionError:
        x,y=locate('سؤال تجريبي',package=systemui)
        shell('input','swipe',x,y,x,y+220,350)
        answer=locate('habe',package=systemui)
    capture('71-focus-question')
    shell('input','tap',*answer)
    locate('مع ich نقول habe',package=systemui,attempts=6)
    capture('72-focus-correction')
    shell('cmd','statusbar','collapse')
    time.sleep(.7)
    tap('تفعيل السؤال اليومي')
    shell('input','keyevent','BACK')
    shell('input','keyevent','BACK')
    tap('الرئيسية')
    print('Game city and real Android notification action verified.',flush=True)


def verify_camera_sample():
    # The actual production feature renders and recognizes a German sample bitmap.
    tap('تدرّب')
    tap('مكتبة وأدوات', scroll=True)
    tap('Lina Camera', scroll=True, min_height=45)
    tap('جرّب صورة تعليمية جاهزة', scroll=True, min_height=45)
    # Do not repeatedly drive UIAutomator while the bundled native model
    # initializes. Wait for the app's bounded OCR interval, checking the
    # actual device and process rather than issuing blind scrolling events.
    for second in range(7):
        time.sleep(5)
        assert shell('pidof', PACKAGE), 'App process exited during OCR'
        print(f'OCR process responsive after {(second+1)*5}s', flush=True)
    locate('تم استخراج النص', scroll=True, attempts=8)
    locate('Guten Morgen', scroll=True, attempts=12)
    capture('78-camera-native-offline')
    shell('input', 'keyevent', 'BACK')
    print('Bundled native Latin OCR recognized German sample offline.', flush=True)


def verify_media():
    if PACKAGE in ACADEMY_PACKAGES | {'app.khutwa.lina.method.studio'}:
        tap('تدرّب')
        if PACKAGE in {'app.khutwa.lina.academy.studio', 'app.khutwa.validation.lina'}:
            tap('مكتبة وأدوات', scroll=True)
    tap('المكتبة', scroll=True)
    tap('حوارات مسموعة')
    tap('التحية والسؤال عن الحال')
    tap('استمع')
    locate('إيقاف مؤقت', attempts=2)
    capture('11-local-audio')
    if PACKAGE in ACADEMY_PACKAGES | {'app.khutwa.lina.speech.studio', 'app.khutwa.lina.method.studio'}:
        shell('input', 'keyevent', 'BACK')
        shell('input', 'keyevent', 'BACK')
        tap('دروس مصورة', scroll=True)
        if PACKAGE in ACADEMY_PACKAGES:
            tap('شاهد المشهد: التحية والسؤال عن الحال', scroll=True)
        else:
            tap('التحية والسؤال عن الحال', scroll=True)
        verify_video()


def run():
    assert shell('getprop', 'ro.kernel.qemu') == '1'
    assert shell('settings', 'get', 'global', 'airplane_mode_on') == '1'
    launch()
    locate('ابدأ الآن', scroll=True)
    capture('01-welcome')
    tap('ابدأ الآن')
    if PACKAGE in {'app.khutwa.lina.academy.studio', 'app.khutwa.validation.lina', 'app.khutwa.lina.academy.pilot'}:
        locate('Choose your language', scroll=True)
        capture('02-language-wheel')
        tap('التالي')
        locate('من أين نبدأ؟', scroll=True)
        capture('02-level-wheel')
        tap('التالي')
        locate('خطتك الشخصية', scroll=True)
        capture('02-setup')
    else:
        locate('C2', scroll=True)
        capture('02-setup')
        if PACKAGE in ACADEMY_PACKAGES:
            tap('التالي')
            tap('التالي')
    tap('ابدأ رحلتي', scroll=True)
    locate('ابدأ التعلم', scroll=True)
    capture('03-home')
    if MODE == 'media':
        verify_media()
        assert shell('settings', 'get', 'global', 'airplane_mode_on') == '1'
        print('Independent offline audio and video playback verified.', flush=True)
        return
    if MODE == 'ocr':
        assert PACKAGE in {'app.khutwa.lina.academy.studio', 'app.khutwa.validation.lina'}
        verify_camera_sample()
        tap('الرئيسية')
        locate('ابدأ التعلم', scroll=True)
        assert shell('settings', 'get', 'global', 'airplane_mode_on') == '1'
        print('Independent native OCR and return to learning passed.', flush=True)
        return
    if MODE == 'games':
        assert PACKAGE in {'app.khutwa.lina.academy.studio', 'app.khutwa.validation.lina'}
        verify_game_city_and_focus()
        locate('ابدأ التعلم', scroll=True)
        assert shell('settings', 'get', 'global', 'airplane_mode_on') == '1'
        print('Independent game city and notification gate passed.', flush=True)
        return
    if MODE == 'full' and PACKAGE in {'app.khutwa.lina.academy.studio', 'app.khutwa.validation.lina'}:
        verify_camera_sample()
        tap('الرئيسية')
        verify_game_city_and_focus()
    tap('المسار', scroll=True)
    locate('في المقهى', scroll=True)
    capture('04-path')
    tap('المراجعة')
    locate('دفتر أخطائي', scroll=True)
    capture('05-review')
    if PACKAGE in ACADEMY_PACKAGES | {'app.khutwa.lina.method.studio'}:
        tap('تدرّب')
        if PACKAGE in {'app.khutwa.lina.academy.studio', 'app.khutwa.validation.lina'}:
            tap('مهارات اللغة', scroll=True)
        tap('المحادثات', scroll=True)
    else:
        tap('المحادثة')
    locate('اختر موقفك', scroll=True)
    capture('06-talk')
    if PACKAGE in ACADEMY_PACKAGES:
        tap('تدرّب')
        if PACKAGE in {'app.khutwa.lina.academy.studio', 'app.khutwa.validation.lina'}:
            tap('العالم والألعاب', scroll=True)
        tap('ادخل المدينة', scroll=True)
        locate('جواز مدينة لينا')
        capture('17-world')
        tap('المقهى', scroll=True)
        locate('ردّ بأسلوبك')
        capture('18-world-place')
        shell('input', 'keyevent', 'BACK')
        shell('input', 'keyevent', 'BACK')
    tap('ملفي')
    locate('إنجازاتي', scroll=True)
    capture('07-profile')
    if os.environ.get('KHUTWA_TEST_UNIFIED') == '1':
        tap('Lina Social', scroll=True, min_height=40)
        locate('اختبار مغلق للبالغين المدعوين')
        locate('رقم لينا الخاص بك', scroll=True)
        tap('دخول برقم لينا', scroll=True)
        locate('أدخل رقم لينا من 12 خانة', scroll=True)
        capture('79-unified-account-offline')
        tap('لدي دعوة بريد قديمة', scroll=True)
        locate('البريد الإلكتروني', scroll=True)
        tap('العودة إلى رقم لينا', scroll=True)
        locate('رقم لينا الخاص بك', scroll=True)
        shell('input', 'keyevent', 'BACK')
        print('Unified APK numeric account entry and legacy navigation verified offline; no credentials sent.', flush=True)
    tap('الرئيسية')
    tap('ابدأ التعلم', scroll=True)
    if PACKAGE in ACADEMY_PACKAGES:
        locate('لاحظ كيف نقولها')
        capture('60-guided-example')
        tap('جرّب بنفسك')
        tap('Guten Abend', scroll=True)
        tap('تحقق من الإجابة')
        locate('أحسنت!', scroll=True)
        capture('61-guided-transfer')
        tap('الشرح والأمثلة')
    locate('الحوار')
    capture('12-dialogue')
    tap('الشرح')
    locate('انتبه للنطق')
    capture('13-language')
    tap('دورك')
    tap('اعرض نموذج الإجابة')
    locate('Wie heißen Sie?')
    capture('14-application')
    tap('ابدأ التمارين')
    tap('مساء الخير')
    tap('تحقق من الإجابة')
    locate('متابعة')
    capture('08-feedback')
    shell('am', 'force-stop', PACKAGE)
    launch()
    tap('تابع من حيث توقفت', scroll=True)
    locate('متابعة')
    capture('09-resumed')
    shell('input', 'keyevent', 'BACK')
    tap('المراجعة')
    tap('دفتر أخطائي', scroll=True)
    locate('صباح الخير')
    locate('مساء الخير')
    capture('10-notebook')
    shell('input', 'keyevent', 'BACK')
    tap('الرئيسية')
    if MODE == 'full':
        verify_media()
    assert shell('settings', 'get', 'global', 'airplane_mode_on') == '1'
    print('Offline install, restart and notebook verified.' + (' Playback verified.' if MODE == 'full' else ''), flush=True)


if __name__ == '__main__':
    try:
        run()
    except Exception:
        # Do not replace the original failure when the emulator transport has died.
        for label, diagnostic in [
            ('devices', lambda: adb('devices', '-l').decode()),
            ('screenshot', lambda: capture('failure')),
            ('logcat', lambda: shell('logcat', '-d', '-t', 120, 'AndroidRuntime:E', 'flutter:E', '*:S')),
        ]:
            try:
                print(label, diagnostic(), flush=True)
            except Exception as exc:
                print(f'Diagnostic {label} unavailable: {exc!r}', flush=True)
        raise
