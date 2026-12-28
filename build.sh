#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
SDK_DIR="/opt/android-sdk"
BUILD_TOOLS="${SDK_DIR}/build-tools/35.0.0"
PLATFORM_JAR="${SDK_DIR}/platforms/android-35/android.jar"

OUT_DIR="${PROJECT_DIR}/build"
rm -rf "${OUT_DIR}"
mkdir -p "${OUT_DIR}/gen" "${OUT_DIR}/classes" "${OUT_DIR}/dex" "${OUT_DIR}/compiled_res"

echo "1) Compiling resources with aapt2..."
"${BUILD_TOOLS}/aapt2" compile --dir "${PROJECT_DIR}/res" -o "${OUT_DIR}/compiled_res.zip"

echo "2) Linking resources and generating R.java..."
"${BUILD_TOOLS}/aapt2" link \
  -o "${OUT_DIR}/unsigned.apk" \
  -I "${PLATFORM_JAR}" \
  --manifest "${PROJECT_DIR}/AndroidManifest.xml" \
  --java "${OUT_DIR}/gen" \
  --auto-add-overlay \
  "${OUT_DIR}/compiled_res.zip"

echo "3) Compiling Java sources..."
javac -source 11 -target 11 \
  -classpath "${PLATFORM_JAR}" \
  -d "${OUT_DIR}/classes" \
  "${PROJECT_DIR}/src/com/antigravity/remote/MainActivity.java" \
  "${OUT_DIR}/gen/com/antigravity/remote/R.java"

echo "4) Converting bytecode to DEX with d8..."
"${BUILD_TOOLS}/d8" \
  --lib "${PLATFORM_JAR}" \
  --min-api 24 \
  --output "${OUT_DIR}/dex" \
  $(find "${OUT_DIR}/classes" -name "*.class")

echo "5) Packaging classes.dex into APK..."
cp "${OUT_DIR}/unsigned.apk" "${OUT_DIR}/with_dex.apk"
(cd "${OUT_DIR}/dex" && python3 -c "
import zipfile
with zipfile.ZipFile('${OUT_DIR}/with_dex.apk', 'a', compression=zipfile.ZIP_DEFLATED) as zf:
    zf.write('classes.dex', 'classes.dex')
")

echo "6) Aligning APK with zipalign..."
"${BUILD_TOOLS}/zipalign" -f -p 4 "${OUT_DIR}/with_dex.apk" "${OUT_DIR}/aligned.apk"

KEYSTORE="${PROJECT_DIR}/debug.keystore"
if [ ! -f "${KEYSTORE}" ]; then
  echo "7) Creating debug keystore..."
  keytool -genkeypair -v \
    -keystore "${KEYSTORE}" \
    -storepass android \
    -alias androiddebugkey \
    -keypass android \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US"
fi

FINAL_APK="${OUT_DIR}/Antigravity-Remote.apk"
echo "8) Signing APK with apksigner..."
"${BUILD_TOOLS}/apksigner" sign \
  --ks "${KEYSTORE}" \
  --ks-pass pass:android \
  --ks-key-alias androiddebugkey \
  --key-pass pass:android \
  --out "${FINAL_APK}" \
  "${OUT_DIR}/aligned.apk"

echo "9) Verifying APK signature..."
"${BUILD_TOOLS}/apksigner" verify --verbose "${FINAL_APK}" | head -n 10
ls -lh "${FINAL_APK}"
