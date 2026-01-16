#!/bin/bash
export MY_SDK="/home/kaljit/my-sdk"
# Clean up previous attempt
rm -rf "$MY_SDK"
mkdir -p "$MY_SDK"

# 1. Platforms (Deep link contents so we can add new ones)
mkdir -p "$MY_SDK/platforms"
ln -sf /opt/android-sdk/platforms/* "$MY_SDK/platforms/"

# 2. Build Tools (Deep link contents)
mkdir -p "$MY_SDK/build-tools"
ln -sf /opt/android-sdk/build-tools/* "$MY_SDK/build-tools/"

# 3. Other components (Link entire directory)
# If Gradle wants to update these, it will remove the link and install new directory, which works!
ln -sf /opt/android-sdk/platform-tools "$MY_SDK/platform-tools"
ln -sf /opt/android-sdk/cmdline-tools "$MY_SDK/cmdline-tools"
ln -sf /opt/android-sdk/tools "$MY_SDK/tools"

# 4. Licenses (Copy to allow appending)
mkdir -p "$MY_SDK/licenses"
cp /opt/android-sdk/licenses/* "$MY_SDK/licenses/" 2>/dev/null || true

# 5. Write local.properties (Just in case, though we use env var)
printf "sdk.dir=$MY_SDK\nflutter.sdk=/usr/lib/flutter\n" > android/local.properties

echo "SDK wrapper setup complete (Deep Linked) at $MY_SDK"
