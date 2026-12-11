#!/usr/bin/env bash
set -euo pipefail
app=build/ios/iphonesimulator/Runner.app
bundle_id="$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$app/Info.plist")"
xcrun simctl list devices available -j >/tmp/natsumori_capture_devices.json
device() {
  python3 - "$1" <<'PY'
import json, re, sys
with open('/tmp/natsumori_capture_devices.json') as file:
    devices = json.load(file)['devices']
pattern = sys.argv[1]
for version in sorted(devices, reverse=True):
    for d in devices[version]:
        if d.get('isAvailable') and re.fullmatch(pattern, d['name']):
            print(d['udid'])
            sys.exit()
raise SystemExit('No available simulator for ' + pattern)
PY
}
capture() {
  local output="$1" name="$2" udid
  udid="$(device "$name")"
  mkdir -p "app-store-preview/$output"
  echo "Booting $output: $udid"
  xcrun simctl boot "$udid" || true
  xcrun simctl bootstatus "$udid" -b
  xcrun simctl status_bar "$udid" override --time "9:41" --dataNetwork wifi --wifiMode active --wifiBars 3 --cellularMode active --cellularBars 4 --batteryLevel 100
  echo "Installing $bundle_id"
  xcrun simctl install "$udid" "$app"
  for item in '0:01_focus_timer' '1:02_summer_map' '2:03_focus_analysis'; do
    echo "Launching $item"
    SIMCTL_CHILD_NATSUMORI_CAPTURE_PAGE="${item%%:*}" xcrun simctl launch --terminate-running-process "$udid" "$bundle_id"
    sleep 12
    xcrun simctl io "$udid" screenshot "app-store-preview/$output/${item#*:}.png"
  done
  echo "Finished $output"
}
case "${1:-}" in
  iphone) capture iphone 'iPhone (16|17) Pro' ;;
  ipad) capture ipad 'iPad (Pro|Air) (13-inch|13 inch).*' ;;
  *) exit 2 ;;
esac
