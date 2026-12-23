#!/usr/bin/env bash
set -euo pipefail

# Capture an App Store screenshot set on a 6.9-inch iPhone simulator, a
# 6.3-inch Dynamic Island iPhone simulator, or a 13-inch iPad simulator.
#
# Usage:
#   bash scripts/capture-app-store-screenshots.sh iphone         # 6.9-inch large
#   bash scripts/capture-app-store-screenshots.sh iphone-medium # 6.3-inch medium (required)
#   bash scripts/capture-app-store-screenshots.sh ipad           # 13-inch
#
# Optional: FTCTEAMHUB_SIMULATOR_RUNTIME=iOS-26-2 to pin a runtime.

cd "$(dirname "$0")/.."
device="${1:-iphone}"
case "$device" in
  iphone|iphone-medium|ipad) ;;
  *) echo "Usage: $0 iphone|iphone-medium|ipad" >&2; exit 2 ;;
esac

runtime_filter="${FTCTEAMHUB_SIMULATOR_RUNTIME:-}"
udid="$(python3 - "$device" "$runtime_filter" <<'PY'
import json, subprocess, sys

kind, runtime_filter = sys.argv[1], sys.argv[2]
data = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "devices", "available", "-j"], text=True))["devices"]

def runtime_key(name):
    suffix = name.split(".")[-1]
    if not suffix.startswith("iOS-"):
        return (-1,)
    parts = []
    for part in suffix[4:].split("-"):
        try:
            parts.append(int(part))
        except ValueError:
            parts.append(0)
    return tuple(parts)

runtimes = [(name, devices) for name, devices in data.items() if name.split(".")[-1].startswith("iOS-")]
if runtime_filter:
    pinned = [item for item in runtimes if item[0].split(".")[-1] == runtime_filter]
    if pinned:
        runtimes = pinned
runtimes.sort(key=lambda item: runtime_key(item[0]), reverse=True)

candidates = []
for runtime_name, devices in runtimes:
    for item in devices:
        name = item.get("name", "")
        if not item.get("isAvailable", True):
            continue
        if kind.startswith("iphone") and not name.startswith("iPhone"):
            continue
        if kind == "ipad" and not name.startswith("iPad"):
            continue
        if kind == "iphone-medium" and any(token in name for token in ["Pro Max", "Plus", "Air", "e ("]):
            continue
        candidates.append((runtime_name.split(".")[-1], item))

if kind == "iphone":
    preferred = ["iPhone 17 Pro Max", "iPhone 16 Pro Max", "iPhone Air", "iPhone 16 Plus"]
    matcher = lambda name, wanted: name.startswith(wanted)
elif kind == "iphone-medium":
    preferred = ["iPhone 17 Pro", "iPhone 16 Pro", "iPhone 17", "iPhone 16", "iPhone 15 Pro"]
    matcher = lambda name, wanted: name == wanted or name.startswith(wanted + " (")
else:
    preferred = ["iPad Pro 13-inch", "iPad Air 13-inch", "iPad Pro 12.9-inch"]
    matcher = lambda name, wanted: name.startswith(wanted)

for wanted in preferred:
    for runtime_name, item in candidates:
        if matcher(item["name"], wanted):
            print(item["udid"])
            sys.exit(0)
for runtime_name, item in candidates:
    name = item["name"]
    if kind == "iphone" and ("Pro Max" in name or "Plus" in name):
        print(item["udid"])
        sys.exit(0)
    if kind == "iphone-medium" and ("Pro" in name or name in ["iPhone 17", "iPhone 16", "iPhone 15"]):
        print(item["udid"])
        sys.exit(0)
    if kind == "ipad" and "13-inch" in name:
        print(item["udid"])
        sys.exit(0)
sys.exit(f"No {kind} simulator with an accepted App Store screenshot size is installed.")

PY
)"

out="build/appstore-screens/$device"
rm -rf "$out"
mkdir -p "$out/raw" "$out/exported"
result="$out/FTCTeamHub.xcresult"

cleanup() {
  xcrun simctl status_bar "$udid" clear >/dev/null 2>&1 || true
  xcrun simctl shutdown "$udid" >/dev/null 2>&1 || true
}
trap cleanup EXIT

echo "Using $device simulator $udid"
xcrun simctl boot "$udid" >/dev/null 2>&1 || true
xcrun simctl bootstatus "$udid" -b
xcrun simctl status_bar "$udid" override --time "9:41" --batteryState charged --batteryLevel 100 \
  --wifiBars 3 --cellularBars 4 >/dev/null 2>&1 || true

xcodegen generate
status=0
xcodebuild -skipPackagePluginValidation -project FTCTeamHub.xcodeproj -scheme FTCTeamHub \
  -destination "platform=iOS Simulator,id=$udid" -resultBundlePath "$result" \
  -parallel-testing-enabled NO -test-timeouts-enabled YES \
  -default-test-execution-time-allowance 180 \
  -only-testing:FTCTeamHubUITests/AppStoreScreenshotTests \
  CODE_SIGNING_ALLOWED=YES CODE_SIGN_IDENTITY=- \
  test 2>&1 | tee "$out/xcodebuild-test.log" || status=$?

if [[ -d "$result" ]]; then
  xcrun xcresulttool export attachments --path "$result" --output-path "$out/raw" || true
fi
if [[ "$status" -ne 0 ]]; then
  echo "App Store screenshot test failed; exported attachments (if any) are in $out/raw." >&2
  exit "$status"
fi

python3 scripts/export-xcresult-screenshots.py --input "$out/raw" --output "$out/exported" --device "$device"
