#!/usr/bin/env bash
set -euo pipefail
umask 077
: "${IOS_BUNDLE_ID:?Missing bundle identifier}"
: "${P12:?Missing distribution certificate}"
: "${P12_PASSWORD:?Missing certificate password}"
: "${PROFILE:?Missing provisioning profile}"
tmp="$(mktemp -d "$RUNNER_TEMP/natumori-ios.XXXXXXXX")"
keychain="$tmp/signing.keychain-db"
profile_dir="$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles"
installed_profile=''
cleanup() {
  if [[ -n "$installed_profile" ]]; then rm -f "$installed_profile"; fi
  security delete-keychain "$keychain" >/dev/null 2>&1 || true
  rm -rf "$tmp"
}
trap cleanup EXIT
printf '%s' "$P12" | base64 -D > "$tmp/signing.p12"
printf '%s' "$PROFILE" | base64 -D > "$tmp/profile.mobileprovision"
unset P12 PROFILE
security cms -D -i "$tmp/profile.mobileprovision" > "$tmp/profile.plist"
keychain_password="$(openssl rand -hex 24)"
security create-keychain -p "$keychain_password" "$keychain"
security set-keychain-settings -lut 3600 "$keychain"
security unlock-keychain -p "$keychain_password" "$keychain"
security import "$tmp/signing.p12" -P "$P12_PASSWORD" -f pkcs12 -k "$keychain" -T /usr/bin/codesign -T /usr/bin/security >/dev/null
unset P12_PASSWORD
rm -f "$tmp/signing.p12"
security set-key-partition-list -S apple-tool:,apple: -s -k "$keychain_password" "$keychain" >/dev/null
unset keychain_password
security list-keychains -d user -s "$keychain"
security find-identity -v -p codesigning "$keychain" > "$tmp/identities"
python3 - "$tmp" <<'PY'
import datetime, hashlib, os, pathlib, plistlib, re, sys
d = pathlib.Path(sys.argv[1])
p = plistlib.loads((d / 'profile.plist').read_bytes())
e = p['Entitlements']
team = p['TeamIdentifier'][0]
bundle = os.environ['IOS_BUNDLE_ID']
uuid = p['UUID']
exp = p['ExpirationDate']
ids = dict(re.findall(r'([A-Fa-f0-9]{40}) "(Apple Distribution:[^"]+)"', (d / 'identities').read_text()))
matching = set(ids) & {hashlib.sha1(cert).hexdigest().upper() for cert in p['DeveloperCertificates']}
if (not re.fullmatch(r'[A-Z0-9]{10}', team) or not re.fullmatch(r'[A-Fa-f0-9-]{36}', uuid)
    or e.get('application-identifier') != f'{team}.{bundle}' or e.get('get-task-allow', True)
    or p.get('ProvisionedDevices') or p.get('ProvisionsAllDevices')
    or exp <= datetime.datetime.now(exp.tzinfo) or len(matching) != 1):
    raise SystemExit('Certificate, App Store provisioning profile or Bundle ID validation failed')
fingerprint = matching.pop()
(d / 'team').write_text(team)
(d / 'uuid').write_text(uuid)
with (d / 'export.plist').open('wb') as fh:
    plistlib.dump({'method': 'app-store-connect', 'destination': 'export', 'signingStyle': 'manual',
        'teamID': team, 'signingCertificate': fingerprint, 'provisioningProfiles': {bundle: uuid},
        'manageAppVersionAndBuildNumber': False}, fh)
print('App Store profile, expiry, app identifier and distribution certificate match')
PY
uuid="$(cat "$tmp/uuid")"
team="$(cat "$tmp/team")"
mkdir -p "$profile_dir"
test ! -e "$profile_dir/$uuid.mobileprovision"
installed_profile="$profile_dir/$uuid.mobileprovision"
cp "$tmp/profile.mobileprovision" "$installed_profile"
ruby -r xcodeproj - "$team" "$uuid" <<'RUBY'
team, uuid = ARGV
p = Xcodeproj::Project.open('ios/Runner.xcodeproj')
runner = p.targets.find { |t| t.name == 'Runner' } or abort 'Runner target missing'
cfg = runner.build_configurations.find { |c| c.name == 'Release' } or abort 'Release configuration missing'
cfg.build_settings.merge!('CODE_SIGN_STYLE' => 'Manual', 'DEVELOPMENT_TEAM' => team,
  'CODE_SIGN_IDENTITY[sdk=iphoneos*]' => 'Apple Distribution', 'PROVISIONING_PROFILE_SPECIFIER' => uuid)
p.save
RUBY
xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$tmp/Runner.xcarchive" archive -quiet
xcodebuild -exportArchive -archivePath "$tmp/Runner.xcarchive" \
  -exportPath "$tmp/export" -exportOptionsPlist "$tmp/export.plist" -quiet
ipa="$(find "$tmp/export" -maxdepth 1 -name '*.ipa' -print -quit)"
test -s "$ipa"
unzip -q "$ipa" -d "$tmp/verify"
app="$(find "$tmp/verify/Payload" -maxdepth 1 -type d -name '*.app' -print -quit)"
test -n "$app"
codesign --verify --deep --strict "$app"
python3 - "$app" <<'PY'
import ast, hashlib, os, pathlib, plistlib, sys
app = pathlib.Path(sys.argv[1])
with (app / 'Info.plist').open('rb') as fh:
    if plistlib.load(fh)['CFBundleIdentifier'] != os.environ['IOS_BUNDLE_ID']:
        raise SystemExit('Exported bundle ID mismatch')
source = ast.parse(pathlib.Path('scripts/fetch_private_bgm.py').read_text())
tracks = next(ast.literal_eval(node.value) for node in source.body
              if isinstance(node, ast.Assign)
              and any(isinstance(t, ast.Name) and t.id == 'TRACKS' for t in node.targets))
assert tracks, 'Approved BGM manifest is empty'
for name, (_, size, digest) in tracks.items():
    data = (app / 'Frameworks/App.framework/flutter_assets/assets/audio/bgm' / name).read_bytes()
    if len(data) != size or hashlib.sha256(data).hexdigest() != digest:
        raise SystemExit(f'Exported BGM mismatch: {name}')
print(f'Verified local signed IPA and {len(tracks)} approved BGM tracks before private delivery')
PY
install -m 600 "$ipa" "$RUNNER_TEMP/natumori-verified.ipa"
