"""Fetch approved BGM for authorized app builds."""

import hashlib
import io
import json
import os

from google.oauth2 import service_account
from googleapiclient.discovery import build
from googleapiclient.http import MediaIoBaseDownload

from sync_drive_assets import FOLDER, ROOT, SCOPE, children

TRACKS = {
    "veranda.mp3": ("veranda.mp3", 1_458_322, "8bbd91e181234695ed7c1207ace2380f0c9387bfb7aaea08e1af7938bc805bc1"),
    "secret_base.mp3": ("secret_base.mp3", 1_458_322, "4b48de109416b67059fd7915d8a49f161708f2587df5420a36becab04f7cf006"),
    "study_together.mp3": ("study_together_long.mp3", 2_178_322, "672a8c5ddcaa62c5aa610af5d15f87e80964b3a6f359e3cbcaa0ec6153d6d8b4"),
    "fireworks.mp3": ("fireworks_long.mp3", 2_898_322, "d728bb6d704d9c350a8ffe58c746f2240cc04736ab5703a7fa2a4e3f5695f4ec"),
    "rice_fields.mp3": ("rice_fields_long.mp3", 4_338_322, "7b74521c187bc65b85507e8b159d77182da28b63d84fbec0b16089482267a496"),
    "river.mp3": ("river_wafu.mp3", 1_458_322, "40ae235c3b3ead32be2316bc1b140a19e9af133ac6134a0054c54be5b6c9db14"),
    "summer_festival.mp3": ("summer_festival_long.mp3", 2_898_322, "c85e4b49622c000356b06740d532d55c9130f04cad1570d8fea3a9d8d84e629c"),
    "night_study.mp3": ("night_study_wafu.mp3", 1_458_322, "5dc237a9fd249bad6d63b7ec7708978d27135ef9fe5b441f54dcd05810ac82de"),
}


def fetch_tracks(drive, destination):
    folders = [
        item for item in children(drive, FOLDER)
        if item["name"] == "private_bgm"
        and item["mimeType"] == "application/vnd.google-apps.folder"
    ]
    if len(folders) != 1:
        raise ValueError("Expected one readable private_bgm folder")
    entries = list(children(drive, folders[0]["id"]))
    tracks = {}
    for bundle_name, (name, expected_size, expected_hash) in TRACKS.items():
        matches = [entry for entry in entries if entry["name"] == name]
        if len(matches) != 1 or int(matches[0].get("size", 0)) != expected_size:
            raise ValueError(f"Expected one approved copy of {name}")
        buffer = io.BytesIO()
        request = drive.files().get_media(fileId=matches[0]["id"])
        downloader = MediaIoBaseDownload(buffer, request, chunksize=expected_size)
        done = False
        while not done:
            _, done = downloader.next_chunk(num_retries=3)
        data = buffer.getvalue()
        if len(data) != expected_size or hashlib.sha256(data).hexdigest() != expected_hash:
            raise ValueError(f"Approved audio checksum mismatch for {name}")
        tracks[bundle_name] = data

    destination.mkdir(parents=True, exist_ok=True)
    for name, data in tracks.items():
        (destination / name).write_bytes(data)
    print(f"Verified {len(tracks)} private BGM tracks")


def main():
    try:
        credentials = service_account.Credentials.from_service_account_info(
            json.loads(os.environ["GOOGLE_DRIVE_SERVICE_ACCOUNT_JSON"]),
            scopes=[SCOPE],
        )
        drive = build("drive", "v3", credentials=credentials, cache_discovery=False)
        fetch_tracks(drive, ROOT / "assets/audio/bgm")
    except ValueError as error:
        # Keep credential parse errors and Drive request URLs out of public logs.
        if str(error).startswith(("Expected one ", "Approved audio checksum ")):
            raise SystemExit(str(error)) from None
        raise SystemExit("Unable to initialize or verify private Drive audio") from None
    except Exception:
        raise SystemExit("Unable to retrieve private Drive audio; check build credentials and access") from None


if __name__ == "__main__":
    main()
