#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
package_id="${1:-}"
version_code="${2:-}"
[[ "$package_id" =~ ^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$ ]] || { echo "Supply the owner-approved Android application ID"; exit 2; }
[[ "$version_code" =~ ^[1-9][0-9]{0,9}$ ]] || { echo "Supply an unused numeric version code"; exit 2; }
(( version_code <= 2100000000 )) || { echo "Version code exceeds Play limit"; exit 2; }
: "${BUNDLETOOL_JAR:?Set the absolute path of the official bundletool JAR}"
[[ "$BUNDLETOOL_JAR" = /* && -f "$BUNDLETOOL_JAR" ]] || exit 2
for cmd in flutter node python3 ffmpeg ffprobe java; do command -v "$cmd" >/dev/null; done
flutter --version
python3 studio/prepare.py
mkdir -p studio/assets/fonts
for family in NotoSansArabic NotoSans; do
  for weight in Regular Bold; do
    font=$(find /usr/share/fonts -name "$family-$weight.ttf" -print -quit)
    test -n "$font"
    cp "$font" studio/assets/fonts/
  done
done
flutter_root=$(dirname "$(dirname "$(readlink -f "$(command -v flutter)")")")
icon=$(find "$flutter_root/bin/cache/artifacts" -name MaterialIcons-Regular.otf -print -quit)
test -n "$icon"
cp "$icon" studio/assets/fonts/
cp /usr/share/doc/fonts-noto-core/copyright studio/assets/font-license.txt
python3 studio/render_videos.py
dest=build/lina-play-candidate
rm -rf "$dest"
flutter create --no-pub --platforms android --org app.khutwa.playbuild --project-name studio "$dest"
rm -rf "$dest/lib" "$dest/test"
cp -r studio/lib studio/test studio/assets "$dest/"
cp studio/pubspec.yaml "$dest/pubspec.yaml"
export PACKAGE_ID="$package_id"
python3 - <<'PY'
from pathlib import Path
import os, re, io, base64
from PIL import Image
root=Path('build/lina-play-candidate')
gradle=root/'android/app/build.gradle.kts'
s=gradle.read_text()
for pattern,replacement in (
    (r'applicationId\s*=\s*"app\.khutwa\.playbuild\.studio"', 'applicationId = "'+os.environ['PACKAGE_ID']+'"'),
    (r'compileSdk\s*=\s*flutter\.compileSdkVersion','compileSdk = 36'),
    (r'targetSdk\s*=\s*flutter\.targetSdkVersion','targetSdk = 36'),
    (r'minSdk\s*=\s*flutter\.minSdkVersion','minSdk = 24'),
    (r'ndkVersion\s*=\s*flutter\.ndkVersion','ndkVersion = "28.2.13676358"'),
    (r'signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)','signingConfig = null'),
):
    s,n=re.subn(pattern,replacement,s)
    if n!=1:
        raise ValueError(f'Unexpected Flutter template for {pattern}')
gradle.write_text(s)
manifest=root/'android/app/src/main/AndroidManifest.xml'
s=manifest.read_text().replace('android:label="studio"','android:label="Khutwa Lina"')
s=s.replace('<application','<uses-permission android:name="android.permission.RECORD_AUDIO" />\n    <uses-permission android:name="android.permission.INTERNET" />\n    <application android:allowBackup="false"',1)
s=s.replace('<queries>','<queries>\n        <intent><action android:name="android.intent.action.TTS_SERVICE" /></intent>\n        <intent><action android:name="android.speech.RecognitionService" /></intent>',1)
manifest.write_text(s)
art=Path('studio/lib/reference_art.dart').read_text()
raw=base64.b64decode(re.search(r"const referenceLogo='([^']+)'",art).group(1))
img=Image.open(io.BytesIO(raw)).convert('RGB')
for density,size in [('mdpi',48),('hdpi',72),('xhdpi',96),('xxhdpi',144),('xxxhdpi',192)]:
    p=root/'android/app/src/main/res'/('mipmap-'+density)/'ic_launcher.png'
    img.resize((size,size),Image.Resampling.LANCZOS).save(p)
PY
python3 studio/install_focus_android.py "$dest"
(
cd "$dest"
flutter pub get
flutter analyze --no-fatal-infos
flutter test --reporter expanded
# Disabled unless the owner configures a verified HTTPS policy endpoint for this release.
update_args=()
if [[ -n "${LINA_UPDATE_POLICY_URL:-}" ]]; then
  update_args+=("--dart-define=LINA_UPDATE_POLICY_URL=$LINA_UPDATE_POLICY_URL")
fi
# One application: offline learning plus optionally configured closed social services.
social_args=()
if [[ -n "${LINA_SOCIAL_URL:-}" || -n "${LINA_SOCIAL_KEY:-}" ]]; then
  [[ "${LINA_SOCIAL_URL:-}" =~ ^https://[a-z0-9]+\.supabase\.co$ ]] || { echo "Invalid social endpoint"; exit 2; }
  [[ "${LINA_SOCIAL_KEY:-}" =~ ^sb_publishable_[A-Za-z0-9_-]+$ ]] || { echo "Only a publishable client key is allowed"; exit 2; }
  social_args+=("--dart-define=LINA_SOCIAL_PILOT=true" "--dart-define=LINA_SOCIAL_URL=$LINA_SOCIAL_URL" "--dart-define=LINA_SOCIAL_KEY=$LINA_SOCIAL_KEY")
  flutter test test/academy_social_test.dart "${social_args[@]}" --reporter expanded
fi
build_log=$(mktemp)
if ! flutter build appbundle --release --build-name 1.0.0 --build-number "$version_code" "${update_args[@]}" "${social_args[@]}" 2>&1 | tee "$build_log"; then
  # Retry only Maven Central throttling, never a compile/test failure.
  grep -qE 'repo.maven.apache.org.*(429|Too Many Requests)' "$build_log" || exit 1
  init="${GRADLE_USER_HOME:-$HOME/.gradle}/init.d"
  mkdir -p "$init"
  cat > "$init/khutwa-central.gradle" <<'GRADLE'
def centralMirror = 'https://maven-central.storage-download.googleapis.com/maven2/'
beforeSettings { settings ->
    settings.pluginManagement.repositories {
        maven { url = centralMirror }
        google()
        gradlePluginPortal()
    }
}
allprojects {
    buildscript.repositories { maven { url = centralMirror } }
    repositories { maven { url = centralMirror } }
}
GRADLE
  flutter build appbundle --release --build-name 1.0.0 --build-number "$version_code" "${update_args[@]}" "${social_args[@]}"
fi
rm -f "$build_log"
)
mkdir -p "$dest/output"
bundle="$dest/output/Khutwa-Lina-1.0-UNSIGNED.aab"
cp "$dest/build/app/outputs/bundle/release/app-release.aab" "$bundle"
java -jar "$BUNDLETOOL_JAR" validate --bundle="$bundle"
java -jar "$BUNDLETOOL_JAR" dump config --bundle="$bundle" > "$dest/output/bundle-config.txt"
grep -F PAGE_ALIGNMENT_16K "$dest/output/bundle-config.txt"
java -jar "$BUNDLETOOL_JAR" dump manifest --bundle="$bundle" --module=base > "$dest/output/manifest.xml"
python3 release-prep/lina/verify_candidate.py "$bundle" "$dest/output/manifest.xml" "$package_id" "$version_code"
sha256sum "$bundle" > "$dest/output/SHA256SUMS.txt"
echo "Unsigned candidate only. Owner upload-key signing and device acceptance remain required."
