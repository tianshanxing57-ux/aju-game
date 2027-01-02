#!/bin/bash
# 打包 APK（Ubuntu 24.04）。先装工具：
#   apt install openjdk-21-jdk aapt apksigner zipalign dalvik-exchange android-sdk-platform-23
# 用法：KEYSTORE=aju.keystore KEYPASS=密码 ./build.sh 1.0 1
set -euo pipefail
cd "$(dirname "$0")"
NAME=${1:?版本名}; CODE=${2:?版本号}
JAR=${ANDROID_JAR:-/usr/lib/android-sdk/platforms/android-23/android.jar}
rm -rf build; mkdir -p build/{assets,classes}
cp ../index.html ../icon.jpg build/assets/
javac -nowarn -source 8 -target 8 -bootclasspath "$JAR" -d build/classes $(find src -name '*.java')
dalvik-exchange --dex --min-sdk-version=24 --output=build/classes.dex build/classes
aapt package -f -M AndroidManifest.xml -S res -A build/assets -I "$JAR" -F build/raw.apk \
  --min-sdk-version 24 --target-sdk-version 34 --version-code "$CODE" --version-name "$NAME"
(cd build && aapt add raw.apk classes.dex >/dev/null)
zipalign -f -p 4 build/raw.apk build/aligned.apk
apksigner sign --ks "$KEYSTORE" --ks-pass env:KEYPASS --v1-signing-enabled true --v2-signing-enabled true \
  --min-sdk-version 24 --out "build/aju-$NAME.apk" build/aligned.apk
echo "完成：android/build/aju-$NAME.apk"
