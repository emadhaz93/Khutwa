"""Apply the studio to the exact 30.0-foundation source tree; fail on unexpected drift."""
from pathlib import Path
import hashlib, shutil, sys

root = Path(sys.argv[1]).resolve()
here = Path(__file__).resolve().parent
java = root / "Android/app/src/main/java/app/khutwa/deutsch/lernen"
test = root / "Android/app/src/test/java/app/khutwa/deutsch/lernen"
manifest = root / "Android/app/src/main/AndroidManifest.xml"
gradle = root / "Android/app/build.gradle"
main = java / "MainActivity.java"
before = {p.relative_to(root).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
          for p in root.rglob("*") if p.is_file()}

def patch(path, old, new):
    value = path.read_text(encoding="utf-8")
    assert value.count(old) == 1, (path, old, value.count(old))
    path.write_text(value.replace(old, new, 1), encoding="utf-8")

names = ["VideoStudioActivity.java", "StudioTimeline.java", "StudioRenderer.java",
         "StudioAudio.java", "StudioVideoExporter.java"]
for name in names:
    assert not (java / name).exists(), name
    shutil.copyfile(here / name, java / name)
assert not (test / "StudioTimelineTest.java").exists()
shutil.copyfile(here / "StudioTimelineTest.java", test / "StudioTimelineTest.java")

# No learner-facing changes: only the internal owner's debug settings expose this route.
patch(main, '        heading("إعدادات اختبار المالك");',
      '        heading("إعدادات اختبار المالك");\n'
      '        if(BuildConfig.DEBUG)button(body,"استوديو خطوة · صناعة الفيديو","video-studio:open",brand,white);')
patch(main, '    void process(String cmd,View view) throws Exception {\n        saveDraft();',
      '    void process(String cmd,View view) throws Exception {\n        saveDraft();\n'
      '        if(cmd.equals("video-studio:open")){if(BuildConfig.DEBUG){silence();startActivity(new Intent(this,VideoStudioActivity.class));}return;}')
patch(manifest, '        <activity android:name=".ReaderActivity" android:exported="false"/>',
      '        <activity android:name=".VideoStudioActivity" android:exported="false" android:screenOrientation="portrait" android:windowSoftInputMode="adjustResize"/>\n'
      '        <activity android:name=".ReaderActivity" android:exported="false"/>')
patch(gradle, 'versionCode 37', 'versionCode 38')
patch(gradle, 'versionName "30.0-foundation"', 'versionName "30.0-video-studio-alpha"')

allowed = {p.relative_to(root).as_posix() for p in (main, manifest, gradle)}
for relative, old in before.items():
    path = root / relative
    assert path.is_file(), f"Original file removed: {relative}"
    if relative not in allowed:
        assert hashlib.sha256(path.read_bytes()).hexdigest() == old, f"Unexpected change: {relative}"
print("PASS: native local video studio added; every existing lesson asset, foundation class and progress key preserved.")
