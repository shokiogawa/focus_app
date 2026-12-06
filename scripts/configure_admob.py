#!/usr/bin/env python3
"""Configure AdMob on generated Flutter platform files."""
import argparse
import json
from pathlib import Path
import plistlib
import re
import xml.etree.ElementTree as ET

ANDROID = "{http://schemas.android.com/apk/res/android}"
ET.register_namespace("android", ANDROID[1:-1])
ET.register_namespace("tools", "http://schemas.android.com/tools")
ROOT = Path(__file__).resolve().parents[1]
TEST_APP_IDS = {
    "android": "ca-app-pub-3940256099942544~3347511713",
    "ios": "ca-app-pub-3940256099942544~1458002511",
}


def production_defines(config):
    app_id = config["app_id"]
    banner = config["units"]["banner"]
    interstitial = config["units"]["interstitial"]
    if not re.fullmatch(r"ca-app-pub-[0-9]+~[0-9]+", app_id):
        raise ValueError("Invalid AdMob app ID")
    publisher = app_id.split("~")[0]
    if (publisher == "ca-app-pub-3940256099942544" or banner == interstitial
            or not all(re.fullmatch(publisher + r"/[0-9]+", unit)
                       for unit in (banner, interstitial))):
        raise ValueError("Invalid AdMob production ad units")
    return {
        "ADMOB_PRODUCTION": "true",
        "ADMOB_BANNER_ID": banner,
        "ADMOB_INTERSTITIAL_ID": interstitial,
    }


def configure(platform, production_defines_path=None, *, root=Path(".")):
    app_id = TEST_APP_IDS[platform]
    if production_defines_path is not None:
        config = json.loads((ROOT / "config/admob.json").read_text())[platform]
        defines = production_defines(config)
        app_id = config["app_id"]

    if platform == "android":
        path = root / "android/app/src/main/AndroidManifest.xml"
        tree = ET.parse(path)
        app = tree.getroot().find("application")
        if app is None:
            raise ValueError("AndroidManifest.xml is missing application")
        name = "com.google.android.gms.ads.APPLICATION_ID"
        for item in app.findall("meta-data"):
            if item.get(ANDROID + "name") == name:
                app.remove(item)
        ET.SubElement(app, "meta-data", {
            ANDROID + "name": name,
            ANDROID + "value": app_id,
        })
        ET.indent(tree, space="    ")
        tree.write(path, encoding="utf-8", xml_declaration=True)
    else:
        path = root / "ios/Runner/Info.plist"
        data = plistlib.loads(path.read_bytes())
        data["GADApplicationIdentifier"] = app_id
        path.write_bytes(plistlib.dumps(data, sort_keys=False))

    if production_defines_path is not None:
        production_defines_path.write_text(json.dumps(defines) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("platform", choices=TEST_APP_IDS)
    parser.add_argument("--production-defines", type=Path)
    args = parser.parse_args()
    configure(args.platform, args.production_defines)
