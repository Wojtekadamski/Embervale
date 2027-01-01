#!/usr/bin/env bash
set -euo pipefail
# All destructive fixture operations are strictly limited to a CI emulator.
test "$(adb shell getprop ro.kernel.qemu | tr -d '\r')" = 1
PKG=pl.wojtekadamski.embervale
BASELINE=build/Embervale-baseline23.apk
CURRENT=build/Embervale.apk
test -s "$BASELINE"
test -s "$CURRENT"
collect() {
  mkdir -p screenshots
  if [ -d migration-baseline ]; then mv migration-baseline screenshots/migration-baseline; fi
  if [ -d migration-upgrade ]; then mv migration-upgrade screenshots/migration-upgrade; fi
}
trap collect EXIT
# Create genuine saves in previous signed release using actual touch and combat,
# including one previously created empty campaign and one with a defeated wolf.
BASELINE_BUILD23=1 APK="$BASELINE" bash scripts/smoke-android.sh
mv screenshots migration-baseline
mkdir screenshots
cp migration-baseline/intro.png screenshots/upgrade-viewport.png
adb shell dumpsys package "$PKG" > screenshots/package-before.txt
before=$(grep -m1 firstInstallTime screenshots/package-before.txt | tr -d '\r')
test -n "$before"
grep -q 'versionCode=23 ' screenshots/package-before.txt
adb shell am force-stop "$PKG"
adb install -r "$CURRENT"
adb shell dumpsys package "$PKG" > screenshots/package-after.txt
after=$(grep -m1 firstInstallTime screenshots/package-after.txt | tr -d '\r')
test "$before" = "$after"
grep -q 'versionCode=25 ' screenshots/package-after.txt
adb logcat -c
ACT=$(adb shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.LAUNCHER "$PKG" | tr -d '\r' | tail -n 1)
test "${ACT%%/*}" = "$PKG"
adb shell am start -W -n "$ACT"
wait_marker() {
  local marker="$1"
  for attempt in $(seq 1 40); do
    adb logcat -d > screenshots/logcat.txt
    if grep -q "$marker" screenshots/logcat.txt; then return; fi
    sleep 1
  done
  grep -q "$marker" screenshots/logcat.txt
}
wait_marker EMBER_BOOT_READY
wait_marker EMBER_UPDATER_ANDROID_PASS
wait_marker EMBER_RESTORED_SLOT_1_DEFEATED_1
! grep -q EMBER_PROLOGUE_SCENE_1 screenshots/logcat.txt
sleep 3
adb exec-out screencap -p > screenshots/upgrade-resumed-slot-1.png
tap_game() {
  read -r tx ty < <(python3 - "$1" "$2" <<'PYCODE'
import struct,sys
b=open("screenshots/upgrade-viewport.png","rb").read(24)
w,h=struct.unpack(">II",b[16:24])
assert w>h
s=min(w/1280,h/800)
print(round((w-1280*s)/2+float(sys.argv[1])*s),round((h-800*s)/2+float(sys.argv[2])*s))
PYCODE
)
  adb shell input tap "$tx" "$ty"
}
tap_game 1178 48
sleep 2
tap_game 902 131
sleep 2
tap_game 940 397
wait_marker EMBER_RESTORED_SLOT_2_DEFEATED_0
sleep 2
adb exec-out screencap -p > screenshots/upgrade-resumed-slot-2.png
tap_game 1178 48
sleep 2
tap_game 902 131
sleep 2
tap_game 940 282
wait_marker EMBER_SAVE_SLOT_1
sleep 2
adb logcat -d > screenshots/logcat.txt
test "$(grep -c EMBER_RESTORED_SLOT_1_DEFEATED_1 screenshots/logcat.txt)" -ge 2
! grep -Eq 'SCRIPT ERROR:|FATAL EXCEPTION|Failed to load script|EMBER_PROLOGUE_SCENE_1' screenshots/logcat.txt
echo EMBER_SIGNED_UPGRADE_PASS
# Fresh-install regression on the same disposable emulator, only after the
# successful upgrade assertions, so the migration is not mistaken for new game.
mv screenshots migration-upgrade
adb shell pm clear "$PKG" | grep -q Success
APK="$CURRENT" bash scripts/smoke-android.sh
