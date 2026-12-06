import os
from pathlib import Path

assert os.environ["GOOGLE_DRIVE_SERVICE_ACCOUNT_JSON"] == "fixture-only"
Path("assets/shared-drive-sync-verification.txt").write_text("fixture\n")
