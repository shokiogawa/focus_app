"""Generate only the launcher icons for the platform prepared by CI."""
import pathlib
import subprocess
import sys
import tempfile

def main():
    if len(sys.argv) != 2 or sys.argv[1] not in ("android", "ios"):
        raise SystemExit("Usage: generate_launcher_icons.py android|ios")
    platform = sys.argv[1]
    config = (
        "flutter_launcher_icons:\n"
        f"  android: {str(platform == 'android').lower()}\n"
        f"  ios: {str(platform == 'ios').lower()}\n"
        "  image_path: assets/branding/natumori_icon.png\n"
        "  remove_alpha_ios: true\n"
    )
    with tempfile.TemporaryDirectory() as temp:
        path = pathlib.Path(temp) / "flutter_launcher_icons.yaml"
        path.write_text(config, encoding="utf-8")
        subprocess.run(["dart", "run", "flutter_launcher_icons", "-f", str(path)], check=True)

if __name__ == "__main__":
    main()
