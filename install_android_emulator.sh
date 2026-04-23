#!/usr/bin/env bash
set -e

cat << "EOF"

         ____           ______
        / __ \_      __/ ____/
       / /_/ / | /| / / /     
      / ____/| |/ |/ / /___   
     /_/     |__/|__/\____/   
                                           
     ____   __  __               _               _____                      _ _           _______                   
    / __ \ / _|/ _|             (_)             / ____|                    (_) |         |__   __|                  
   | |  | | |_| |_ ___ _ __  ___ ___   _____   | (___   ___  ___ _   _ _ __ _| |_ _   _     | | ___  __ _ _ __ ___  
   | |  | |  _|  _/ _ \ '_ \/ __| \ \ / / _ \   \___ \ / _ \/ __| | | | '__| | __| | | |    | |/ _ \/ _` | '_ ` _ \ 
   | |__| | | | ||  __/ | | \__ \ |\ V /  __/   ____) |  __/ (__| |_| | |  | | |_| |_| |    | |  __/ (_| | | | | | |
    \____/|_| |_| \___|_| |_|___/_| \_/ \___|  |_____/ \___|\___|\__,_|_|  |_|\__|\__, |    |_|\___|\__,_|_| |_| |_|
                                                                                  __/ /                           
                                                                                 |___/                             
EOF

ANDROID_HOME="$HOME/Android"
CMDLINE_TOOLS_DIR="$ANDROID_HOME/cmdline-tools"

echo " Welcome to Android emulator installer!
"
echo "[+] Installing required packages..."
sudo apt update
sudo apt install -y curl unzip wget libvirt-clients libvirt-daemon-system qemu-kvm

echo "[+] Installing Java..."
sudo apt install -y openjdk-17-jdk

echo "[+] Setting JAVA_HOME..."
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export PATH=$PATH:$JAVA_HOME/bin

echo "[+] Fetching latest Android command-line tools version..."
SDK_TOOLS_ZIP=$(curl -s https://dl.google.com/android/repository/repository2-1.xml | \
    grep -A 50 'path="cmdline-tools;latest"' | \
    head -n 60 | \
    grep 'commandlinetools-linux' | \
    head -1 | \
    grep -o 'commandlinetools-linux-[^<]*')

if [ -z "$SDK_TOOLS_ZIP" ]; then
    echo "[-] Error: Could not fetch latest tools version"
    exit 1
fi

echo "[+] Latest version: $SDK_TOOLS_ZIP"

mkdir -p "$ANDROID_HOME"
cd "$ANDROID_HOME"

echo "[+] Downloading Android command-line tools..."
wget -O "$SDK_TOOLS_ZIP" "https://dl.google.com/android/repository/${SDK_TOOLS_ZIP}"

echo "[+] Extracting command-line tools..."
# Remove any existing installation to avoid conflicts
rm -rf "$CMDLINE_TOOLS_DIR"
mkdir -p "$CMDLINE_TOOLS_DIR"

unzip "$SDK_TOOLS_ZIP" -d "$CMDLINE_TOOLS_DIR"

# Move the inner cmdline-tools folder to tools
mv "$CMDLINE_TOOLS_DIR/cmdline-tools" "$CMDLINE_TOOLS_DIR/tools"
rm "$SDK_TOOLS_ZIP"

export ANDROID_HOME="$ANDROID_HOME"
export PATH="$PATH:$ANDROID_HOME/cmdline-tools/tools/bin"
export PATH="$PATH:$ANDROID_HOME/platform-tools"

echo "[+] Android command-line tools installed successfully!"
echo "[+] ANDROID_HOME set to: $ANDROID_HOME"

echo "[+] Accepting licenses..."
yes | sdkmanager --licenses

echo "[+] Installing platform tools..."
sdkmanager "platform-tools"

echo "[+] Installing emulator..."
sdkmanager "emulator"

echo "[+] Installing system image for emulator (Google APIs x86_64, Android 28)..."
sdkmanager "system-images;android-28;google_apis;x86_64"

echo "[+] Installing build-tools..."
LATEST_BUILD_TOOLS=$(sdkmanager --list | grep "build-tools;" | grep -v "Obsolete" | awk '{print $1}' | sort -V | tail -1)
sdkmanager "$LATEST_BUILD_TOOLS"

 AVD_NAME="pentest_emulator"

echo "[+] Creating Android Virtual Device: $AVD_NAME"
echo "no" | avdmanager create avd \
  --name "$AVD_NAME" \
  --package "system-images;android-28;google_apis;x86_64" \
  --device "pixel"

export PATH="$PATH:$ANDROID_HOME/emulator"

echo "[+] Creating desktop shortcut..."

# Create desktop shortcut file
SHORTCUT_FILE="$HOME/Desktop/Android_Emulator.desktop"

cat > "$SHORTCUT_FILE" << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Android Emulator
Comment=Launch Android Emulator for Pentesting
Exec=$HOME/Android/emulator/emulator -avd $AVD_NAME -writable-system -gpu host -netdelay none -netspeed full -memory 4096 -cores 4
Icon=android
Terminal=true
StartupNotify=false
Categories=Development;
EOF

# Make the shortcut executable
chmod +x "$SHORTCUT_FILE"

# Register the shortcut to avoid "Allow Launching" prompt
if command -v gio &> /dev/null; then
    gio set "$SHORTCUT_FILE" "metadata::trusted" true
fi

echo "[+] Desktop shortcut created: $SHORTCUT_FILE"

echo "[+] Setup complete!"

echo " 
 Run your emulator with:
"
echo "  $HOME/Android/emulator/emulator -avd $AVD_NAME -writable-system -gpu swiftshader_indirect -netdelay none -netspeed full"
echo "
 or use the created Desktop shortcut."

