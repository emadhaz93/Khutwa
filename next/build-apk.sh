#!/usr/bin/env bash
set -euo pipefail
src="$(realpath "$1")"
out="$(realpath -m "$2")"
version_code="$3"
version_name="$4"
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
test -n "$sdk"
tools="$sdk/build-tools/35.0.0"
platform="$sdk/platforms/android-35/android.jar"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/classes" "$work/dex" "$(dirname "$out")"
python3 - "$src/AndroidManifest.xml" "$work/AndroidManifest.xml" <<'PY'
import sys, pathlib, xml.etree.ElementTree as ET
root=ET.parse(sys.argv[1]).getroot()
root.set("package","app.khutwa.next")
ET.register_namespace("android","http://schemas.android.com/apk/res/android")
ET.ElementTree(root).write(sys.argv[2],encoding="utf-8",xml_declaration=True)
PY
"$tools/aapt2" compile --dir "$src/res" -o "$work/resources.zip"
"$tools/aapt2" link -I "$platform" --manifest "$work/AndroidManifest.xml" -A "$src/assets" --min-sdk-version 23 --target-sdk-version 34 --version-code "$version_code" --version-name "$version_name" -o "$work/unsigned.apk" "$work/resources.zip"
find "$src/java" -name "*.java" -print0 | xargs -0 javac --release 8 -classpath "$platform" -d "$work/classes"
jar cf "$work/classes.jar" -C "$work/classes" .
"$tools/d8" --release --min-api 23 --lib "$platform" --output "$work/dex" "$work/classes.jar"
(cd "$work/dex" && zip -q "$work/unsigned.apk" classes*.dex)
"$tools/zipalign" -f 4 "$work/unsigned.apk" "$work/aligned.apk"
if [[ -n "${KHUTWA_KS_B64:-}" || -n "${KHUTWA_KS_PASSWORD:-}" || -n "${KHUTWA_KEY_ALIAS:-}" || -n "${KHUTWA_KEY_PASSWORD:-}" ]]; then
  test -n "$KHUTWA_KS_B64" && test -n "$KHUTWA_KS_PASSWORD" && test -n "$KHUTWA_KEY_ALIAS" && test -n "$KHUTWA_KEY_PASSWORD"
  umask 077; printf "%s" "$KHUTWA_KS_B64" | base64 -d > "$work/signing.jks"
  "$tools/apksigner" sign --ks "$work/signing.jks" --ks-key-alias "$KHUTWA_KEY_ALIAS" --ks-pass env:KHUTWA_KS_PASSWORD --key-pass env:KHUTWA_KEY_PASSWORD --out "$out" "$work/aligned.apk"
else
  echo "Internal debug signing only; updates may require the same owner signing key."
  keytool -genkeypair -keystore "$work/debug.jks" -storepass android -keypass android -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Android Debug,O=Android,C=US" >/dev/null 2>&1
  "$tools/apksigner" sign --ks "$work/debug.jks" --ks-key-alias androiddebugkey --ks-pass pass:android --key-pass pass:android --out "$out" "$work/aligned.apk"
fi
"$tools/apksigner" verify --verbose "$out"
"$tools/aapt" dump badging "$out" | grep -F "versionName='$version_name'"
unzip -tq "$out"
echo "PASS: SDK-compiled, aligned and signed APK"
