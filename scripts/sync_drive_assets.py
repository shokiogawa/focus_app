"""Import approved scene assets from the private Google Drive folder."""
import json
import os
import re
import subprocess
import tempfile
from pathlib import Path

from google.oauth2 import service_account
from googleapiclient.discovery import build
from googleapiclient.http import MediaIoBaseDownload
from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parents[1]
FOLDER = "1bYk0i5BaaN8zS9nqOyf3P0K6Os2wTFCT"
SCENES = set(re.findall(r"assets/images/([a-z_]+)\.webp", (ROOT / "lib/features/summer_map/domain/scene.dart").read_text()))
RULES = {
    "images": ("assets/images", ".webp", {".png", ".jpg", ".jpeg", ".webp"}),
    "bgm": ("assets/audio/bgm", ".mp3", {".wav", ".mp3", ".ogg", ".m4a", ".flac"}),
    "ambient": ("assets/audio/ambient", ".ogg", {".wav", ".mp3", ".ogg", ".m4a", ".flac"}),
    "videos": ("assets/videos", ".mp4", {".mp4", ".mov", ".webm"}),
}
SCOPE = "https://www.googleapis.com/auth/drive.readonly"
MAX_BYTES = 200 * 1024 * 1024

def children(drive, folder):
    token = None
    while True:
        result = drive.files().list(q=f"'{folder}' in parents and trashed = false",
            fields="nextPageToken,files(id,name,mimeType,size)", pageToken=token,
            pageSize=100).execute()
        yield from result.get("files", [])
        token = result.get("nextPageToken")
        if not token:
            break

def convert(source, target, kind):
    if kind == "images":
        with Image.open(source) as image:
            image = ImageOps.exif_transpose(image).convert("RGB")
            image.thumbnail((1920, 1920))
            image.save(target, "WEBP", quality=85, method=6)
    else:
        options = {
            "bgm": ["-vn", "-c:a", "libmp3lame", "-b:a", "128k", "-ar", "44100"],
            "ambient": ["-vn", "-c:a", "libvorbis", "-q:a", "4", "-ar", "44100"],
            "videos": ["-an", "-vf", "scale=trunc(iw*min(1\\,1920/iw)/2)*2:trunc(ih*min(1\\,1920/iw)/2)*2", "-c:v", "libx264", "-crf", "24", "-pix_fmt", "yuv420p", "-movflags", "+faststart"],
        }[kind]
        subprocess.run(["ffmpeg", "-nostdin", "-v", "error", "-y", "-i", str(source), *options, str(target)], check=True)

def main():
    creds = service_account.Credentials.from_service_account_info(
        json.loads(os.environ["GOOGLE_DRIVE_SERVICE_ACCOUNT_JSON"]), scopes=[SCOPE])
    drive = build("drive", "v3", credentials=creds, cache_discovery=False)
    folders = {}
    for item in children(drive, FOLDER):
        if item["mimeType"] == "application/vnd.google-apps.folder" and item["name"] in RULES:
            if item["name"] in folders:
                raise ValueError("Duplicate asset folder: " + item["name"])
            folders[item["name"]] = item["id"]
    if "images" not in folders:
        raise ValueError("images folder not found; verify Drive sharing")
    with tempfile.TemporaryDirectory() as tmp:
        pending = []
        seen = set()
        for kind, folder in sorted(folders.items()):
            dest, suffix, allowed = RULES[kind]
            for item in children(drive, folder):
                name = Path(item["name"])
                if name.suffix.lower() not in allowed or not re.fullmatch(r"[a-z][a-z0-9_]{0,63}", name.stem):
                    print("Skipping unsupported filename")
                    continue
                if kind != "ambient" and name.stem not in SCENES:
                    print("Skipping unknown scene:", name.stem)
                    continue
                if not item.get("size") or int(item["size"]) > MAX_BYTES:
                    raise ValueError("Missing size or oversized asset: " + name.name)
                target = ROOT / dest / (name.stem + suffix)
                if target in seen:
                    raise ValueError("Duplicate destination: " + str(target))
                seen.add(target)
                source = Path(tmp) / (str(len(seen)) + name.suffix.lower())
                with source.open("wb") as out:
                    downloader = MediaIoBaseDownload(out, drive.files().get_media(fileId=item["id"]))
                    done = False
                    while not done:
                        _, done = downloader.next_chunk(num_retries=3)
                converted = Path(tmp) / (str(len(seen)) + "_converted" + suffix)
                convert(source, converted, kind)
                if converted.stat().st_size > 90 * 1024 * 1024:
                    raise ValueError("Converted asset exceeds repository limit: " + name.name)
                pending.append((converted, target))
        if not pending:
            raise ValueError("No supported assets found")
        for converted, target in pending:
            target.parent.mkdir(parents=True, exist_ok=True)
            data = converted.read_bytes()
            if not target.exists() or target.read_bytes() != data:
                target.write_bytes(data)
                print("Updated", target.relative_to(ROOT))
            else:
                print("Unchanged", target.relative_to(ROOT))

if __name__ == "__main__":
    main()
