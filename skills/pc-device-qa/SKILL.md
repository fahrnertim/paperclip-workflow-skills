---
name: pc-device-qa
description: Wake and unlock the Android test device with the test PIN before any device work, without the PIN ever leaving the environment. Use before taking screenshots or screen recordings, installing a build, capturing logcat or driving the UI on the test device.
---

# pc-device-qa

The test device has a screen lock with a dedicated test PIN. Screenshots, installs and UI input fail
or show only the lock screen while it is locked. This skill unlocks it with
`scripts/unlock-device.sh`, next to this file. The project's `docs/agents/qa.md` still names the app,
its commands and its log tags; this skill is only about the device.

## When

Run the script before each batch of device work: a screenshot or screen recording, an install, a
logcat capture, anything that taps or types. It is idempotent: an unlocked device is left alone, so
call it again whenever the screen may have gone off in between (a long build, a long wait).

```sh
sh <this skill's directory>/scripts/unlock-device.sh            # serial from ANDROID_SERIAL, else the only device
sh <this skill's directory>/scripts/unlock-device.sh <serial>
```

The PIN comes from the environment variable `TEST_DEVICE_PIN`, a Paperclip secret bound to your
agent. The script reads it there; you never need to see it.

## The PIN is secret

- Never write the PIN anywhere: not in comments, issue documents, commits, files, memory, or command
  lines. Do not set it inline (`TEST_DEVICE_PIN=… sh unlock-device.sh` puts it into the run log).
- Never print the environment (`env`, `printenv`, `set`, `echo $TEST_DEVICE_PIN`) and never run the
  script with `sh -x`.
- Do not type the PIN yourself with `adb shell input text`. Only the script enters it.

## Exit codes

| Code | Meaning | What you do |
|---|---|---|
| 0 | Unlocked, or was already | Carry on |
| 1 | adb missing, bad usage, or the lock state could not be read | Stop and report |
| 2 | No device (not attached, offline, several and no serial) | Stop and report |
| 3 | Unauthorized | Stop and report: the owner must accept the USB debugging prompt |
| 4 | Locked and `TEST_DEVICE_PIN` missing or not digits | Stop and report: the secret is not bound to your agent |
| 5 | Still locked after one PIN attempt | Stop and report; **do not run it again** |

On any failure: stop the device work, say on the issue which code and message you got, and end the
run with the issue waiting on the owner (a question card, as your instructions describe). Do not
retry a code 5: each wrong attempt counts towards the device's lockout. Never guess a PIN, and never
work around the lock (no `locksettings`, no changing the lock or display settings, no other unlock
method).

## Device facts

- **After a reboot** the owner unlocks the device once by hand. Until then, adb may not work
  (code 2 or 3) or the PIN may not take (code 5). If the device rebooted, say so on the issue.
- **"Stay awake while charging"** (developer options) should be on, so the screen stays on between
  steps. If the screen keeps turning off during a run, mention it on the issue; do not change the
  setting yourself.
- Leave the device unlocked when you are done; do not lock it or change its lock settings.
