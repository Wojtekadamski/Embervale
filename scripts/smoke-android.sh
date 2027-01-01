#!/usr/bin/env bash
set -euo pipefail
APK=${APK:-build/Embervale-debug.apk}
PKG=pl.wojtekadamski.embervale
mkdir -p screenshots
adb shell input keyevent KEYCODE_WAKEUP
adb shell wm dismiss-keyguard || true
# Cold-launch in the app's documented landscape orientation, avoiding the emulator's launcher
# configuration-change race (all boot, intro and updater identity assertions remain mandatory).
adb shell settings put system accelerometer_rotation 0
adb shell settings put system user_rotation 1
sleep 1
adb install -r "$APK"
adb logcat -c
ACT=$(adb shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.LAUNCHER "$PKG" | tr -d '\r' | tail -n 1)
test "${ACT%%/*}" = "$PKG"
adb shell am start -W -n "$ACT"
for attempt in $(seq 1 50); do
  adb logcat -d > screenshots/logcat.txt
  if grep -q EMBER_BOOT_READY screenshots/logcat.txt; then break; fi
  sleep 2
done
grep -q EMBER_BOOT_READY screenshots/logcat.txt
# Coordinates for the actual landscape, letterboxed 1280x800 game viewport.
for attempt in $(seq 1 20); do
  adb exec-out screencap -p > screenshots/intro.png
  if python3 -c 'import struct; b=open("screenshots/intro.png","rb").read(24); w,h=struct.unpack(">II",b[16:24]); assert w>h'; then break; fi
  sleep 1
done
read -r X Y < <(python3 - <<'PY'
import struct
b=open("screenshots/intro.png","rb").read(24)
w,h=struct.unpack(">II",b[16:24])
assert w>h
s=min(w/1280,h/800)
print(round((w-1280*s)/2+400*s),round((h-800*s)/2+601*s))
PY
)
for attempt in $(seq 1 5); do
  adb shell input tap "$X" "$Y"
  sleep 2
  adb logcat -d > screenshots/logcat.txt
  if grep -q EMBER_INTRO_DISMISSED screenshots/logcat.txt; then break; fi
done
grep -q EMBER_INTRO_DISMISSED screenshots/logcat.txt
grep -q EMBER_UPDATER_ANDROID_PASS screenshots/logcat.txt
adb shell pidof "$PKG"
adb exec-out screencap -p > screenshots/world-android.png
# Prove the new world-map page works through actual Android touch input.
tap_game() {
  read -r tx ty < <(python3 - "$1" "$2" <<'PYCODE'
import struct,sys
b=open("screenshots/world-android.png","rb").read(24)
w,h=struct.unpack(">II",b[16:24])
s=min(w/1280,h/800)
print(round((w-1280*s)/2+float(sys.argv[1])*s),round((h-800*s)/2+float(sys.argv[2])*s))
PYCODE
)
  adb shell input tap "$tx" "$ty"
}
tap_game 1178 292
sleep 1
tap_game 680 131
sleep 1
adb logcat -d > screenshots/logcat.txt
grep -q EMBER_WORLD_MAP_PAGE_1 screenshots/logcat.txt
adb exec-out screencap -p > screenshots/expeditions-android.png
tap_game 680 131
sleep 1
adb logcat -d > screenshots/logcat.txt
grep -q EMBER_WORLD_MAP_PAGE_0 screenshots/logcat.txt
# Check Godot script failures in the runtime log; test the actual packaged app, not only its editor project.
if grep -E 'SCRIPT ERROR:|FATAL EXCEPTION.*Godot|Failed to load script' screenshots/logcat.txt; then exit 1; fi
echo EMBER_ANDROID_PASS
