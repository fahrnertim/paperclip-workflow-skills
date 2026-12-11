---
name: pc-device-qa
description: Wake and unlock the Android test device with the test PIN before device work and switch its display off again afterwards, without the PIN ever leaving the environment. Use for any task on the test device - screenshots, screen recordings, installs, logcat, driving the UI.
---

# pc-device-qa

The test device has a screen lock with a dedicated test PIN, and its display is **off by default**:
it runs 24/7 and an OLED display left on burns in. Screenshots, installs and UI input fail or show
only the lock screen while it is locked. Two scripts next to this file handle it:
`scripts/unlock-device.sh` wakes and unlocks it, `scripts/release-device.sh` switches the display
off again. The project's `docs/agents/qa.md` still names the app, its commands and its log tags;
this skill is only about the device.

## When

1. **Unlock** before each batch of device work: a screenshot or screen recording, an install, a
   logcat capture, anything that taps or types. It wakes the display and enters the PIN only if the
   lock is showing, so call it again whenever the screen may have gone off in between (a long build,
   a long wait).
2. **Release** at the end of every device task, **also when it failed or you stop early**. It turns
   stay-awake off and the display off, and needs no PIN.

```sh
sh <this skill's directory>/scripts/unlock-device.sh [serial]               # serial from ANDROID_SERIAL, else the only device
sh <this skill's directory>/scripts/unlock-device.sh --stay-awake [serial]  # long UI session, see below
sh <this skill's directory>/scripts/release-device.sh [serial]
```

**Long UI sessions:** if one run drives the UI for long enough that the screen would turn off in
between, unlock with `--stay-awake`. It sets `stay_on_while_plugged_in` to 3 for this run only;
the release sets it back to 0. Background tests (hours of tracking, for example) do not need the
display on: unlock, start them, release.

The PIN comes from the environment variable `TEST_DEVICE_PIN`, a Paperclip secret bound to your
agent. The script reads it there; you never need to see it.

## The PIN is secret

- Never write the PIN anywhere: not in comments, issue documents, commits, files, memory, or command
  lines. Do not set it inline (`TEST_DEVICE_PIN=… sh unlock-device.sh` puts it into the run log).
- Never print the environment (`env`, `printenv`, `set`, `echo $TEST_DEVICE_PIN`) and never run the
  script with `sh -x`.
- Do not type the PIN yourself with `adb shell input text`. Only the script enters it.

## Exit codes of `unlock-device.sh`

| Code | Meaning | What you do |
|---|---|---|
| 0 | Display on and unlocked | Carry on |
| 1 | adb missing, bad usage, or the lock state could not be read | Stop and report |
| 2 | No device (not attached, offline, several and no serial) | Stop and report |
| 3 | Unauthorized | Stop and report: the owner must accept the USB debugging prompt |
| 4 | Locked and `TEST_DEVICE_PIN` missing or not digits | Stop and report: the secret is not bound to your agent |
| 5 | Still locked after one PIN attempt | Stop and report; **do not run it again** |
| 6 | The PIN pad did not appear; the PIN was not typed | Stop and report, with a screenshot of the lock screen |

`release-device.sh` exits 0 when the display is off and `stay_on_while_plugged_in` is back at 0;
2 and 3 mean the same as above, 1 that the setting or the display did not change. A non-zero release goes into your report on the issue too.

On any failure: release the device, stop the device work, say on the issue which code and message
you got, and end the run with the issue waiting on the owner (a question card, as your instructions
describe). Do not retry a code 5: each wrong attempt counts towards the device's lockout. Never guess a PIN, and never
work around the lock (no `locksettings`, no changing the lock or display settings, no other unlock
method).

## Device facts

- **The PIN is typed only into the PIN pad.** After the swipe, the script checks with a UI dump that
  SystemUI's PIN field (`com.android.systemui:id/pinEntry`) is showing and empty, so the PIN can
  never land in an app's text field, a screenshot or a log. On a device with a different lock screen
  that field may never be found: the script then exits 6 every time. That is safe, but the unlock
  is unavailable on that device; say so on the issue.
- **Screenshots of the PIN pad are black** (it is a secure window). App screens after the unlock are not.
- **After a reboot** the owner unlocks the device once by hand. Until then, adb may not work
  (code 2 or 3) or the PIN may not take (code 5). If the device rebooted, say so on the issue.
- **The display stays off** outside a run. "Stay awake while charging" is off; only `--stay-awake`
  switches it on for one run, and the release switches it off. Never change it any other way.
- Do not change the lock settings. The release turns the display off; the lock comes back on its own.
