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
    "veranda.mp3": "8bbd91e181234695ed7c1207ace2380f0c9387bfb7aaea08e1af7938bc805bc1",
    "secret_base.mp3": "4b48de109416b67059fd7915d8a49f161708f2587df5420a36becab04f7cf006",
    "study_together.mp3": "1e0dc7ca8e307bff7b225ef319a3545e07b2d67984c34b797db50f517e8a1e48",
    "fireworks.mp3": "73336430825ab6cb5460038d3f8a0c79f242ad36b69eca82ad1c08f3b6b97d37",
    "rice_fields.mp3": "67b3ab816a09474f0ce6cf20cd842a070db620341c902760791d13b924e1ea44",
    "river_wafu.mp3": "40ae235c3b3ead32be2316bc1b140a19e9af133ac6134a0054c54be5b6c9db14",
    "summer_festival_wafu.mp3": "302302926bb6fb2379803960885caef7ebde430d14565f0c2d7fcb1a89e95fe1",
    "night_study_wafu.mp3": "5dc237a9fd249bad6d63b7ec7708978d27135ef9fe5b441f54dcd05810ac82de",
}
TRACK_BYTES = 1_458_322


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
    for name, expected_hash in TRACKS.items():
        matches = [entry for entry in entries if entry["name"] == name]
        if len(matches) != 1 or int(matches[0].get("size", 0)) != TRACK_BYTES:
            raise ValueError(f"Expected one approved copy of {name}")
        buffer = io.BytesIO()
        request = drive.files().get_media(fileId=matches[0]["id"])
        downloader = MediaIoBaseDownload(buffer, request, chunksize=TRACK_BYTES)
        done = False
        while not done:
            _, done = downloader.next_chunk(num_retries=3)
        data = buffer.getvalue()
        if hashlib.sha256(data).hexdigest() != expected_hash:
            raise ValueError(f"Approved audio checksum mismatch for {name}")
        # Keep alternate Drive recordings under distinct names.
        bundle_name = name.replace("_wafu.mp3", ".mp3")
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
