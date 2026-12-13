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
  perl -e 'alarm shift; exec @ARGV' 190 xcrun simctl bootstatus "$udid" -b || true
  perl -e 'alarm shift; exec @ARGV' 12 xcrun simctl status_bar "$udid" override --time "9:41" --dataNetwork wifi --wifiMode active --wifiBars 3 --batteryLevel 100 || true
  echo "Installing $bundle_id"
  perl -e 'alarm shift; exec @ARGV' 45 xcrun simctl install "$udid" "$app"
  container="$(xcrun simctl get_app_container "$udid" "$bundle_id" data)"
  for item in '0:01_focus_timer' '1:02_summer_map' '2:03_focus_analysis' '3:04_settings'; do
    echo "Launching $item"
    printf '%s' "${item%%:*}" >"$container/tmp/natsumori_preview_page"
    perl -e 'alarm shift; exec @ARGV' 45 xcrun simctl launch --terminate-running-process "$udid" "$bundle_id"
    sleep 12
    perl -e 'alarm shift; exec @ARGV' 45 xcrun simctl io "$udid" screenshot "app-store-preview/$output/${item#*:}.png"
  done
  echo "Finished $output"
}
case "${1:-}" in
  iphone) capture iphone 'iPhone (16|17|18) Pro' ;;
  ipad) capture ipad 'iPad (Pro|Air) (13-inch|13 inch).*' ;;
  *) exit 2 ;;
esac
