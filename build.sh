#!/usr/bin/env bash
# Builds the APK from app/ with the plain Android SDK tools (no Gradle).
# Needs ANDROID_HOME (build-tools 34+ and platforms;android-34) and a JDK 17.
# Signing: set SIGNING_KEYSTORE, SIGNING_ALIAS, SIGNING_PASSWORD, or a local
# development key is generated in .local-signing.jks (never committed).
set -euo pipefail
cd "$(dirname "$0")"
sdk="${ANDROID_HOME:?Set ANDROID_HOME to your Android SDK}"
bt="$(ls -d "$sdk"/build-tools/* | sort -V | tail -1)"
platform="$(ls -d "$sdk"/platforms/android-* | sort -V | tail -1)/android.jar"
name="${APP_FILE_NAME:-app}"
out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT
mkdir -p "$out/classes" "$out/dex" dist
"$bt/aapt2" compile --dir app/res -o "$out/res.zip"
"$bt/aapt2" link -I "$platform" --manifest app/AndroidManifest.xml -A app/assets -o "$out/base.apk" "$out/res.zip"
javac --release 8 -classpath "$platform" -d "$out/classes" app/src/*.java
"$bt/d8" --lib "$platform" --min-api 26 --output "$out/dex" $(find "$out/classes" -name '*.class')
(cd "$out/dex" && zip -q "$out/base.apk" classes.dex)
"$bt/zipalign" -f 4 "$out/base.apk" "$out/aligned.apk"
key="${SIGNING_KEYSTORE:-$PWD/.local-signing.jks}"
alias="${SIGNING_ALIAS:-dev}"
pass="${SIGNING_PASSWORD:-android}"
if [[ ! -f "$key" ]]; then
  keytool -genkeypair -keystore "$key" -alias "$alias" -storepass "$pass" -keypass "$pass" \
    -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=$name development" >/dev/null 2>&1
fi
"$bt/apksigner" sign --ks "$key" --ks-key-alias "$alias" --ks-pass "pass:$pass" --key-pass "pass:$pass" \
  --out "dist/$name.apk" "$out/aligned.apk"
rm -f "dist/$name.apk.idsig"
"$bt/apksigner" verify "dist/$name.apk"
echo "Built dist/$name.apk"
