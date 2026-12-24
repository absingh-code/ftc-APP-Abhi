#!/usr/bin/env bash
set -euo pipefail

# Build a signed App Store Connect IPA with Xcode cloud signing.
#
# The archive is unsigned. Xcode cloud signing creates the App Store
# distribution signature and profile during export. This needs no registered
# device and no local distribution certificate.
#
# Required environment:
#   FTCTEAMHUB_APPLE_TEAM_ID    10-character Apple Developer team ID
#   FTCTEAMHUB_ASC_KEY_ID       App Store Connect API key ID (Team Key, Admin role)
#   FTCTEAMHUB_ASC_ISSUER_ID    App Store Connect API issuer ID (UUID)
#   FTCTEAMHUB_ASC_KEY_PATH     absolute path to the AuthKey_<KEY_ID>.p8 file
#
# Optional environment:
#   FTCTEAMHUB_BUILD_NUMBER     build number override (default: project.yml)
#   FTCTEAMHUB_UPLOAD           1 to upload the archive to App Store Connect / TestFlight
#
# The key file is read only from a path outside the repository. Never commit it.

team="${FTCTEAMHUB_APPLE_TEAM_ID:?Set FTCTEAMHUB_APPLE_TEAM_ID to the 10-character Apple Developer team ID}"
key_id="${FTCTEAMHUB_ASC_KEY_ID:?Set FTCTEAMHUB_ASC_KEY_ID to the App Store Connect API key ID}"
issuer="${FTCTEAMHUB_ASC_ISSUER_ID:?Set FTCTEAMHUB_ASC_ISSUER_ID to the App Store Connect API issuer ID}"
key_path="${FTCTEAMHUB_ASC_KEY_PATH:?Set FTCTEAMHUB_ASC_KEY_PATH to the .p8 key file path}"
upload="${FTCTEAMHUB_UPLOAD:-0}"
build_override="${FTCTEAMHUB_BUILD_NUMBER:-}"
version="${FTCTEAMHUB_MARKETING_VERSION:-2.0}"
expected_bundle='com.wildcircuits36611.teamhub'

if [[ ! "$team" =~ ^[A-Z0-9]{10}$ ]]; then
  echo "FTCTEAMHUB_APPLE_TEAM_ID must be 10 uppercase letters or digits." >&2
  exit 1
fi
if [[ ! "$key_id" =~ ^[A-Z0-9]{10}$ ]]; then
  echo "FTCTEAMHUB_ASC_KEY_ID must be 10 uppercase letters or digits." >&2
  exit 1
fi
if [[ ! "$issuer" =~ ^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}$ ]]; then
  echo "FTCTEAMHUB_ASC_ISSUER_ID must be the issuer UUID from App Store Connect." >&2
  exit 1
fi
if [[ "$key_path" != /* || ! -f "$key_path" || ! -r "$key_path" ]]; then
  echo "FTCTEAMHUB_ASC_KEY_PATH must point to a readable .p8 file outside the repository." >&2
  exit 1
fi
if ! grep -q 'PRIVATE KEY' "$key_path"; then
  echo "The App Store Connect key file does not look like a .p8 private key." >&2
  exit 1
fi
if [[ "$upload" != 0 && "$upload" != 1 ]]; then
  echo "FTCTEAMHUB_UPLOAD must be 0 or 1." >&2
  exit 1
fi
if [[ -n "$build_override" && ! "$build_override" =~ ^[1-9][0-9]*$ ]]; then
  echo "FTCTEAMHUB_BUILD_NUMBER must be a positive whole number." >&2
  exit 1
fi

cd "$(dirname "$0")/.."
info_backup="$(mktemp)"
firebase_backup="$(mktemp)"
verification=""
cleanup() {
  cp "$info_backup" Resources/Info.plist
  cp "$firebase_backup" Resources/GoogleService-Info.plist
  rm -f "$info_backup" "$firebase_backup"
  [[ -z "$verification" ]] || rm -rf "$verification"
}
trap cleanup EXIT

if [[ -n "$(git status --porcelain)" ]]; then
  echo "Commit or stash every source change before a signed build; the archive must identify one commit." >&2
  exit 1
fi
if ! git diff --quiet HEAD -- Resources/Info.plist; then
  echo "Start from a clean Resources/Info.plist to record the signed source commit." >&2
  exit 1
fi

release="$PWD/build/app-store/$(date -u +%Y%m%dT%H%M%SZ)-$$"
archive="$release/FTCTeamHub.xcarchive"
export_dir="$release/export"
mkdir -p "$release" "$export_dir"

python3 scripts/configure-firebase.py
test -f Resources/GoogleService-Info.plist || {
  echo "Provide the authorized Firebase configuration for the App Store build." >&2
  exit 1
}
export_options="$release/ExportOptions.export.plist"
cp scripts/ExportOptions.app-store.plist.example "$export_options"
/usr/libexec/PlistBuddy -c "Set :teamID $team" "$export_options"
xcodegen generate
xcodebuild -version | tee "$release/xcodebuild-version.txt"

build_settings=("DEVELOPMENT_TEAM=$team" "MARKETING_VERSION=$version")
if [[ -n "$build_override" ]]; then
  build_settings+=("CURRENT_PROJECT_VERSION=$build_override")
fi
auth_flags=(
  -allowProvisioningUpdates
  -authenticationKeyPath "$key_path"
  -authenticationKeyID "$key_id"
  -authenticationKeyIssuerID "$issuer"
)

## Archive unsigned. XcodeGen writes CODE_SIGN_IDENTITY=iPhone Developer for iOS app
## targets, so a signed archive on a fresh runner asks Apple for a development
## profile and a registered device. Cloud signing happens at export below.
## MLX upstream uses a build-tool plugin; CI has no interactive approval prompt.
# Limit this invocation to the pinned, reviewed project dependencies.
xcodebuild -skipPackagePluginValidation -project FTCTeamHub.xcodeproj -scheme FTCTeamHub -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$archive" "${build_settings[@]}" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
  archive 2>&1 | tee "$release/archive.log"

app="$archive/Products/Applications/FTCTeamHub.app"
test -d "$app" || {
  echo "The archive did not contain FTCTeamHub.app." >&2
  exit 1
}
version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Info.plist")"
build="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$app/Info.plist")"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Info.plist")" = "$expected_bundle"
test -f "$app/PrivacyInfo.xcprivacy"
test -f "$app/GoogleService-Info.plist"

## Export keeps only entitlements that already exist in a signature. Ad-hoc sign
## embedded code and then the app with the device entitlements so Sign in with
## Apple survives the distribution re-sign at export.
if [[ -d "$app/Frameworks" ]]; then
  while IFS= read -r -d '' nested; do
    codesign --force --sign - "$nested"
  done < <(find "$app/Frameworks" -depth \( -name '*.framework' -o -name '*.dylib' -o -name '*.appex' -o -name '*.xpc' \) -print0)
fi
codesign --force --sign - --entitlements scripts/Device.entitlements "$app"
codesign --verify --strict "$app"
codesign -d --entitlements :- "$app" > "$release/archive-entitlements.plist" 2>/dev/null
grep -q 'com.apple.developer.applesignin' "$release/archive-entitlements.plist"

## Export cloud-signs with the App Store distribution certificate and profile
## through the App Store Connect API key. No registered device is needed.
xcodebuild -exportArchive -archivePath "$archive" -exportPath "$export_dir" \
  -exportOptionsPlist "$export_options" "${auth_flags[@]}" 2>&1 | tee "$release/export.log"

shopt -s nullglob
ipas=("$export_dir/"*.ipa)
if [[ "${#ipas[@]}" -ne 1 ]]; then
  echo "Expected one exported App Store IPA, found ${#ipas[@]}." >&2
  exit 1
fi
ipa="$release/FTCTeamHub-$version-$build-app-store.ipa"
cp "${ipas[0]}" "$ipa"
unzip -tq "$ipa" | tee "$release/unzip.txt"

verification="$(mktemp -d)"
unzip -q "$ipa" -d "$verification"
exported_app="$verification/Payload/FTCTeamHub.app"
## -dvv prints the certificate chain (Authority lines); -dv prints only a short summary.
codesign --verify --deep --strict "$exported_app"
codesign -dvv "$exported_app" > "$release/ipa-codesign.txt" 2>&1
grep -Fx "TeamIdentifier=$team" "$release/ipa-codesign.txt"
grep -Eq '^Authority=(Apple Distribution|iPhone Distribution)' "$release/ipa-codesign.txt"
codesign -d --entitlements :- "$exported_app" > "$release/ipa-entitlements.plist" 2>/dev/null
grep -q 'com.apple.developer.applesignin' "$release/ipa-entitlements.plist"
if [[ -d "$exported_app/Frameworks" ]]; then
  while IFS= read -r -d '' nested; do
    codesign --verify --strict "$nested"
    codesign -dvv "$nested" > "$release/ipa-nested-codesign.txt" 2>&1
    grep -Fx "TeamIdentifier=$team" "$release/ipa-nested-codesign.txt"
    grep -Eq '^Authority=(Apple Distribution|iPhone Distribution)' "$release/ipa-nested-codesign.txt"
  done < <(find "$exported_app/Frameworks" -depth \( -name '*.framework' -o -name '*.dylib' -o -name '*.appex' -o -name '*.xpc' \) -print0)
fi
test -f "$exported_app/embedded.mobileprovision"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$exported_app/Info.plist")" = "$expected_bundle"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$exported_app/Info.plist")" = "$version"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$exported_app/Info.plist")" = "$build"

python3 scripts/verify-ipa.py --version "$version" --build "$build" --no-checksum --signed "$ipa" \
  | tee "$release/ipa-verification.txt"

ipa_name="$(basename "$ipa")"
digest="$(cd "$release" && shasum -a 256 "$ipa_name" | tee sha256.txt | awk '{print $1}')"
commit="$(git rev-parse HEAD)"
printf '%s\n' "$commit" > "$release/commit.txt"
upload_status="not uploaded (build only)"

if [[ "$upload" == 1 ]]; then
  upload_options="$release/ExportOptions.upload.plist"
  cp "$export_options" "$upload_options"
  /usr/libexec/PlistBuddy -c 'Set :destination upload' "$upload_options"
  upload_dir="$release/upload"
  mkdir -p "$upload_dir"
  xcodebuild -exportArchive -archivePath "$archive" -exportPath "$upload_dir" \
    -exportOptionsPlist "$upload_options" "${auth_flags[@]}" 2>&1 | tee "$release/upload.log"
  upload_status="uploaded to App Store Connect (TestFlight processing starts on Apple's side)"
fi

{
  echo "Bundle ID: $expected_bundle"
  echo "Version: $version ($build)"
  echo "Commit: $commit"
  echo "Team ID: $team"
  echo "IPA: $ipa_name"
  echo "SHA-256: $digest"
  echo "Upload: $upload_status"
  if [[ -n "${GITHUB_SERVER_URL:-}" && -n "${GITHUB_REPOSITORY:-}" && -n "${GITHUB_RUN_ID:-}" ]]; then
    echo "Workflow run: $GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID"
  fi
} | tee "$release/release.txt"

if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
  {
    echo "## Team Hub App Store build"
    echo ""
    echo "- Version: \`$version ($build)\`"
    echo "- Commit: \`$commit\`"
    echo "- IPA: \`$ipa_name\`"
    echo "- SHA-256: \`$digest\`"
    echo "- Upload: $upload_status"
    echo "- Output: \`$release\`"
  } >> "$GITHUB_STEP_SUMMARY"
fi
