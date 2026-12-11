#!/bin/sh
# Wake and unlock the Android test device with the test PIN.
#
# Usage: unlock-device.sh [serial]
#   serial           device serial; defaults to $ANDROID_SERIAL, else the only attached device
#   TEST_DEVICE_PIN  the test PIN (digits only), read from the environment; never printed
#
# Exit codes:
#   0  unlocked (or was already unlocked; nothing was touched then)
#   1  usage error, adb missing, or the lock state could not be read
#   2  no device (not attached, offline, or several devices and no serial)
#   3  device unauthorized (accept the USB debugging prompt on the device)
#   4  device is locked and TEST_DEVICE_PIN is not set or not digits only
#   5  still locked after one PIN attempt (wrong PIN, or adb not trusted before first unlock)
#
# One PIN attempt per call, never more: repeated wrong PINs make the device lock out.
# The PIN is never echoed and this script never runs with `set -x`.

set -u
set +x

log() { printf 'unlock-device: %s\n' "$*"; }
fail() {
  code=$1
  shift
  printf 'unlock-device: %s\n' "$*" >&2
  exit "$code"
}

if [ "$#" -gt 1 ]; then
  fail 1 "usage: unlock-device.sh [serial]"
fi
if [ "$#" -eq 1 ]; then
  ANDROID_SERIAL=$1
  export ANDROID_SERIAL
fi

command -v adb >/dev/null 2>&1 || fail 1 "adb not found on PATH"

# 1. Is the device there and authorized?
state_err=$(adb get-state 2>&1 >/dev/null)
state=$(adb get-state 2>/dev/null)
case "$state" in
  device) ;;
  *)
    case "$state_err" in
      *unauthorized*) fail 3 "device unauthorized: accept the USB debugging prompt on the device" ;;
      *"more than one"*) fail 2 "more than one device attached: pass the serial or set ANDROID_SERIAL" ;;
    esac
    fail 2 "no device: adb get-state says '${state:-$state_err}'"
    ;;
esac

# 2. Is the keyguard showing? Prints true or false; returns 1 if it cannot tell.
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

showing=$(keyguard_showing) || fail 1 "could not read the keyguard state from dumpsys"
if [ "$showing" = false ]; then
  log "already unlocked; nothing to do"
  exit 0
fi

# 3. Locked: the PIN must be there before the device is touched.
pin=${TEST_DEVICE_PIN:-}
[ -n "$pin" ] || fail 4 "device is locked and TEST_DEVICE_PIN is not set"
case "$pin" in
  *[!0-9]*) fail 4 "TEST_DEVICE_PIN must contain digits only" ;;
esac

# 4. Wake, swipe up to the PIN pad, enter the PIN once.
adb shell input keyevent KEYCODE_WAKEUP >/dev/null 2>&1
sleep 1
size=$(adb shell wm size 2>/dev/null | tail -n 1 | sed 's/.*: *//' | tr -d '\r')
width=${size%x*}
height=${size#*x}
case "$width$height" in
  '' | *[!0-9]*) width=1080 height=2340 ;;
esac
x=$((width / 2))
adb shell input swipe "$x" $((height * 4 / 5)) "$x" $((height / 5)) 300 >/dev/null 2>&1
sleep 1
adb shell input text "$pin" >/dev/null 2>&1
unset pin
adb shell input keyevent KEYCODE_ENTER >/dev/null 2>&1

# 5. Verify: give the keyguard a few seconds to go away.
i=0
while [ "$i" -lt 5 ]; do
  sleep 1
  showing=$(keyguard_showing) || showing=unknown
  if [ "$showing" = false ]; then
    log "unlocked"
    exit 0
  fi
  i=$((i + 1))
done
fail 5 "still locked after one PIN attempt; not retrying"
