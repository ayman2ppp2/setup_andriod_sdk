#!/usr/bin/env bash

set -e  # Stop on first error

echo "=== Setting up Android SDK for Flutter on Ubuntu ==="

# 1. Create SDK directory
mkdir -p $HOME/Android/Sdk
sudo chown -R $USER:$USER $HOME/Android/Sdk

# 2. Set environment variables
if ! grep -q "ANDROID_SDK_ROOT" ~/.bashrc; then
  echo 'export ANDROID_SDK_ROOT=$HOME/Android/Sdk' >> ~/.bashrc
  echo 'export PATH=$PATH:$ANDROID_SDK_ROOT/cmdline-tools/latest/bin:$ANDROID_SDK_ROOT/platform-tools:$ANDROID_SDK_ROOT/emulator' >> ~/.bashrc
  source ~/.bashrc
fi

export ANDROID_SDK_ROOT=$HOME/Android/Sdk
export PATH=$PATH:$ANDROID_SDK_ROOT/cmdline-tools/latest/bin:$ANDROID_SDK_ROOT/platform-tools:$ANDROID_SDK_ROOT/emulator

# 3. Verify sdkmanager exists
if ! command -v sdkmanager &> /dev/null; then
  echo "sdkmanager not found. Installing Android command-line tools..."
  mkdir -p $ANDROID_SDK_ROOT/cmdline-tools
  cd $ANDROID_SDK_ROOT/cmdline-tools
  wget https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip -O cmdline-tools.zip
  unzip cmdline-tools.zip -d latest
  rm cmdline-tools.zip
  cd ~
  export PATH=$PATH:$ANDROID_SDK_ROOT/cmdline-tools/latest/bin
fi

echo "=== Installing Android SDK components ==="

# 4. Install essential SDK components
sdkmanager --sdk_root=${ANDROID_SDK_ROOT} \
  "platform-tools" \
  "platforms;android-33" \
  "build-tools;33.0.2" \
  "cmdline-tools;latest" \
  "emulator"

# (Optional) Install a system image if you plan to run Android emulators
# sdkmanager "system-images;android-33;google_apis;x86_64"

# 5. Accept all licenses
yes | sdkmanager --licenses || true

# 6. Tell Flutter where the SDK is
flutter config --android-sdk $ANDROID_SDK_ROOT

echo
echo "=== ✅ Setup complete! ==="
flutter doctor
