#!/bin/bash
# Creates the virtual device on first start, then runs it until the container stops.
set -e

adb start-server

# The emulator only listens on localhost, so pass adb on to other containers.
LOCAL_IP=$(ip -4 -o addr show eth0 | awk '{print $4}' | cut -d/ -f1)
socat "tcp-listen:5555,bind=$LOCAL_IP,fork" tcp:127.0.0.1:5555 &

if [ ! -d /data/android.avd ]; then
  echo no | avdmanager create avd --name android --package "$SYSTEM_IMAGE" --device pixel
fi

EMULATOR_PID=

# Without this, Docker would kill the emulator, which can lose recent writes and
# leave a lock in /data that blocks the next start.
stop_emulator() {
  trap '' TERM INT
  echo "Stopping the emulator ..."
  [ -n "$EMULATOR_PID" ] || exit 0
  timeout 10 adb shell -n sync || true
  timeout 10 adb emu kill || true
  for _ in $(seq 20); do
    kill -0 "$EMULATOR_PID" 2> /dev/null || return 0
    sleep 1
  done
  kill -TERM "$EMULATOR_PID" 2> /dev/null || true
}
trap stop_emulator TERM INT

# Animations make tests slower and less reliable.
(
  adb wait-for-device
  until [ "$(adb shell -n getprop sys.boot_completed | tr -d '\r')" = 1 ]; do sleep 2; done
  for scale in window_animation_scale transition_animation_scale animator_duration_scale; do
    adb shell -n settings put global "$scale" 0
  done
  # "App isn't responding" dialogs from a busy system would cover the app.
  adb shell -n settings put global hide_error_dialogs 1
  echo "Android $(adb shell -n getprop ro.build.version.release | tr -d '\r') is ready."
) &

emulator -avd android -no-window -no-audio -no-boot-anim -no-snapshot \
  -gpu swiftshader_indirect -skip-adb-auth \
  -memory "${MEMORY:-2048}" -cores "${CORES:-2}" &
EMULATOR_PID=$!

# A signal interrupts `wait`, so keep waiting until the emulator is gone.
while true; do
  STATUS=0
  wait "$EMULATOR_PID" || STATUS=$?
  kill -0 "$EMULATOR_PID" 2> /dev/null || break
done
exit "$STATUS"
