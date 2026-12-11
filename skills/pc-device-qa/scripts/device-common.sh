# Shared by unlock-device.sh and release-device.sh; sourced, not run.
# shellcheck shell=sh

# Set before sourcing: SCRIPT_NAME
log() { printf '%s: %s\n' "$SCRIPT_NAME" "$*"; }
fail() {
  code=$1
  shift
  printf '%s: %s\n' "$SCRIPT_NAME" "$*" >&2
  exit "$code"
}

# Exits 1 (adb missing), 2 (no device) or 3 (unauthorized) unless exactly one usable device is selected.
require_device() {
  command -v adb >/dev/null 2>&1 || fail 1 "adb not found on PATH"
  state_err=$(adb get-state 2>&1 >/dev/null)
  state=$(adb get-state 2>/dev/null)
  case "$state" in
    device) return 0 ;;
  esac
  case "$state_err" in
    *unauthorized*) fail 3 "device unauthorized: accept the USB debugging prompt on the device" ;;
    *"more than one"*) fail 2 "more than one device attached: pass the serial or set ANDROID_SERIAL" ;;
  esac
  fail 2 "no device: adb get-state says '${state:-$state_err}'"
}

# Prints Awake, Asleep, Dozing or Dreaming (empty if unreadable).
wakefulness() {
  adb shell dumpsys power 2>/dev/null | sed -n 's/^ *mWakefulness=\([A-Za-z][A-Za-z]*\).*/\1/p' | head -n 1
}

# Prints the global stay_on_while_plugged_in value (0 = display may turn off).
stay_on_setting() {
  adb shell settings get global stay_on_while_plugged_in 2>/dev/null | tr -d '\r'
}
