#!/usr/bin/env python3
"""Configure generated Flutter platforms for background media playback."""
import argparse
import pathlib
import plistlib
import xml.etree.ElementTree as ET

ANDROID = 'http://schemas.android.com/apk/res/android'
TOOLS = 'http://schemas.android.com/tools'
ET.register_namespace('android', ANDROID)
ET.register_namespace('tools', TOOLS)

def attr(name):
    return '{' + ANDROID + '}' + name

def configure_android():
    # Generated Android projects also need this resource before packaging.
    icon = pathlib.Path('android/app/src/main/res/drawable/ic_natumori_media.xml')
    icon.parent.mkdir(parents=True, exist_ok=True)
    icon.write_text('''<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#FFFFFFFF"
        android:pathData="M8,5v14l11,-7z" />
</vector>
''', encoding='utf-8')
    path = pathlib.Path('android/app/src/main/AndroidManifest.xml')
    tree = ET.parse(path)
    root = tree.getroot()
    for permission in ('WAKE_LOCK', 'FOREGROUND_SERVICE', 'FOREGROUND_SERVICE_MEDIA_PLAYBACK'):
        name = 'android.permission.' + permission
        if not any(e.get(attr('name')) == name for e in root.findall('uses-permission')):
            root.insert(0, ET.Element('uses-permission', {attr('name'): name}))
    app = root.find('application')
    assert app is not None
    app.set(attr('label'), 'natumori')
    activity = next((a for a in app.findall('activity') if any(x.get(attr('name')) == 'android.intent.action.MAIN' for x in a.findall('intent-filter/action'))), None)
    assert activity is not None, 'Launcher activity not found'
    activity.set(attr('name'), 'com.ryanheise.audioservice.AudioServiceActivity')
    for kind, cls, action in (
        ('service', 'AudioService', 'android.media.browse.MediaBrowserService'),
        ('receiver', 'MediaButtonReceiver', 'android.intent.action.MEDIA_BUTTON'),
    ):
        name = 'com.ryanheise.audioservice.' + cls
        node = next((n for n in app.findall(kind) if n.get(attr('name')) == name), None)
        if node is None:
            node = ET.SubElement(app, kind, {attr('name'): name})
        node.set(attr('exported'), 'true')
        node.set('{' + TOOLS + '}ignore', 'Instantiatable')
        if kind == 'service':
            node.set(attr('foregroundServiceType'), 'mediaPlayback')
        if not any(a.get(attr('name')) == action for a in node.findall('intent-filter/action')):
            ET.SubElement(ET.SubElement(node, 'intent-filter'), 'action', {attr('name'): action})
    ET.indent(tree, space='    ')
    tree.write(path, encoding='utf-8', xml_declaration=True)

def configure_ios():
    path = pathlib.Path('ios/Runner/Info.plist')
    with path.open('rb') as f:
        data = plistlib.load(f)
    data['CFBundleDisplayName'] = 'natumori'
    data['CFBundleName'] = 'natumori'
    modes = data.setdefault('UIBackgroundModes', [])
    if 'audio' not in modes:
        modes.append('audio')
    with path.open('wb') as f:
        plistlib.dump(data, f, sort_keys=False)

if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('platform', choices=['android', 'ios'])
    args = parser.parse_args()
    if args.platform == 'android':
        configure_android()
    else:
        configure_ios()
