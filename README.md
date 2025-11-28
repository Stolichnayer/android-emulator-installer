# Android Emulator Installer (Command-Line Only)

This repository provides a fully automated Bash script that installs the **Android Emulator** using **only Android command-line tools**, without requiring Android Studio.
It is designed for **pentesters, researchers, and developers** who want a lightweight, scriptable, and reproducible Android environment.

---

![Demo Video](running_script.gif)


## 📜 Script Overview

* CLI-only installation — no Android Studio required
* Installs required system dependencies (QEMU/KVM, libvirt, Java, etc.)
* Downloads the latest Android Command-Line Tools directly from Google
* Installs:

  * Platform-tools (ADB)
  * Emulator binaries
  * Latest Android build-tools
  * Android 28 Google APIs x86_64 system image
* Automatically accepts all Android licenses
* Creates an **AVD named `pentest_emulator`**
* Generates a **desktop launcher shortcut**

---

## 📦 Requirements

* Linux (tested on Ubuntu/Debian)
* Hardware virtualization enabled (Intel VT-x / AMD-V)
* Internet connection

---

## 🔧 Installation & Usage

### 1. Make the script executable

```bash
sudo chmod +x install_android_emulator.sh
```

### 2. Run the installer script
```bash

./install_android_emulator.sh

```
---

## ▶️ Launching the Emulator

#### Run the emulator from the created Desktop Shortcut at

`~/Desktop/Android_Emulator.desktop`

#### or run the emulator manually with:

```
$HOME/Android/emulator/emulator -avd pentest_emulator -writable-system -gpu swiftshader_indirect -netdelay none -netspeed full
```



