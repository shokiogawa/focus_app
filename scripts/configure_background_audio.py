#!/usr/bin/env python3
"""Configure generated Flutter platforms for background audio and timer alerts."""
import argparse
import pathlib
import plistlib
import re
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
    icon.with_name('ic_natumori_timer.xml').write_text('''<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#FFFFFFFF"
        android:pathData="M9,1h6v2h-6zM12,5a8,8 0,1 0,0 16a8,8 0,1 0,0 -16zM11,8h2v6h-2z"
        android:fillType="evenOdd" />
</vector>
''', encoding='utf-8')
    # These icons are referenced by name only, so protect them from shrinking.
    keep = pathlib.Path('android/app/src/main/res/raw/keep.xml')
    keep.parent.mkdir(parents=True, exist_ok=True)
    keep.write_text('''<?xml version="1.0" encoding="utf-8"?>
<resources xmlns:tools="http://schemas.android.com/tools"
    tools:keep="@drawable/ic_natumori_media,@drawable/ic_natumori_timer" />
''', encoding='utf-8')
    configure_android_gradle()
    path = pathlib.Path('android/app/src/main/AndroidManifest.xml')
    tree = ET.parse(path)
    root = tree.getroot()
    for permission in ('WAKE_LOCK', 'FOREGROUND_SERVICE', 'FOREGROUND_SERVICE_MEDIA_PLAYBACK',
                       'POST_NOTIFICATIONS', 'RECEIVE_BOOT_COMPLETED', 'USE_EXACT_ALARM', 'SCHEDULE_EXACT_ALARM'):
        name = 'android.permission.' + permission
        if not any(e.get(attr('name')) == name for e in root.findall('uses-permission')):
            element = ET.Element('uses-permission', {attr('name'): name})
            if permission == 'SCHEDULE_EXACT_ALARM':
                # Android 13 and later use USE_EXACT_ALARM instead.
                element.set(attr('maxSdkVersion'), '32')
            root.insert(0, element)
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
    prefix = 'com.dexterous.flutterlocalnotifications.'
    for cls, actions in (
        ('ScheduledNotificationReceiver', ()),
        ('ScheduledNotificationBootReceiver', (
            'android.intent.action.BOOT_COMPLETED',
            'android.intent.action.MY_PACKAGE_REPLACED',
            'android.intent.action.QUICKBOOT_POWERON',
            'com.htc.intent.action.QUICKBOOT_POWERON',
        )),
    ):
        if any(n.get(attr('name')) == prefix + cls for n in app.findall('receiver')):
            continue
        node = ET.SubElement(app, 'receiver', {attr('name'): prefix + cls, attr('exported'): 'false'})
        if actions:
            intent = ET.SubElement(node, 'intent-filter')
            for action in actions:
                ET.SubElement(intent, 'action', {attr('name'): action})
    ET.indent(tree, space='    ')
    tree.write(path, encoding='utf-8', xml_declaration=True)

def configure_android_gradle():
    # Scheduled notifications need java.time support on older Android versions.
    files = [p for p in pathlib.Path('android/app').glob('build.gradle*') if p.is_file()]
    assert len(files) == 1, 'Expected one app Gradle file'
    path = files[0]
    text = path.read_text(encoding='utf-8')
    if 'desugar_jdk_libs' in text:
        return
    kts = path.suffix == '.kts'
    flag = 'isCoreLibraryDesugaringEnabled = true' if kts else 'coreLibraryDesugaringEnabled true'
    library = 'com.android.tools:desugar_jdk_libs:2.1.4'
    dependency = f'coreLibraryDesugaring("{library}")' if kts else f"coreLibraryDesugaring '{library}'"
    text, count = re.subn(r'compileOptions\s*\{', lambda m: m[0] + '\n        ' + flag, text, count=1)
    assert count == 1, 'Missing compileOptions block'
    path.write_text(text.rstrip() + '\n\ndependencies {\n    ' + dependency + '\n}\n', encoding='utf-8')

def configure_ios_notifications():
    # Show timer alerts while the app is open as well.
    path = pathlib.Path('ios/Runner/AppDelegate.swift')
    text = path.read_text(encoding='utf-8')
    if 'UNUserNotificationCenter.current().delegate' in text:
        return
    text, count = re.subn(r'( *)return super\.application\(', lambda m: m[1] +
        'UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate\n' + m[0], text, count=1)
    assert count == 1, 'Unexpected AppDelegate.swift'
    path.write_text('import UserNotifications\n' + text, encoding='utf-8')

def configure_ios():
    configure_ios_notifications()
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
