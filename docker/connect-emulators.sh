#!/bin/bash
# Keeps adb connected to whichever emulators are running.
adb=${ADB:-adb}

while sleep 3; do
  [ -x "$(command -v "$adb")" ] || continue
  for device in android-{12..17}; do
    getent hosts "$device" || continue
    "$adb" devices | grep -q "^$device:5555[[:space:]]*device" && continue
    # adb keeps a dead entry if it connected before the emulator was up.
    "$adb" disconnect "$device:5555"
    timeout 5 "$adb" connect "$device:5555"
  done > /dev/null 2>&1
done
