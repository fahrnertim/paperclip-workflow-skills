#!/bin/sh
# Wake and unlock the Android test device with the test PIN.
# The display is off by default (OLED burn-in); release-device.sh switches it off again.
#
# Usage: unlock-device.sh [--stay-awake] [serial]
#   --stay-awake     keep the display on while plugged in (stay_on_while_plugged_in=3) for a long
#                    UI session; release-device.sh sets it back to 0
#   serial           device serial; defaults to $ANDROID_SERIAL, else the only attached device
#   TEST_DEVICE_PIN  the test PIN (digits only), read from the environment; never printed
#
# Exit codes:
#   0  awake and unlocked (an unlocked device only gets its display woken)
#   1  usage error, adb missing, the lock state could not be read, or --stay-awake did not take
#   2  no device (not attached, offline, or several devices and no serial)
#   3  device unauthorized (accept the USB debugging prompt on the device)
#   4  device is locked and TEST_DEVICE_PIN is not set or not digits only
#   5  still locked after one PIN attempt (wrong PIN, or adb not trusted before first unlock)
#   6  the PIN pad did not appear (or its field could not be cleared); the PIN was not typed
#
# One PIN attempt per call, never more: repeated wrong PINs make the device lock out. The PIN is
# typed only after a UI dump shows the PIN pad with an empty PIN field.
# The PIN is never echoed and this script never runs with `set -x`.

set -u
set +x

SCRIPT_NAME=unlock-device
# shellcheck source=SCRIPTDIR/device-common.sh
. "$(dirname "$0")/device-common.sh"

stay_awake=false
if [ "${1:-}" = --stay-awake ]; then
  stay_awake=true
  shift
fi
case "${1:-}" in
  -*) fail 1 "usage: unlock-device.sh [--stay-awake] [serial]" ;;
esac
if [ "$#" -gt 1 ]; then
  fail 1 "usage: unlock-device.sh [--stay-awake] [serial]"
fi
if [ "$#" -eq 1 ]; then
  ANDROID_SERIAL=$1
  export ANDROID_SERIAL
fi

require_device

# Is the keyguard showing? Prints true or false; returns 1 if it cannot tell.
keyguard_showing() {
  out=$(adb shell dumpsys activity activities 2>/dev/null)
  case "$out" in
    *mKeyguardShowing=true*) echo true; return 0 ;;
    *mKeyguardShowing=false*) echo false; return 0 ;;
  esac
  out=$(adb shell dumpsys window 2>/dev/null)
  case "$out" in
    *isKeyguardShowing=true* | *mDreamingLockscreen=true*) echo true; return 0 ;;
    *isKeyguardShowing=false*) echo false; return 0 ;;
  esac
  return 1
}

# Called once the device is unlocked.
finish() {
  if [ "$stay_awake" = true ]; then
    adb shell settings put global stay_on_while_plugged_in 3 >/dev/null 2>&1
    [ "$(stay_on_setting)" = 3 ] || fail 1 "unlocked, but could not switch on stay-awake"
    log "$1; display stays on until release-device.sh"
  else
    log "$1"
  fi
  exit 0
}

# The PIN, checked only when it is needed; called before the device is touched where possible.
require_pin() {
  pin=${TEST_DEVICE_PIN:-}
  [ -n "$pin" ] || fail 4 "device is locked and TEST_DEVICE_PIN is not set"
  case "$pin" in
    *[!0-9]*) fail 4 "TEST_DEVICE_PIN must contain digits only" ;;
  esac
}

showing=$(keyguard_showing) || fail 1 "could not read the keyguard state from dumpsys"
[ "$showing" = false ] || require_pin

# Wake the display (it is off by default); this never changes the lock.
if [ "$(wakefulness)" != Awake ]; then
  adb shell input keyevent KEYCODE_WAKEUP >/dev/null 2>&1
  sleep 1
  showing=$(keyguard_showing) || fail 1 "could not read the keyguard state from dumpsys"
fi
if [ "$showing" = false ]; then
  finish "awake and unlocked; no PIN needed"
fi
require_pin

# The PIN pad (bouncer): prints "empty" or "filled" for its PIN field, "absent" if it is not showing.
# A uiautomator dump shows the field's text only as dots, never as digits.
pin_pad_state() {
  dump=/data/local/tmp/pc-device-qa-ui.xml
  adb shell uiautomator dump "$dump" >/dev/null 2>&1
  node=$(adb shell cat "$dump" 2>/dev/null | tr '>' '\n' | grep -m 1 'id/pinEntry"')
  adb shell rm -f "$dump" >/dev/null 2>&1
  case "$node" in
    '') echo absent ;;
    *' text=""'*) echo empty ;;
    *) echo filled ;;
  esac
}

# Swipe up to the PIN pad: slowly and from two thirds of the height, clear of the under-display
# fingerprint sensor (a fast swipe from lower down only shows the fingerprint scrim).
size=$(adb shell wm size 2>/dev/null | tail -n 1 | sed 's/.*: *//' | tr -d '\r')
width=${size%x*}
height=${size#*x}
case "$width$height" in
  '' | *[!0-9]*) width=1080 height=2340 ;;
esac
x=$((width / 2))
pad=absent
for attempt in 1 2; do
  adb shell input swipe "$x" $((height * 2 / 3)) "$x" $((height / 6)) 700 >/dev/null 2>&1
  sleep 1
  pad=$(pin_pad_state)
  [ "$pad" = absent ] || break
  [ "$attempt" = 2 ] || sleep 1
done
[ "$pad" != absent ] || fail 6 "the PIN pad did not appear after two swipes; PIN not typed"
if [ "$pad" = filled ]; then
  adb shell input keyevent 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 >/dev/null 2>&1
  [ "$(pin_pad_state)" = empty ] || fail 6 "the PIN field could not be cleared; PIN not typed"
fi

# Enter the PIN once.
adb shell input text "$pin" >/dev/null 2>&1
unset pin
adb shell input keyevent KEYCODE_ENTER >/dev/null 2>&1

# Verify: give the keyguard a few seconds to go away.
i=0
while [ "$i" -lt 5 ]; do
  sleep 1
  showing=$(keyguard_showing) || showing=unknown
  if [ "$showing" = false ]; then
    finish "unlocked"
  fi
  i=$((i + 1))
done
fail 5 "still locked after one PIN attempt; not retrying"
