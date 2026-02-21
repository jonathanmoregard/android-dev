# Start with a robust standard - Ubuntu 22.04
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# 1. Install System Dependencies & Java 17 (Standard for modern Android)
RUN apt-get update && apt-get install -y \
    openjdk-17-jdk \
    wget \
    unzip \
    git \
    python3 \
    python3-pip \
    curl \
    usbutils \
    && rm -rf /var/lib/apt/lists/*

# 2. Setup Android SDK Environment Variables
ENV ANDROID_HOME=/opt/android-sdk
ENV PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools

# 3. Download & Install Android Command Line Tools
# We use a specific version known to be stable.
RUN mkdir -p $ANDROID_HOME/cmdline-tools && \
    wget -q https://dl.google.com/android/repository/commandlinetools-linux-10406996_latest.zip -O /tmp/tools.zip && \
    unzip -q /tmp/tools.zip -d $ANDROID_HOME/cmdline-tools && \
    mv $ANDROID_HOME/cmdline-tools/cmdline-tools $ANDROID_HOME/cmdline-tools/latest && \
    rm /tmp/tools.zip

# 4. Install Platforms and Build Tools
# We accept licenses automatically to prevent build failures.
RUN yes | sdkmanager --licenses > /dev/null && \
    sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0"

# 5. Install Python dependencies for the AI Agent
# 'pure-python-adb' allows the agent to control the device via Python scripts easily
RUN pip3 install pure-python-adb

WORKDIR /workspace
