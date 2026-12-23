#!/usr/bin/env bash
set -euo pipefail

ANDROID_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"
PROJECT_ROOT="$(cd -- "$ANDROID_DIR/.." && pwd)"
SDK_ROOT="${ANDROID_SDK_ROOT:-/usr/lib/android-sdk}"
SDK_PLATFORM="${ANDROID_PLATFORM:-android-23}"
BUILD_TOOLS_DIR="${ANDROID_BUILD_TOOLS_DIR:-$SDK_ROOT/build-tools/debian}"
PLATFORM_DIR="$SDK_ROOT/platforms/$SDK_PLATFORM"
BUILD_DIR="$ANDROID_DIR/build"
ASSET_DIR="$BUILD_DIR/assets"
WWW_DIR="$ASSET_DIR/www"

for tool in smali python3 keytool; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    printf 'Missing required build tool: %s\n' "$tool" >&2
    exit 1
  fi
done
for tool in aapt zipalign apksigner; do
  if [[ ! -x "$BUILD_TOOLS_DIR/$tool" ]]; then
    printf 'Missing Android build tool: %s\n' "$BUILD_TOOLS_DIR/$tool" >&2
    exit 1
  fi
done
if [[ ! -f "$PLATFORM_DIR/android.jar" ]]; then
  printf 'Missing Android platform: %s/android.jar\n' "$PLATFORM_DIR" >&2
  exit 1
fi

mkdir -p "$WWW_DIR"
cp "$PROJECT_ROOT/index.html" "$PROJECT_ROOT/style.css" "$PROJECT_ROOT/script.js" "$WWW_DIR/"
mkdir -p "$WWW_DIR/assets"
cp "$PROJECT_ROOT/assets/anvil-mark.svg" "$WWW_DIR/assets/"

smali assemble "$ANDROID_DIR/src/main/smali" -o "$BUILD_DIR/classes.dex"
"$BUILD_TOOLS_DIR/aapt" package \
  -f \
  --min-sdk-version 23 \
  --target-sdk-version 28 \
  -M "$ANDROID_DIR/AndroidManifest.xml" \
  -S "$ANDROID_DIR/src/main/res" \
  -A "$ASSET_DIR" \
  -I "$PLATFORM_DIR/android.jar" \
  -F "$BUILD_DIR/resources.ap_"

python3 - "$BUILD_DIR/resources.ap_" "$BUILD_DIR/classes.dex" "$BUILD_DIR/unsigned.apk" <<'PY'
import sys
import zipfile

resources_path, dex_path, apk_path = sys.argv[1:]
with zipfile.ZipFile(resources_path, "r") as resources, zipfile.ZipFile(apk_path, "w") as apk:
    for entry in resources.infolist():
        apk.writestr(entry, resources.read(entry.filename))
    apk.write(dex_path, "classes.dex", compress_type=zipfile.ZIP_DEFLATED)
PY

"$BUILD_TOOLS_DIR/zipalign" -f -p 4 "$BUILD_DIR/unsigned.apk" "$BUILD_DIR/aligned.apk"
KEYSTORE="$BUILD_DIR/anvil-debug.keystore"
if [[ ! -f "$KEYSTORE" ]]; then
  keytool -genkeypair \
    -keystore "$KEYSTORE" \
    -storepass android \
    -keypass android \
    -alias anvil-debug \
    -dname "CN=ANVIL AI Debug,O=ANVIL AI,C=US" \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -noprompt
fi
"$BUILD_TOOLS_DIR/apksigner" sign \
  --ks "$KEYSTORE" \
  --ks-key-alias anvil-debug \
  --ks-pass pass:android \
  --key-pass pass:android \
  --out "$BUILD_DIR/ANVIL-AI-debug.apk" \
  "$BUILD_DIR/aligned.apk"
"$BUILD_TOOLS_DIR/apksigner" verify --verbose "$BUILD_DIR/ANVIL-AI-debug.apk"

printf 'APK created: %s\n' "$BUILD_DIR/ANVIL-AI-debug.apk"
