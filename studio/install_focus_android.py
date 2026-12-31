"""Install the local-only optional question reminder into a generated Flutter host."""
import re, sys
from pathlib import Path
root=Path(sys.argv[1])
android=root/'android/app/src/main'
activities=list((android/'kotlin').rglob('MainActivity.kt'))
assert len(activities)==1,activities
activity=activities[0]
package=re.search(r'^package\s+([\w.]+)',activity.read_text(),re.M).group(1)
template=Path(__file__).with_name('focus_android.kt').read_text()
activity.write_text(template.replace('__PACKAGE__',package))
ocr=Path(__file__).with_name('lina_ocr_android.kt').read_text()
activity.with_name('LinaOcr.kt').write_text(ocr.replace('__PACKAGE__',package))
gradle=root/'android/app/build.gradle.kts'
g=gradle.read_text()
assert 'com.google.mlkit:text-recognition:' not in g
gradle.write_text(g+'\n\ndependencies {\n    implementation("com.google.mlkit:text-recognition:16.0.1")\n}\n')
manifest=android/'AndroidManifest.xml'
s=manifest.read_text()
assert s.count('<application')==1 and s.count('</application>')==1
s=s.replace('<application','<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />\n    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />\n    <application',1)
receiver=f'''<receiver android:name="{package}.FocusReceiver" android:exported="false">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED" />
                <action android:name="android.intent.action.TIMEZONE_CHANGED" />
                <action android:name="android.intent.action.TIME_SET" />
            </intent-filter>
        </receiver>
    '''
manifest.write_text(s.replace('</application>',receiver+'</application>',1))
