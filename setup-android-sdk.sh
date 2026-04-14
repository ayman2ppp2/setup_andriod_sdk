#!/usr/bin/env bash

set -e  # Stop on first error

# === Configuration ===
ANDROID_API_LEVEL="34"
ANDROID_BUILD_TOOLS="34.0.0"
CMDLINE_TOOLS_URL="https://dl.google.com/android/repository/commandlinetools-linux-11479570_latest.zip"

echo "=== Setting up Android SDK for Flutter on Linux ==="

# 1. Dependency Checks
for cmd in wget unzip java flutter; do
  if ! command -v "$cmd" &> /dev/null; then
    echo "Error: '$cmd' is not installed or not in your PATH."
    exit 1
  fi
done

# 2. Create SDK directory
export ANDROID_SDK_ROOT="$HOME/Android/Sdk"
mkdir -p "$ANDROID_SDK_ROOT"

# 3. Detect Shell and Configure PATH
USER_SHELL=$(basename "$SHELL")
echo "Detected default shell: $USER_SHELL"

CONFIGURED=false

if [[ "$USER_SHELL" == "bash" ]]; then
  PROFILE="$HOME/.bashrc"
  if ! grep -q "ANDROID_SDK_ROOT" "$PROFILE"; then
    echo -e "\n# Android SDK\nexport ANDROID_SDK_ROOT=\$HOME/Android/Sdk\nexport PATH=\$PATH:\$ANDROID_SDK_ROOT/cmdline-tools/latest/bin:\$ANDROID_SDK_ROOT/platform-tools:\$ANDROID_SDK_ROOT/emulator" >> "$PROFILE"
  fi
  CONFIGURED=true

elif [[ "$USER_SHELL" == "zsh" ]]; then
  PROFILE="$HOME/.zshrc"
  if ! grep -q "ANDROID_SDK_ROOT" "$PROFILE"; then
    echo -e "\n# Android SDK\nexport ANDROID_SDK_ROOT=\$HOME/Android/Sdk\nexport PATH=\$PATH:\$ANDROID_SDK_ROOT/cmdline-tools/latest/bin:\$ANDROID_SDK_ROOT/platform-tools:\$ANDROID_SDK_ROOT/emulator" >> "$PROFILE"
  fi
  CONFIGURED=true

elif [[ "$USER_SHELL" == "fish" ]]; then
  PROFILE="$HOME/.config/fish/config.fish"
  mkdir -p "$HOME/.config/fish"
  if [ ! -f "$PROFILE" ] || ! grep -q "ANDROID_SDK_ROOT" "$PROFILE"; then
    echo -e "\n# Android SDK\nset -gx ANDROID_SDK_ROOT \$HOME/Android/Sdk\nfish_add_path \$ANDROID_SDK_ROOT/cmdline-tools/latest/bin\nfish_add_path \$ANDROID_SDK_ROOT/platform-tools\nfish_add_path \$ANDROID_SDK_ROOT/emulator" >> "$PROFILE"
  fi
  CONFIGURED=true
fi

# Apply paths temporarily so the rest of the script can run
export PATH=$PATH:$ANDROID_SDK_ROOT/cmdline-tools/latest/bin:$ANDROID_SDK_ROOT/platform-tools:$ANDROID_SDK_ROOT/emulator

# 4. Download and setup cmdline-tools
if ! command -v sdkmanager &> /dev/null; then
  echo "Downloading Android command-line tools..."
  TMP_DIR=$(mktemp -d)
  cd "$TMP_DIR"
  wget -q "$CMDLINE_TOOLS_URL" -O cmdline-tools.zip
  unzip -q cmdline-tools.zip
  
  mkdir -p "$ANDROID_SDK_ROOT/cmdline-tools"
  rm -rf "$ANDROID_SDK_ROOT/cmdline-tools/latest"
  mv cmdline-tools "$ANDROID_SDK_ROOT/cmdline-tools/latest"
  
  cd ~
  rm -rf "$TMP_DIR"
  export PATH=$PATH:$ANDROID_SDK_ROOT/cmdline-tools/latest/bin
fi

echo "=== Installing Android SDK components ==="

# 5. Install components
yes | sdkmanager --sdk_root="${ANDROID_SDK_ROOT}" \
  "platform-tools" \
  "platforms;android-${ANDROID_API_LEVEL}" \
  "build-tools;${ANDROID_BUILD_TOOLS}" \
  "cmdline-tools;latest" \
  "emulator" > /dev/null

# 6. Accept licenses
echo "Accepting Android licenses..."
yes | sdkmanager --licenses > /dev/null || true

# 7. Configure Flutter
echo "Configuring Flutter..."
flutter config --android-sdk "$ANDROID_SDK_ROOT" > /dev/null

echo
echo "=== ✅ Setup complete! ==="

# 8. Post-installation instructions based on shell
if [ "$CONFIGURED" = true ]; then
  echo "Your PATH was automatically updated in $PROFILE."
  echo "Please restart your terminal or open a new tab for the changes to take effect."
elif [[ "$USER_SHELL" == "nu" ]]; then
  echo "⚠️  Nushell detected. You need to manually add the following to your env.nu file:"
  echo "---------------------------------------------------------------------------"
  echo "\$env.ANDROID_SDK_ROOT = (\$env.HOME | path join 'Android' 'Sdk')"
  echo "\$env.PATH = (\$env.PATH | split row (char esep) | append (\$env.ANDROID_SDK_ROOT | path join 'cmdline-tools' 'latest' 'bin') | append (\$env.ANDROID_SDK_ROOT | path join 'platform-tools') | append (\$env.ANDROID_SDK_ROOT | path join 'emulator'))"
  echo "---------------------------------------------------------------------------"
else
  echo "⚠️  Unrecognized shell ($USER_SHELL). Please manually add these paths to your shell configuration:"
  echo "ANDROID_SDK_ROOT=\$HOME/Android/Sdk"
  echo "PATH=\$PATH:\$ANDROID_SDK_ROOT/cmdline-tools/latest/bin:\$ANDROID_SDK_ROOT/platform-tools:\$ANDROID_SDK_ROOT/emulator"
fi

echo
echo "Running flutter doctor..."
flutter doctor
