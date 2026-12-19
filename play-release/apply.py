from pathlib import Path
import hashlib,sys

root=Path(sys.argv[1]).resolve()
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}

def patch(path,old,new):
    p=root/path
    text=p.read_text(encoding='utf-8')
    assert text.count(old)==1,(path,old,text.count(old))
    p.write_text(text.replace(old,new,1),encoding='utf-8')

def replace_all(path,old,new,expected):
    p=root/path
    text=p.read_text(encoding='utf-8')
    assert text.count(old)==expected,(path,old,text.count(old),expected)
    p.write_text(text.replace(old,new),encoding='utf-8')

patch('Android/app/build.gradle','versionCode 37','versionCode 40')
patch('Android/app/build.gradle','versionName "30.0-foundation"','versionName "30.0-rc1"')
patch('Android/app/build.gradle','''    buildTypes {
        release {
            minifyEnabled false
            debuggable false
        }
    }''','''    buildTypes {
        release {
            minifyEnabled false
            debuggable false
        }
    }
    lint {
        abortOnError true
        checkReleaseBuilds true
    }''')

patch('Android/app/src/main/AndroidManifest.xml','android:label="خطوة | Academy"','android:label="خطوة | Deutsch"')
patch('Android/app/src/main/AndroidManifest.xml','android:allowBackup="false"','android:allowBackup="false" android:enableOnBackInvokedCallback="false"')

patch('Android/app/src/main/java/app/khutwa/deutsch/lernen/MainActivity.java','''        heading("إعدادات اختبار المالك");
        line(body,"للمطور أو مالك الخادم فقط. لا يحتاج الطالب إلى هذه البيانات. الخدمة السحابية ليست متصلة افتراضيًا.",14,dim,false,false);
        button(body,"اختبار اتصال خاص بالخادم","speak22:phone-config",lavender,brand);
''','')

# Keep the proven Activity back-stack behavior while explicitly opting out of
# predictive-back callbacks for this RC. A later UI refactor can migrate every
# nested legacy screen to OnBackInvokedDispatcher without changing navigation.
for name in ['AudiobookActivity.java','LongAudioActivity.java','MainActivity.java','PhoneActivity.java','SpeakActivity.java']:
    path='Android/app/src/main/java/app/khutwa/deutsch/lernen/'+name
    patch(path,'@Override public void onBackPressed(){','@android.annotation.SuppressLint("GestureBackNavigation")\n    @Override public void onBackPressed(){')

replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/AudiobookActivity.java','bold?1:0','bold?Typeface.BOLD:Typeface.NORMAL',1)
replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/AudiobookActivity.java','setOrientation(1)','setOrientation(LinearLayout.VERTICAL)',2)
replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/AudiobookActivity.java','setOrientation(0)','setOrientation(LinearLayout.HORIZONTAL)',1)
replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/LongAudioActivity.java','bold?1:0','bold?Typeface.BOLD:Typeface.NORMAL',1)
replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/LongAudioActivity.java','setOrientation(1)','setOrientation(LinearLayout.VERTICAL)',2)
replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/PhoneActivity.java','bold?1:0','bold?Typeface.BOLD:Typeface.NORMAL',1)
replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/PhoneActivity.java','setOrientation(1)','setOrientation(LinearLayout.VERTICAL)',1)
replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/ReaderActivity.java','setOrientation(1)','setOrientation(LinearLayout.VERTICAL)',2)
replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/SpeakActivity.java','setOrientation(1)','setOrientation(LinearLayout.VERTICAL)',3)
replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/SpeakActivity.java','setOrientation(0)','setOrientation(LinearLayout.HORIZONTAL)',1)

patch('Android/app/src/main/java/app/khutwa/deutsch/lernen/Aurora.java','''        view.setElevation(a.dp(elevation));view.setOutlineAmbientShadowColor(0xff7384a2);view.setOutlineSpotShadowColor(0xff667b9c);''','''        view.setElevation(a.dp(elevation));
        if(android.os.Build.VERSION.SDK_INT>=28){view.setOutlineAmbientShadowColor(0xff7384a2);view.setOutlineSpotShadowColor(0xff667b9c);}''')

replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/MainActivity.java','root.setLayoutDirection(1)','root.setLayoutDirection(View.LAYOUT_DIRECTION_RTL)',1)
replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/MainActivity.java','Toast.makeText(this,text,1)','Toast.makeText(this,text,Toast.LENGTH_LONG)',1)
replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/MainActivity.java','r.setLayoutDirection(0)','r.setLayoutDirection(View.LAYOUT_DIRECTION_LTR)',1)
replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/MainActivity.java','takePersistableUriPermission(uri,3)','takePersistableUriPermission(uri,Intent.FLAG_GRANT_READ_URI_PERMISSION|Intent.FLAG_GRANT_WRITE_URI_PERMISSION)',1)
replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/MainActivity.java','releasePersistableUriPermission(Uri.parse(get("drive")),3)','releasePersistableUriPermission(Uri.parse(get("drive")),Intent.FLAG_GRANT_READ_URI_PERMISSION|Intent.FLAG_GRANT_WRITE_URI_PERMISSION)',1)
replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/MainActivity.java','pick.addFlags(67)','pick.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION|Intent.FLAG_GRANT_WRITE_URI_PERMISSION|Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)',1)
replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/MainActivity.java','checkSelfPermission("android.permission.RECORD_AUDIO")==0','checkSelfPermission("android.permission.RECORD_AUDIO")==android.content.pm.PackageManager.PERMISSION_GRANTED',1)
replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/MainActivity.java','checkSelfPermission("android.permission.RECORD_AUDIO")!=0','checkSelfPermission("android.permission.RECORD_AUDIO")!=android.content.pm.PackageManager.PERMISSION_GRANTED',2)
replace_all('Android/app/src/main/java/app/khutwa/deutsch/lernen/V7Studio.java','a.checkSelfPermission("android.permission.RECORD_AUDIO")!=0','a.checkSelfPermission("android.permission.RECORD_AUDIO")!=android.content.pm.PackageManager.PERMISSION_GRANTED',1)

allowed={
    'Android/app/build.gradle',
    'Android/app/src/main/AndroidManifest.xml',
    'Android/app/src/main/java/app/khutwa/deutsch/lernen/MainActivity.java',
    'Android/app/src/main/java/app/khutwa/deutsch/lernen/AudiobookActivity.java',
    'Android/app/src/main/java/app/khutwa/deutsch/lernen/LongAudioActivity.java',
    'Android/app/src/main/java/app/khutwa/deutsch/lernen/PhoneActivity.java',
    'Android/app/src/main/java/app/khutwa/deutsch/lernen/ReaderActivity.java',
    'Android/app/src/main/java/app/khutwa/deutsch/lernen/SpeakActivity.java',
    'Android/app/src/main/java/app/khutwa/deutsch/lernen/Aurora.java',
    'Android/app/src/main/java/app/khutwa/deutsch/lernen/V7Studio.java',
}
for path,digest in before.items():
    file=root/path
    assert file.is_file(),path
    if path not in allowed:
        assert hashlib.sha256(file.read_bytes()).hexdigest()==digest,path

main=(root/'Android/app/src/main/java/app/khutwa/deutsch/lernen/MainActivity.java').read_text(encoding='utf-8')
assert 'إعدادات اختبار المالك' not in main
assert 'اختبار اتصال خاص بالخادم' not in main
print('PASS: Play RC patch is scoped; owner-only UI removed; learner content unchanged.')
