#!/usr/bin/env bash
set -euo pipefail

ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
PLATFORM_DIR="$ANDROID_HOME/platforms/android-35"
BUILD_TOOLS="${BUILD_TOOLS:-$(ls -d "$ANDROID_HOME/build-tools/"* 2>/dev/null | sort -V | tail -n 1)}"

AAPT2="$BUILD_TOOLS/aapt2"
D8="$BUILD_TOOLS/d8"
ZIPALIGN="$BUILD_TOOLS/zipalign"
APKSIGNER="$BUILD_TOOLS/apksigner"
ANDROID_JAR="$PLATFORM_DIR/android.jar"

BUILD_DIR="build"
GEN_DIR="$BUILD_DIR/gen"
OBJ_DIR="$BUILD_DIR/obj"
DEX_DIR="$BUILD_DIR/dex"
RES_DIR="$BUILD_DIR/res"

KEYSTORE="$BUILD_DIR/debug.keystore"
UNSIGNED_APK="$BUILD_DIR/app-unsigned.apk"
ALIGNED_APK="$BUILD_DIR/app-aligned.apk"
OUTPUT_APK="Antigravity-Remote.apk"

rm -rf "$BUILD_DIR" "$OUTPUT_APK"
mkdir -p "$GEN_DIR" "$OBJ_DIR" "$DEX_DIR" "$RES_DIR"

echo "1. Compiling resources with aapt2..."
"$AAPT2" compile --dir res -o "$RES_DIR/resources.zip"

echo "2. Linking resources and generating R.java..."
"$AAPT2" link \
  -I "$ANDROID_JAR" \
  --manifest AndroidManifest.xml \
  --java "$GEN_DIR" \
  --min-sdk-version 24 \
  --target-sdk-version 35 \
  -o "$UNSIGNED_APK" \
  "$RES_DIR/resources.zip"

echo "3. Compiling Java sources (Java 11)..."
javac -source 11 -target 11 \
  -classpath "$ANDROID_JAR" \
  -d "$OBJ_DIR" \
  $(find "$GEN_DIR" src -name "*.java")

echo "4. Dexing bytecode with d8..."
"$D8" \
  --min-api 24 \
  --lib "$ANDROID_JAR" \
  --output "$DEX_DIR" \
  $(find "$OBJ_DIR" -name "*.class")

echo "5. Injecting classes.dex into APK..."
python3 - <<PY
import zipfile
with zipfile.ZipFile("$UNSIGNED_APK", "a", compression=zipfile.ZIP_DEFLATED) as zf:
    zf.write("$DEX_DIR/classes.dex", "classes.dex")
PY

echo "6. Aligning APK with zipalign..."
"$ZIPALIGN" -f -p 4 "$UNSIGNED_APK" "$ALIGNED_APK"

if [ ! -f "$KEYSTORE" ]; then
  keytool -genkeypair -v \
    -keystore "$KEYSTORE" \
    -storepass android \
    -alias androiddebugkey \
    -keypass android \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US"
fi

echo "7. Signing APK with apksigner..."
"$APKSIGNER" sign \
  --ks "$KEYSTORE" \
  --ks-pass pass:android \
  --ks-key-alias androiddebugkey \
  --key-pass pass:android \
  --out "$OUTPUT_APK" \
  "$ALIGNED_APK"

echo "Build complete: $OUTPUT_APK"
