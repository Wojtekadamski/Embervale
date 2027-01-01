#!/usr/bin/env bash
set -euo pipefail
APK=${APK:-build/Embervale-debug.apk}
PKG=pl.wojtekadamski.embervale
mkdir -p screenshots
# This script is strictly a CI emulator fixture, never a physical-device test.
test "$(adb shell getprop ro.kernel.qemu | tr -d '\r')" = 1
# A fresh emulator otherwise shows Android's first-use "Viewing full screen"
# tutorial above Godot; it can intercept taps even after the app emits its intro marker.
adb shell settings put secure immersive_mode_confirmations confirmed
test "$(adb shell settings get secure immersive_mode_confirmations | tr -d '\r')" = confirmed
adb shell input keyevent KEYCODE_WAKEUP
adb shell wm dismiss-keyguard || true
# Cold-launch in the app's documented landscape orientation, avoiding the emulator's launcher
# configuration-change race (all boot, intro and updater identity assertions remain mandatory).
adb shell settings put system accelerometer_rotation 0
adb shell settings put system user_rotation 1
# Give the emulator display time to settle. Some launchers stay portrait even
# with auto-rotation disabled, so require landscape only inside the actual app.
sleep 3
adb install -r "$APK"
sleep 3
adb logcat -c
ACT=$(adb shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.LAUNCHER "$PKG" | tr -d '\r' | tail -n 1)
test "${ACT%%/*}" = "$PKG"
adb shell am start -W -n "$ACT"
for attempt in $(seq 1 50); do
  adb logcat -d > screenshots/logcat.txt
  if grep -q EMBER_BOOT_READY screenshots/logcat.txt; then break; fi
  # API 34 can recreate Godot's activity during initial orientation change,
  # before the engine ever starts (observed _start_success false, OnDestroy,
  # then Force quitting Godot instance). Only this specific emulator startup
  # lifecycle failure permits one fresh launch; runtime/script errors do not.
  if grep -q 'Force quitting Godot instance' screenshots/logcat.txt &&
     grep -q 'Condition "!_start_success" is true' screenshots/logcat.txt &&
     ! grep -Eq 'SCRIPT ERROR:|FATAL EXCEPTION|Failed to load script' screenshots/logcat.txt &&
     ! adb shell pidof "$PKG" >/dev/null 2>&1 &&
     [ ! -f screenshots/orientation-restart.log ]; then
    cp screenshots/logcat.txt screenshots/orientation-restart.log
    adb exec-out screencap -p > screenshots/orientation-restart.png
    adb shell am force-stop "$PKG"
    adb logcat -c
    sleep 3
    adb shell am start -W -n "$ACT"
  fi
  sleep 2
done
grep -q EMBER_BOOT_READY screenshots/logcat.txt
# Coordinates for the actual landscape, letterboxed 1280x800 game viewport.
for attempt in $(seq 1 20); do
  adb exec-out screencap -p > screenshots/intro.png
  if python3 -c 'import struct; b=open("screenshots/intro.png","rb").read(24); w,h=struct.unpack(">II",b[16:24]); assert w>h'; then break; fi
  sleep 1
done
# Prologue and tutorial are real screen transitions, not a bypass.
tap_game() {
  read -r tx ty < <(python3 - "$1" "$2" <<'PYCODE'
import struct,sys
b=open("screenshots/intro.png","rb").read(24)
w,h=struct.unpack(">II",b[16:24])
assert w>h
s=min(w/1280,h/800)
print(round((w-1280*s)/2+float(sys.argv[1])*s),round((h-800*s)/2+float(sys.argv[2])*s))
PYCODE
)
  adb shell input tap "$tx" "$ty"
}
wait_marker() {
  local marker="$1"
  for attempt in $(seq 1 15); do
    sleep 1
    adb logcat -d > screenshots/logcat.txt
    if grep -q "$marker" screenshots/logcat.txt; then return; fi
  done
  grep -q "$marker" screenshots/logcat.txt
}
wait_marker EMBER_PROLOGUE_SCENE_1
sleep 2
tap_game 1130 607
sleep 1
tap_game 900 607
wait_marker EMBER_PROLOGUE_SCENE_2
sleep 2
adb exec-out screencap -p > screenshots/prologue-android.png
tap_game 400 601
wait_marker EMBER_PROLOGUE_FINISHED
sleep 2
tap_game 400 601
wait_marker EMBER_INTRO_DISMISSED
grep -q EMBER_UPDATER_ANDROID_PASS screenshots/logcat.txt
adb shell pidof "$PKG"
sleep 3
adb exec-out screencap -p > screenshots/world-android.png
# Baseline 2.3 has neither endgame nor display settings; all its existing
# prologue, map, slot, and combat assertions still execute in migration setup.
if [ "${BASELINE_BUILD23:-0}" != 1 ]; then
  tap_game 1178 48
  sleep 2
  tap_game 580 556
  sleep 2
  tap_game 930 257
  wait_marker EMBER_DISPLAY_SETTING_fps_30
  tap_game 930 367
  wait_marker EMBER_DISPLAY_SETTING_reduced_motion_true
  tap_game 930 476
  wait_marker EMBER_DISPLAY_SETTING_high_contrast_true
  tap_game 930 585
  wait_marker EMBER_DISPLAY_SETTING_large_labels_true
  adb exec-out screencap -p > screenshots/display-settings-android.png
  # Restore full effects and 60 FPS for the remaining combat regression.
  tap_game 930 257
  wait_marker EMBER_DISPLAY_SETTING_fps_60
  tap_game 930 367
  wait_marker EMBER_DISPLAY_SETTING_reduced_motion_false
  tap_game 930 476
  wait_marker EMBER_DISPLAY_SETTING_high_contrast_false
  tap_game 930 585
  wait_marker EMBER_DISPLAY_SETTING_large_labels_false
  tap_game 1032 131
  sleep 2
  tap_game 1178 48
  sleep 2
  tap_game 804 556
  wait_marker EMBER_ENDGAME_MENU
  sleep 2
  adb exec-out screencap -p > screenshots/endgame-locked-android.png
  tap_game 1032 131
  sleep 2
fi
# Prove the new world-map page works through actual Android touch input.
tap_game 1178 292
sleep 3
adb exec-out screencap -p > screenshots/map-android.png
tap_game 680 131
for attempt in $(seq 1 10); do
  sleep 1
  adb logcat -d > screenshots/logcat.txt
  if grep -q EMBER_WORLD_MAP_PAGE_1 screenshots/logcat.txt; then break; fi
done
grep -q EMBER_WORLD_MAP_PAGE_1 screenshots/logcat.txt
sleep 2
adb exec-out screencap -p > screenshots/expeditions-android.png
tap_game 680 131
for attempt in $(seq 1 10); do
  sleep 1
  adb logcat -d > screenshots/logcat.txt
  if grep -q EMBER_WORLD_MAP_PAGE_0 screenshots/logcat.txt; then break; fi
done
grep -q EMBER_WORLD_MAP_PAGE_0 screenshots/logcat.txt
# Verify a second slot is created via touch on the actual installed APK, then
# return to the original slot, preserving each independent save.
sleep 2
tap_game 1032 131
sleep 2
tap_game 1178 48
sleep 2
tap_game 902 131
sleep 2
adb exec-out screencap -p > screenshots/save-slots-android.png
tap_game 940 397
wait_marker EMBER_SAVE_SLOT_2
sleep 2
tap_game 400 601
sleep 2
tap_game 400 601
for attempt in $(seq 1 15); do
  sleep 1
  adb logcat -d > screenshots/logcat.txt
  if [ "$(grep -c EMBER_INTRO_DISMISSED screenshots/logcat.txt || true)" -ge 2 ]; then break; fi
done
test "$(grep -c EMBER_INTRO_DISMISSED screenshots/logcat.txt || true)" -ge 2
sleep 2
tap_game 1178 48
sleep 2
tap_game 902 131
sleep 2
tap_game 940 282
wait_marker EMBER_SAVE_SLOT_1
adb shell pidof "$PKG"
sleep 2
adb exec-out screencap -p > screenshots/resumed-slot-android.png
# Enter the first real combat by navigating through the region atlas. Use guard
# through Android input, then let AUTO finish without injecting game state.
tap_game 1178 292
sleep 2
tap_game 880 131
sleep 2
tap_game 322 277
for attempt in $(seq 1 25); do
  sleep 1
  adb logcat -d > screenshots/logcat.txt
  if grep -q EMBER_BATTLE_READY screenshots/logcat.txt; then break; fi
done
grep -q EMBER_BATTLE_READY screenshots/logcat.txt
sleep 2
adb exec-out screencap -p > screenshots/combat-android.png
tap_game 1138 622
wait_marker EMBER_GUARD_PASS
sleep 2
tap_game 410 51
for attempt in $(seq 1 45); do
  sleep 1
  adb logcat -d > screenshots/logcat.txt
  if grep -q EMBER_BATTLE_WON screenshots/logcat.txt; then break; fi
done
grep -q EMBER_BATTLE_WON screenshots/logcat.txt
adb exec-out screencap -p > screenshots/combat-result-android.png
# Check Godot script failures in the runtime log; test the actual packaged app, not only its editor project.
if grep -E 'SCRIPT ERROR:|FATAL EXCEPTION.*Godot|Failed to load script' screenshots/logcat.txt; then exit 1; fi
echo EMBER_ANDROID_PASS
