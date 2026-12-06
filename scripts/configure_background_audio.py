#!/usr/bin/env python3
"""Configure generated Flutter platforms for background media playback."""
import argparse
import pathlib
import plistlib
import xml.etree.ElementTree as ET

from configure_admob import configure as configure_admob

ANDROID = 'http://schemas.android.com/apk/res/android'
TOOLS = 'http://schemas.android.com/tools'
ET.register_namespace('android', ANDROID)
ET.register_namespace('tools', TOOLS)

def attr(name):
    return '{' + ANDROID + '}' + name

def configure_android():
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
    parser.add_argument("--production-ad-defines", type=pathlib.Path)
    args = parser.parse_args()
    if args.platform == 'android':
        configure_android()
    else:
        configure_ios()

    configure_admob(args.platform, args.production_ad_defines)
