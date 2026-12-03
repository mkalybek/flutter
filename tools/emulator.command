#!/bin/bash
# Starts the Android emulator flutter_pixel (if it is not running yet) and waits until it has booted.
#   Double-click in Finder, or:  tools/emulator.command
#   Start and run a project:     tools/emulator.command practice_11_12_users_api
SDK="$HOME/Library/Android/sdk"
ADB="$SDK/platform-tools/adb"
export PATH="/opt/homebrew/bin:$PATH" # flutter, when double-clicked from Finder

if ! "$ADB" devices | grep -q '^emulator-'; then
  echo "Starting emulator flutter_pixel..."
  nohup "$SDK/emulator/emulator" -avd flutter_pixel >/dev/null 2>&1 &
fi
"$ADB" wait-for-device
until [ "$("$ADB" shell getprop sys.boot_completed | tr -d '\r')" = 1 ]; do sleep 2; done
echo "Emulator ready."

if [ -n "$1" ]; then
  cd "$(dirname "$0")/.." && cd "$1" && flutter run -d "$("$ADB" devices | grep -o '^emulator-[0-9]*' | head -1)"
fi
