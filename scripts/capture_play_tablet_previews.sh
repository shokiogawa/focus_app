#!/usr/bin/env bash
set -euo pipefail
package=com.shokiogawa.focus_app
adb install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell cmd locale set-app-locales "$package" --user 0 ja-JP
adb shell settings put global sysui_demo_allowed 1
adb shell am broadcast -a com.android.systemui.demo -e command enter
adb shell am broadcast -a com.android.systemui.demo -e command clock -e hhmm 1630
adb shell am broadcast -a com.android.systemui.demo -e command battery -e level 100 -e plugged false
adb shell am broadcast -a com.android.systemui.demo -e command notifications -e visible false
python3 - <<'PY'
import datetime, json, urllib.parse, xml.etree.ElementTree as ET
root = ET.Element('map')
ET.SubElement(root, 'boolean', {'name':'flutter.onboarding_v1_done','value':'true'})
ET.SubElement(root, 'long', {'name':'flutter.focus_minutes','value':'25'})
records = ET.SubElement(root, 'string', {'name':'flutter.records'})
payload = []
for i,(hour, minutes, title, tags) in enumerate([
    (9, 45, '英語のリスニング', ['勉強','英語']),
    (10, 60, '数学の復習', ['勉強','数学']),
    (13, 30, '読書', ['読書']),
    (15, 25, '数学の復習', ['勉強','数学']),
]):
    start = datetime.datetime.now().replace(hour=hour, minute=0, second=0, microsecond=0).isoformat()
    details = urllib.parse.quote(json.dumps({'title':title,'tags':tags},ensure_ascii=False),safe='')
    payload.append(f'{start}|{minutes*60}|{i}|{details}')
records.text = 'This is the prefix for a list.6e8n3x8H0Q5vJ7U1fC5zY6g8+JYBpQd5AkU1F6l8X9k!' + json.dumps(payload, ensure_ascii=False)
ET.ElementTree(root).write('/tmp/natsumori-preview-prefs.xml', encoding='unicode')
PY
# Use the Android plugin's actual list prefix from its installed sources.
python3 - <<'PY'
from pathlib import Path
import re, os
cache = Path(os.environ.get('PUB_CACHE', str(Path.home() / '.pub-cache')))
source = []
for file in cache.glob('hosted/pub.dev/shared_preferences_android-*/android/src/main/**/*. *'.replace(' ','')):
    if file.suffix in ('.java','.kt'):
        source.append(file.read_text())
pattern = re.compile(r'(?:JSON_LIST_PREFIX|LIST_IDENTIFIER_JSON)\s*(?::\s*String)?\s*=\s*"([^"]+)"')
for code in source:
    m = pattern.search(code)
    if m:
        path = Path('/tmp/natsumori-preview-prefs.xml')
        path.write_text(path.read_text().replace('This is the prefix for a list.6e8n3x8H0Q5vJ7U1fC5zY6g8+JYBpQd5AkU1F6l8X9k!',m.group(1)))
        break
else:
    # The first two preview screens do not depend on focus history fixtures.
    path = Path('/tmp/natsumori-preview-prefs.xml')
    text = re.sub(r'<string name="flutter.records">.*?</string>', '', path.read_text())
    path.write_text(text)
PY
adb shell run-as "$package" mkdir -p shared_prefs
adb shell -T "run-as $package sh -c 'cat > shared_prefs/FlutterSharedPreferences.xml'" </tmp/natsumori-preview-prefs.xml

capture() {
  local folder="$1" width="$2" height="$3" density="$4"
  mkdir -p "play-preview/$folder"
  adb shell am force-stop "$package"
  adb shell wm density "$density"
  adb shell wm size "${width}x${height}"
  adb shell input keyevent KEYCODE_WAKEUP
  adb shell wm dismiss-keyguard
  adb shell monkey -p "$package" -c android.intent.category.LAUNCHER 1 >/dev/null
  sleep 8
  adb exec-out screencap -p >"play-preview/$folder/01_focus_timer.png"
  adb shell input tap "$((width*3/8))" "$((height-height/20))"
  sleep 2
  adb exec-out screencap -p >"play-preview/$folder/02_summer_map.png"
  adb shell input tap "$((width*5/8))" "$((height-height/20))"
  sleep 2
  adb exec-out screencap -p >"play-preview/$folder/03_focus_analysis.png"
}

capture tablet-7-inch 900 1600 240
capture tablet-10-inch 1440 2560 240
