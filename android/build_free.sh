#!/usr/bin/env bash
# Builds "Namaz 100 (Free)": fully unlocked personal app, separate package so it
# installs next to the Play test app (com.namaz100.app).
set -euo pipefail
cd "$(dirname "$0")"
unset JAVA_TOOL_OPTIONS
SDK=/usr/lib/android-sdk/platforms/android-23/android.jar
OUT=build-free
rm -rf "$OUT" gen-assets && mkdir -p "$OUT/gen" "$OUT/classes"
python3 prepare_assets.py
sed 's/android:label="Namaz 100"/android:label="Namaz 100 (Free)"/' AndroidManifest.xml > "$OUT/AndroidManifest.xml"
aapt package -f -m -J "$OUT/gen" -M "$OUT/AndroidManifest.xml" -S res -I "$SDK"
javac -nowarn -Xlint:-options -source 8 -target 8 -bootclasspath "$SDK" -d "$OUT/classes" src/com/namaz100/app/*.java "$OUT/gen/com/namaz100/app/R.java"
dalvik-exchange --dex --min-sdk-version=24 --output="$OUT/classes.dex" "$OUT/classes"
aapt package -f -M "$OUT/AndroidManifest.xml" -S res -A gen-assets -I "$SDK" --rename-manifest-package com.namaz100.free -F "$OUT/unsigned.apk"
(cd "$OUT" && aapt add -f unsigned.apk classes.dex >/dev/null)
zipalign -f -p 4 "$OUT/unsigned.apk" "$OUT/aligned.apk"
apksigner sign --ks namaz100.keystore --ks-pass pass:namaz100 --ks-key-alias namaz100 --out "$OUT/Namaz100-Free.apk" "$OUT/aligned.apk"
ls -la "$OUT/Namaz100-Free.apk"
