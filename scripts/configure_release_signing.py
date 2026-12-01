"""Configure generated Flutter Android Gradle files for upload-key signing."""
import os
import pathlib
import re

files = [p for p in pathlib.Path("android/app").glob("build.gradle*") if p.is_file()]
assert len(files) == 1, "Expected one app Gradle file"
path = files[0]
text = path.read_text()
package = os.environ["PACKAGE_ID"]
assert re.fullmatch(r"[a-zA-Z][\w]*(\.[a-zA-Z][\w]*)+", package)
text, count = re.subn(r'(applicationId\s*(?:=\s*)?["\'])[^"\']+(["\'])', lambda m: m[1] + package + m[2], text)
assert count == 1, "Expected one applicationId"
if path.suffix == ".kts":
    config = '''
    signingConfigs {
        create("upload") {
            storeFile = file(System.getenv("RUNNER_TEMP") + "/upload.jks")
            storePassword = System.getenv("STORE_PASSWORD")
            keyAlias = System.getenv("KEY_ALIAS")
            keyPassword = System.getenv("KEY_PASSWORD")
        }
    }
'''
    pattern = r'signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)'
    replacement = 'signingConfig = signingConfigs.getByName("upload")'
else:
    config = '''
    signingConfigs {
        upload {
            storeFile file(System.getenv("RUNNER_TEMP") + "/upload.jks")
            storePassword System.getenv("STORE_PASSWORD")
            keyAlias System.getenv("KEY_ALIAS")
            keyPassword System.getenv("KEY_PASSWORD")
        }
    }
'''
    pattern = r'signingConfig\s+signingConfigs\.debug'
    replacement = 'signingConfig signingConfigs.upload'
text, count = re.subn(r'android\s*\{', lambda m: m[0] + config, text, count=1)
assert count == 1, "Missing android block"
text, count = re.subn(pattern, replacement, text)
assert count == 1, "Expected generated debug signing configuration"
path.write_text(text)
