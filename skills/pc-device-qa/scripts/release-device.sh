#!/bin/sh
# Hand the Android test device back: stay-awake off, display off.
# Run at the end of every device task, also after a failure. Safe to run on a device that is
# already asleep or locked; it does not need the PIN.
#
# Usage: release-device.sh [serial]
#   serial  device serial; defaults to $ANDROID_SERIAL, else the only attached device
#
# Exit codes:
#   0  stay_on_while_plugged_in is 0 and the display is off
#   1  usage error, adb missing, or the setting or the display did not change
#   2  no device (not attached, offline, or several devices and no serial)
#   3  device unauthorized

set -u

SCRIPT_NAME=release-device
# shellcheck source=SCRIPTDIR/device-common.sh
. "$(dirname "$0")/device-common.sh"

case "${1:-}" in
  -*) fail 1 "usage: release-device.sh [serial]" ;;
esac
if [ "$#" -gt 1 ]; then
  fail 1 "usage: release-device.sh [serial]"
fi
if [ "$#" -eq 1 ]; then
  ANDROID_SERIAL=$1
  export ANDROID_SERIAL
fi

require_device

# Setting first: with it still on, the display would not stay off.
adb shell settings put global stay_on_while_plugged_in 0 >/dev/null 2>&1
[ "$(stay_on_setting)" = 0 ] || fail 1 "could not set stay_on_while_plugged_in to 0"

# KEYCODE_SLEEP only switches off (unlike POWER, it never wakes an off display).
adb shell input keyevent KEYCODE_SLEEP >/dev/null 2>&1
i=0
while [ "$i" -lt 5 ]; do
  state=$(wakefulness)
  case "$state" in
    Asleep | Dozing)
      log "display off ($state), stay_on_while_plugged_in=0"
      exit 0
      ;;
  esac
  sleep 1
  i=$((i + 1))
done
fail 1 "display still on (wakefulness '${state:-unknown}'); stay_on_while_plugged_in=0"
