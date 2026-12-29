# FVM and the Android SDK. Flutter itself is not in the image: FVM downloads the
# version in .fvmrc to a volume the first time it is needed.
FROM eclipse-temurin:21-jdk

ARG FVM_VERSION=4.4.1
ARG FVM_SHA256=a68a058d859378fbf94a0a84032f170ce67f87f35937eaf860f9a463f1f38a2e
ARG CMDLINE_TOOLS_VERSION=16111833
# Gradle downloads any other Android packages a project asks for.
ARG ANDROID_PACKAGES="platforms;android-36 platforms;android-37.0 build-tools;36.0.0 cmake;3.22.1 ndk;28.2.13676358"
# Match the host user so files written to the project are not owned by root.
ARG UID=1000
ARG GID=1000

# The base image's "ubuntu" user can share this UID, and Java would then use its
# home directory instead of ours.
RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    ca-certificates curl git less openssh-client unzip xz-utils zip \
  && rm -rf /var/lib/apt/lists/* \
  && { ! id ubuntu > /dev/null 2>&1 || userdel -r ubuntu 2> /dev/null; } \
  && groupadd -o -g "$GID" dev \
  && useradd -o -m -u "$UID" -g "$GID" -s /bin/bash dev

RUN curl -fsSL -o /tmp/fvm.tar.gz "https://github.com/leoafarias/fvm/releases/download/${FVM_VERSION}/fvm-${FVM_VERSION}-linux-x64.tar.gz" \
  && echo "${FVM_SHA256}  /tmp/fvm.tar.gz" | sha256sum -c - \
  && tar -xzf /tmp/fvm.tar.gz -C /opt \
  && ln -s /opt/fvm/fvm /usr/local/bin/fvm \
  && rm /tmp/fvm.tar.gz
COPY flutter-shim.sh /usr/local/bin/flutter
COPY flutter-shim.sh /usr/local/bin/dart

ENV ANDROID_HOME=/home/dev/android-sdk \
    ANDROID_USER_HOME=/home/dev/.android \
    FVM_CACHE_PATH=/home/dev/fvm \
    GRADLE_USER_HOME=/home/dev/.gradle \
    PUB_CACHE=/home/dev/.pub-cache \
    PATH=/home/dev/android-sdk/cmdline-tools/latest/bin:/home/dev/android-sdk/platform-tools:$PATH

USER dev

# Created here so the volumes mounted over them are writable.
RUN mkdir -p "$ANDROID_USER_HOME" "$FVM_CACHE_PATH" "$GRADLE_USER_HOME" "$PUB_CACHE"

RUN curl -fsSL -o /tmp/tools.zip "https://dl.google.com/android/repository/commandlinetools-linux-${CMDLINE_TOOLS_VERSION}_latest.zip" \
  && mkdir -p "$ANDROID_HOME/cmdline-tools" \
  && unzip -q /tmp/tools.zip -d "$ANDROID_HOME/cmdline-tools" \
  && mv "$ANDROID_HOME/cmdline-tools/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest" \
  && rm /tmp/tools.zip \
  && yes | sdkmanager --licenses > /dev/null \
  && sdkmanager --install platform-tools $ANDROID_PACKAGES > /dev/null

# A full git mirror only helps with many versions, and makes the first install
# take more than twice as long.
ENV FVM_USE_GIT_CACHE=false

WORKDIR /workspace
CMD ["bash"]
