from pathlib import Path
import hashlib,sys

root=Path(sys.argv[1]).resolve()
before={p.relative_to(root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in root.rglob('*') if p.is_file()}

def patch(path,old,new):
    p=root/path
    text=p.read_text(encoding='utf-8')
    assert text.count(old)==1,(path,old,text.count(old))
    p.write_text(text.replace(old,new,1),encoding='utf-8')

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

patch('Android/app/src/main/java/app/khutwa/deutsch/lernen/MainActivity.java','''        heading("إعدادات اختبار المالك");
        line(body,"للمطور أو مالك الخادم فقط. لا يحتاج الطالب إلى هذه البيانات. الخدمة السحابية ليست متصلة افتراضيًا.",14,dim,false,false);
        button(body,"اختبار اتصال خاص بالخادم","speak22:phone-config",lavender,brand);
''','')

allowed={
    'Android/app/build.gradle',
    'Android/app/src/main/AndroidManifest.xml',
    'Android/app/src/main/java/app/khutwa/deutsch/lernen/MainActivity.java',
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
