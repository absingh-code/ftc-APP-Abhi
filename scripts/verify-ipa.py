#!/usr/bin/env python3
"""Verify a Wild Circuits Team Hub IPA without macOS tooling.

Checks the archive, app bundle, Info.plist, device executable, Mach-O platform,
signed or unsigned state, embedded Firebase configuration, and the published
checksum. `--signed` expects an App Store signed IPA and also requires the
embedded privacy manifest and export-compliance key.

Usage:
    python3 scripts/verify-ipa.py release/FTCTeamHub-1.5-10-xcode27-unsigned.ipa
    python3 scripts/verify-ipa.py release/*.ipa
    python3 scripts/verify-ipa.py --signed --version 2.0 --build 11 --no-checksum App.ipa

Exit codes: 0 all checks pass, 1 a check failed, 2 usage or unreadable input.
"""

from __future__ import annotations

import argparse
import hashlib
import plistlib
import struct
import sys
import zipfile
from pathlib import Path

EXPECTED_BUNDLE_ID = "com.wildcircuits36611.teamhub"
EXPECTED_VERSION = "1.5"
EXPECTED_BUILD = "10"
EXPECTED_MIN_OS = "17.0"
EXPECTED_SIGNED = False
REQUIRE_PRIVACY_MANIFEST = False

MH_MAGIC_64 = 0xFEEDFACF
MH_EXECUTE = 2
CPU_TYPE_ARM64 = 0x0100000C
LC_BUILD_VERSION = 0x32
LC_VERSION_MIN_IPHONEOS = 0x25
PLATFORM_IOS = 2

PLATFORMS = {
    1: "macOS",
    2: "iOS",
    3: "tvOS",
    4: "watchOS",
    5: "bridgeOS",
    6: "Mac Catalyst",
    7: "iOS Simulator",
    8: "tvOS Simulator",
    9: "watchOS Simulator",
    10: "DriverKit",
    11: "visionOS",
    12: "visionOS Simulator",
}


class CheckFailure(Exception):
    pass


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def decode_version(value: int) -> str:
    return f"{value >> 16}.{(value >> 8) & 0xFF}.{value & 0xFF}"


def short_version(value: str) -> str:
    """Normalize 17.0.0 and 17.0 to the same comparable form."""
    return ".".join(value.split(".")[:2])


def parse_macho(data: bytes) -> dict:
    if len(data) < 32:
        raise CheckFailure("executable is shorter than a 64-bit Mach-O header")
    magic = struct.unpack_from("<I", data, 0)[0]
    if magic != MH_MAGIC_64:
        raise CheckFailure(f"unexpected Mach-O magic 0x{magic:08x} (expected 64-bit little-endian)")
    cputype, _cpusubtype, filetype, ncmds, sizeofcmds, _flags, _reserved = struct.unpack_from(
        "<IiiIIII", data, 4
    )
    if cputype != CPU_TYPE_ARM64:
        raise CheckFailure(f"CPU type is 0x{cputype:08x}; expected arm64 (0x0100000c)")
    if filetype != MH_EXECUTE:
        raise CheckFailure(f"Mach-O file type is {filetype}; expected MH_EXECUTE (2)")
    offset = 32
    end = offset + sizeofcmds
    if end > len(data):
        raise CheckFailure("Mach-O load-command region extends past the executable")
    platform = None
    min_os = None
    sdk = None
    for _ in range(ncmds):
        if offset + 8 > end:
            raise CheckFailure("truncated Mach-O load command")
        command, size = struct.unpack_from("<II", data, offset)
        if size < 8 or offset + size > end:
            raise CheckFailure("invalid Mach-O load-command size")
        if command == LC_BUILD_VERSION:
            if size < 24:
                raise CheckFailure("truncated LC_BUILD_VERSION command")
            build_platform, build_minos, build_sdk, _tools = struct.unpack_from("<IIII", data, offset + 8)
            platform = build_platform
            min_os = decode_version(build_minos)
            sdk = decode_version(build_sdk)
        elif command == LC_VERSION_MIN_IPHONEOS and platform is None:
            version, build_sdk = struct.unpack_from("<II", data, offset + 8)
            platform = PLATFORM_IOS
            min_os = decode_version(version)
            sdk = decode_version(build_sdk)
        offset += size
    if platform is None:
        raise CheckFailure("executable has no iOS build-version load command")
    return {
        "platform": platform,
        "platform_name": PLATFORMS.get(platform, f"platform {platform}"),
        "min_os": min_os,
        "sdk": sdk,
        "filetype": filetype,
        "cputype": cputype,
    }


def discover_app(zf: zipfile.ZipFile) -> str:
    apps = {
        name.split("/")[1]
        for name in zf.namelist()
        if name.startswith("Payload/") and name.count("/") >= 2 and name.split("/")[1].endswith(".app")
    }
    if len(apps) != 1:
        raise CheckFailure(f"expected exactly one Payload/*.app bundle, found {sorted(apps)}")
    return f"Payload/{apps.pop()}"


def verify(path: Path, expected_sha: str | None) -> bool:
    failures: list[str] = []

    def check(label: str, condition: bool, detail: str = "") -> None:
        state = "PASS" if condition else "FAIL"
        print(f"[{state}] {label}" + (f": {detail}" if detail else ""))
        if not condition:
            failures.append(label)

    print(f"\nIPA: {path}")
    if not path.is_file():
        print("[FAIL] file exists")
        return False
    blob = path.read_bytes()
    digest = sha256_bytes(blob)
    print(f"Size: {len(blob):,} bytes")
    print(f"SHA-256: {digest}")
    if expected_sha:
        check("published SHA-256 matches", digest == expected_sha, expected_sha)

    try:
        zf = zipfile.ZipFile(path)
    except zipfile.BadZipFile as error:
        print(f"[FAIL] readable ZIP archive: {error}")
        return False

    with zf:
        check("ZIP integrity", zf.testzip() is None)
        try:
            app_prefix = discover_app(zf) + "/"
        except CheckFailure as error:
            print(f"[FAIL] app bundle: {error}")
            return False
        names = zf.namelist()
        check("Payload app bundle", True, app_prefix.rstrip("/"))

        try:
            info = plistlib.loads(zf.read(app_prefix + "Info.plist"))
        except Exception as error:  # noqa: BLE001 - report malformed plist as a failed check
            print(f"[FAIL] readable Info.plist: {error}")
            return False

        check("bundle identifier", info.get("CFBundleIdentifier") == EXPECTED_BUNDLE_ID,
              str(info.get("CFBundleIdentifier")))
        check("marketing version", info.get("CFBundleShortVersionString") == EXPECTED_VERSION,
              str(info.get("CFBundleShortVersionString")))
        check("build number", info.get("CFBundleVersion") == EXPECTED_BUILD,
              str(info.get("CFBundleVersion")))
        check("minimum iOS version", info.get("MinimumOSVersion") == EXPECTED_MIN_OS,
              str(info.get("MinimumOSVersion")))
        check("launch screen configured", bool(info.get("UILaunchScreen")))
        check("camera usage description", bool(info.get("NSCameraUsageDescription")))
        check("iPhone and iPad device family", info.get("UIDeviceFamily") == [1, 2],
              str(info.get("UIDeviceFamily")))
        check("arm64 device capability", "arm64" in (info.get("UIRequiredDeviceCapabilities") or []))

        executable_name = info.get("CFBundleExecutable") or ""
        executable_path = app_prefix + executable_name
        check("declared executable exists", executable_name != "" and executable_path in names,
              executable_name)
        if executable_path in names:
            binary = zf.read(executable_path)
            try:
                macho = parse_macho(binary)
                check("Mach-O is an iOS device executable", macho["platform"] == PLATFORM_IOS,
                      macho["platform_name"])
                check("Mach-O architecture", macho["cputype"] == CPU_TYPE_ARM64, "arm64")
                check("Mach-O minimum OS", short_version(macho["min_os"]) == short_version(EXPECTED_MIN_OS),
                      str(macho["min_os"]))
                check("Mach-O SDK", True, str(macho["sdk"]))
            except CheckFailure as error:
                check("Mach-O executable", False, str(error))

        signature_entries = [name for name in names if "_CodeSignature" in name or name.endswith("CodeResources")]
        profile_entries = [name for name in names if name.endswith("embedded.mobileprovision")]
        if EXPECTED_SIGNED:
            check("signed app bundle", bool(signature_entries), f"{len(signature_entries)} signature entries")
            check("embedded provisioning profile", bool(profile_entries), ", ".join(profile_entries[:2]))
        else:
            check("unsigned app bundle", not signature_entries, ", ".join(signature_entries[:3]))
            check("no embedded provisioning profile", not profile_entries, ", ".join(profile_entries[:2]))
        if EXPECTED_SIGNED or REQUIRE_PRIVACY_MANIFEST:
            check("privacy manifest embedded", app_prefix + "PrivacyInfo.xcprivacy" in names)
            check("export compliance key declares exempt encryption",
                  info.get("ITSAppUsesNonExemptEncryption") is False,
                  str(info.get("ITSAppUsesNonExemptEncryption")))

        google_name = app_prefix + "GoogleService-Info.plist"
        if google_name in names:
            try:
                google = plistlib.loads(zf.read(google_name))
            except Exception as error:  # noqa: BLE001
                check("embedded Firebase configuration", False, str(error))
            else:
                check("embedded Firebase bundle matches", google.get("BUNDLE_ID") == EXPECTED_BUNDLE_ID,
                      str(google.get("BUNDLE_ID")))
                check("embedded Firebase project", bool(google.get("PROJECT_ID")),
                      str(google.get("PROJECT_ID")))
                client = google.get("CLIENT_ID")
                reversed_client = google.get("REVERSED_CLIENT_ID")
                schemes = {
                    scheme
                    for entry in (info.get("CFBundleURLTypes") or [])
                    for scheme in (entry.get("CFBundleURLSchemes") or [])
                }
                if client and reversed_client:
                    check("Google callback URL scheme registered", reversed_client in schemes,
                          reversed_client)
                else:
                    check("Google callback configuration present", False, "CLIENT_ID or REVERSED_CLIENT_ID missing")
        else:
            check("embedded Firebase configuration", False, "GoogleService-Info.plist missing")

        icon_names = [name for name in names if name.startswith(app_prefix + "Assets.car")]
        check("compiled asset catalog", bool(icon_names), ", ".join(icon_names[:3]))

    print(f"RESULT: {'PASS' if not failures else 'FAIL'}")
    if failures:
        print("Failed checks: " + ", ".join(failures))
    return not failures


def read_expected_checksums(directory: Path) -> dict[str, str]:
    manifest = directory / "SHA256SUMS.txt"
    if not manifest.is_file():
        return {}
    expected: dict[str, str] = {}
    for line in manifest.read_text(encoding="utf-8").splitlines():
        parts = line.split()
        if len(parts) == 2:
            expected[parts[1]] = parts[0]
    return expected


def main() -> int:
    global EXPECTED_BUNDLE_ID, EXPECTED_VERSION, EXPECTED_BUILD, EXPECTED_MIN_OS
    global EXPECTED_SIGNED, REQUIRE_PRIVACY_MANIFEST
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ipa", nargs="+", type=Path)
    parser.add_argument("--bundle-id", default="com.wildcircuits36611.teamhub")
    parser.add_argument("--version", default="1.5")
    parser.add_argument("--build", default="10")
    parser.add_argument("--min-os", default="17.0")
    parser.add_argument("--no-checksum", action="store_true", help="skip SHA256SUMS.txt comparison")
    parser.add_argument("--signed", action="store_true",
                        help="expect an App Store signed IPA with a provisioning profile, privacy manifest and export key")
    parser.add_argument("--require-privacy-manifest", action="store_true",
                        help="require the embedded privacy manifest and export-compliance key")
    args = parser.parse_args()

    EXPECTED_BUNDLE_ID = args.bundle_id
    EXPECTED_VERSION = args.version
    EXPECTED_BUILD = args.build
    EXPECTED_MIN_OS = args.min_os
    EXPECTED_SIGNED = args.signed
    REQUIRE_PRIVACY_MANIFEST = args.require_privacy_manifest

    results = []
    for ipa in args.ipa:
        expected = None if args.no_checksum else read_expected_checksums(ipa.parent).get(ipa.name)
        results.append(verify(ipa, expected))
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
