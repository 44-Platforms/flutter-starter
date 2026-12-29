# One Android emulator, without a window.
FROM eclipse-temurin:21-jdk

ARG CMDLINE_TOOLS_VERSION=16111833

RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    ca-certificates curl iproute2 libasound2t64 libgl1 libnss3 libpulse0 \
    libx11-6 libxcb1 libxkbcommon0 socat unzip \
  && rm -rf /var/lib/apt/lists/*

ENV ANDROID_SDK_ROOT=/opt/android \
    ANDROID_AVD_HOME=/data \
    PATH=/opt/android/cmdline-tools/latest/bin:/opt/android/platform-tools:/opt/android/emulator:$PATH

RUN mkdir -p /data /root/.android "$ANDROID_SDK_ROOT/cmdline-tools" \
  && curl -fsSL -o /tmp/tools.zip "https://dl.google.com/android/repository/commandlinetools-linux-${CMDLINE_TOOLS_VERSION}_latest.zip" \
  && unzip -q /tmp/tools.zip -d "$ANDROID_SDK_ROOT/cmdline-tools" \
  && mv "$ANDROID_SDK_ROOT/cmdline-tools/cmdline-tools" "$ANDROID_SDK_ROOT/cmdline-tools/latest" \
  && rm /tmp/tools.zip \
  && yes | sdkmanager --licenses > /dev/null \
  && sdkmanager --install platform-tools emulator > /dev/null

# Everything above is shared by all Android releases.
# google_atd is Google's image for automated tests. It is lighter than a normal
# one: no home screen, Play Store, Chrome or Settings app.
ARG API_LEVEL
ENV SYSTEM_IMAGE="system-images;android-${API_LEVEL};google_atd;x86_64"
RUN sdkmanager --install "$SYSTEM_IMAGE" > /dev/null

COPY start-emulator.sh /opt/
HEALTHCHECK --interval=5s --timeout=5s --start-period=5m --retries=3 \
  CMD [ "$(adb shell -n getprop sys.boot_completed | tr -d '\r')" = 1 ]
CMD ["/opt/start-emulator.sh"]
