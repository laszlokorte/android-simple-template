#!/usr/bin/env bash
set -e

# --- Config ---
_JAVA_OPTIONS="--enable-native-access=ALL-UNNAMED"
BUILD_DIR="./build"
SRC_DIR="./src"
MANIFEST="./AndroidManifest.xml"
APK_NAME="hello.apk"
PACKAGE="com.example.helloworld"
MIN_SDK=24
COMPILE_SDK="$ANDROID_SDK_ROOT/platforms/android-36/android.jar"
BUILD_TOOLS="$ANDROID_SDK_ROOT/build-tools/36.1.0"  # adjust to installed build-tools version

# --- Prepare directories ---
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR/classes" "$BUILD_DIR/apk" "$BUILD_DIR/generated"

$BUILD_TOOLS/aapt package -f -m \
    -M AndroidManifest.xml \
    -S src/res \
    -I $ANDROID_SDK_ROOT/platforms/android-36/android.jar \
    -J build/generated

# --- Compile resources ---
$BUILD_TOOLS/aapt package -f -m  \
    -F "$BUILD_DIR/resources.ap_" \
    -M "$MANIFEST" \
    -S "$SRC_DIR/res" \
    -I "$COMPILE_SDK"

# --- Compile Java sources ---
find "$SRC_DIR/java" -name "*.java" > "$BUILD_DIR/sources.txt"
find "$BUILD_DIR/generated" -name "*.java" >> "$BUILD_DIR/sources.txt"
javac -d "$BUILD_DIR/classes" -classpath "$COMPILE_SDK" "@$BUILD_DIR/sources.txt"

# --- Convert to DEX ---
$BUILD_TOOLS/d8 \
--lib $ANDROID_SDK_ROOT/platforms/android-36/android.jar \
--output "$BUILD_DIR/apk" $(find "$BUILD_DIR/classes" -name "*.class")

# --- Merge classes.dex and resources into APK ---
cp "$BUILD_DIR/resources.ap_" "$BUILD_DIR/$APK_NAME"
zip -j "$BUILD_DIR/$APK_NAME" "$BUILD_DIR/apk/classes.dex"

# --- Align APK ---
$BUILD_TOOLS/zipalign -v 4 "$BUILD_DIR/$APK_NAME" "$BUILD_DIR/${APK_NAME%.apk}-aligned.apk"

# --- Sign APK with default debug keystore ---
 $BUILD_TOOLS/apksigner sign \
    --ks "$ANDROID_SDK_ROOT/debug.keystore" \
    --ks-pass pass:android \
    --key-pass pass:android \
    --min-sdk-version 24 \
    --out "$BUILD_DIR/${APK_NAME%.apk}-signed.apk" \
    "$BUILD_DIR/${APK_NAME%.apk}-aligned.apk"

echo "APK built at $BUILD_DIR/${APK_NAME%.apk}-signed.apk"
