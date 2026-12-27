#!/usr/bin/env python3
"""Static release audit for Wild Circuits Team Hub.

Verifies that the shipped app target still matches the post-build source
integrity manifest, that no cloud-AI provider or private signing material is
present, and that the release configuration and documentation are intact.
This is a source check; it does not replace an Xcode build or a device test.

Usage:
    python3 scripts/static-audit.py
    python3 scripts/static-audit.py --write-manifest
    python3 scripts/static-audit.py --self-test
"""

from __future__ import annotations

import argparse
import hashlib
import json
import plistlib
import re
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

EXCLUDED_DIRS = {
    ".git", "build", "DerivedData", "node_modules", ".tools", ".firebase", "xcuserdata",
}
TEXT_SUFFIXES = {".swift", ".plist", ".yml", ".yaml", ".json", ".mjs", ".js", ".py", ".sh", ".md"}
CLOUD_AI_PATTERN = re.compile(r"\b(gemini|openai|chatgpt|generativelanguage|api\.openai\.com)\b", re.I)
SECRET_PATTERNS = {
    "OpenAI-style key": re.compile(r"\bsk-[A-Za-z0-9]{20,}"),
    "Google API key": re.compile(r"\bAIza[0-9A-Za-z_-]{30,}"),
    "private key block": re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----"),
}
FORBIDDEN_SUFFIXES = {".p8", ".p12", ".mobileprovision", ".cer"}
SAFE_ENV_NAMES = {".env.example", ".env.sample", ".env.template"}
EXPECTED_COMMIT = "bc05ca7945c72a7d5e149bec4caf4617fb324b05"


class Audit:
    def __init__(self) -> None:
        self.failures: list[str] = []
        self.warnings: list[str] = []

    def check(self, label: str, ok: bool, detail: str = "") -> None:
        print(f"[{'PASS' if ok else 'FAIL'}] {label}" + (f": {detail}" if detail else ""))
        if not ok:
            self.failures.append(label)

    def warn(self, label: str, detail: str = "") -> None:
        print(f"[WARN] {label}" + (f": {detail}" if detail else ""))
        self.warnings.append(label)

    def report(self) -> int:
        print()
        print(f"Checks failed: {len(self.failures)}")
        print(f"Warnings: {len(self.warnings)}")
        if self.failures:
            print("Failed: " + ", ".join(self.failures))
        print("RESULT: " + ("PASS" if not self.failures else "FAIL"))
        return 0 if not self.failures else 1


def iter_text_files(root: Path):
    for path in root.rglob("*"):
        if not path.is_file():
            continue
        if any(part in EXCLUDED_DIRS for part in path.parts):
            continue
        if path.suffix.lower() in TEXT_SUFFIXES:
            yield path


def iter_all_files(root: Path):
    for path in root.rglob("*"):
        if not path.is_file():
            continue
        if any(part in EXCLUDED_DIRS for part in path.parts):
            continue
        yield path


def forbidden_files(root: Path) -> list[str]:
    """Every private-key/signing file and unapproved .env file, at any depth."""
    found: list[str] = []
    for path in iter_all_files(root):
        relative = path.relative_to(root).as_posix()
        if path.suffix.lower() in FORBIDDEN_SUFFIXES:
            found.append(relative)
        elif path.name.startswith(".env") and path.name not in SAFE_ENV_NAMES:
            found.append(relative)
    return found


def normalized_source_files(root: Path) -> list[Path]:
    roots = ["App", "Core", "Features", "Shared", "Previews", "Resources"]
    files: list[Path] = []
    for name in roots:
        candidate = root / name
        if candidate.is_dir():
            files.extend(path for path in candidate.rglob("*") if path.is_file())
    for name in ["project.yml", "firebase/firestore.rules", "firebase/firestore.indexes.json"]:
        candidate = root / name
        if candidate.is_file():
            files.append(candidate)
    return sorted(files)


def manifest_hashes(root: Path) -> list[str]:
    lines = []
    for path in normalized_source_files(root):
        relative = path.relative_to(root).as_posix()
        digest = hashlib.sha256(path.read_bytes()).hexdigest()
        lines.append(f"{digest}  {relative}")
    return lines


def write_manifest(root: Path, manifest: Path) -> int:
    lines = manifest_hashes(root)
    manifest.parent.mkdir(parents=True, exist_ok=True)
    manifest.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"Wrote {len(lines)} file hashes to {manifest}")
    return 0


def count_tests(path: Path) -> int:
    if not path.is_file():
        return 0
    return len(re.findall(r"func test[A-Za-z0-9_]+", path.read_text(encoding="utf-8")))


def git_value(root: Path, *arguments: str) -> str | None:
    try:
        result = subprocess.run(
            ["git", "-C", str(root), *arguments],
            capture_output=True, text=True, timeout=10, check=False,
        )
    except (OSError, subprocess.SubprocessError):
        return None
    if result.returncode != 0:
        return None
    return result.stdout.strip()


def git_is_ancestor(root: Path, ancestor: str, descendant: str) -> bool:
    try:
        result = subprocess.run(
            ["git", "-C", str(root), "merge-base", "--is-ancestor", ancestor, descendant],
            capture_output=True, timeout=10, check=False,
        )
    except (OSError, subprocess.SubprocessError):
        return False
    return result.returncode == 0


def self_test() -> int:
    """Prove the forbidden-file scan rejects a key that the old scan missed."""
    with tempfile.TemporaryDirectory() as directory:
        root = Path(directory)
        (root / "nested").mkdir()
        (root / "nested" / "AuthKey.p8").write_text("not a real key", encoding="utf-8")
        (root / ".env.production").write_text("SECRET=1", encoding="utf-8")
        (root / ".env.example").write_text("SECRET=", encoding="utf-8")
        found = forbidden_files(root)
        expected = {"nested/AuthKey.p8", ".env.production"}
        if set(found) == expected:
            print(f"PASS: forbidden-file scan found {sorted(found)}")
            return 0
        print(f"FAIL: expected {sorted(expected)}, found {sorted(found)}")
        return 1


def png_dimensions(path: Path) -> tuple[int, int] | None:
    data = path.read_bytes()[:24]
    if len(data) < 24 or data[:8] != b"\x89PNG\r\n\x1a\n" or data[12:16] != b"IHDR":
        return None
    return struct.unpack(">II", data[16:24])


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument("--manifest", type=Path, default=None)
    parser.add_argument("--write-manifest", action="store_true",
                        help="regenerate the manifest from the current tree")
    parser.add_argument("--self-test", action="store_true",
                        help="test the forbidden-file scan against a temporary fixture")
    parser.add_argument("--expected-commit", default=EXPECTED_COMMIT)
    args = parser.parse_args()
    root = args.root.resolve()
    manifest = args.manifest or (root / "release/app-source-manifest.2.0.txt")

    if args.self_test:
        return self_test()
    if args.write_manifest:
        code = write_manifest(root, manifest)
        if code:
            return code

    audit = Audit()

    required = [
        "App/FTCTeamHubApp.swift", "App/ContentView.swift", "App/WildCircuitsLaunchView.swift",
        "Core/Auth/AuthenticationViewModel.swift", "Core/Auth/AuthenticationView.swift",
        "Core/Auth/TeamOnboardingBackend.swift", "Core/Auth/AppleSignIn.swift", "Core/Auth/DeleteAccountView.swift",
        "Features/Team/AppearanceStudioView.swift", "scripts/make-app-icon.py", "Tests/TeamOnboardingTests.swift",
        "Core/DesignSystem/DS.swift", "Core/DesignSystem/Console.swift",
        "Core/Data/OperationsModels.swift", "Core/Data/OperationsMath.swift",
        "Core/Network/FTCScoutAPIClient.swift", "Core/Data/SharedWorkspace.swift",
        "Features/Today/TodayTabView.swift", "Features/Competition/CompetitionTabView.swift",
        "Features/Scout/MatchReportView.swift", "Features/Teams/TeamsTabView.swift",
        "Features/Work/WorkTabView.swift", "Features/Pit/PitTabView.swift",
        "Features/Operations/OperationsHubView.swift", "Features/Operations/FinanceViews.swift",
        "Features/Operations/ProcurementViews.swift", "Features/Operations/MeetingViews.swift",
        "Features/Film/LocalAssistant.swift", "Features/Film/FilmLibrary.swift",
        "firebase/firestore.rules", "firebase/firestore.indexes.json", "project.yml",
        "firebase/package.json", "firebase/pnpm-lock.yaml", "firebase/pnpm-workspace.yaml",
        "firebase/edge-cases.test.mjs", "Resources/PrivacyInfo.xcprivacy",
        "Resources/GoogleService-Info.plist",
        "docs/app-store/README.md", "docs/app-store/privacy-policy.md",
        "docs/app-store/terms-of-use.md", "docs/app-store/support.md", "docs/app-store/app-store-listing.md",
        "docs/app-store/review-notes.md", "docs/app-store/submission-runbook.md",
        "docs/app-store/app-store-connect-listing.md",
        "docs/app-store/publish-2.0.md",
        "docs/app-store/publish-2.0-mac.md",
        "APP_STORE_SUBMISSION_GUIDE.md",
        "Shared/AppLinks.swift", "Shared/LegalViews.swift", "Shared/TeamRoles.swift", "Shared/AIPrivacy.swift",
        "Core/Data/PartsCatalog.swift", "Features/Operations/PartsCatalogView.swift",
        "Resources/legal-privacy-policy.md", "Resources/legal-terms-of-use.md", "Resources/legal-support.md",
        "Shared/Utilities/ContentSafety.swift", "Features/Film/AIDisclosureViews.swift",
        ".github/workflows/app-store.yml", ".github/workflows/app-store-screenshots.yml",
        "scripts/build-app-store-ipa.sh", "scripts/ExportOptions.app-store.plist.example",
        "scripts/capture-app-store-screenshots.sh", "scripts/export-xcresult-screenshots.py",
        "UITests/AppStoreScreenshotTests.swift",
    ]
    for relative in required:
        audit.check(f"required file {relative}", (root / relative).is_file())

    project = (root / "project.yml").read_text(encoding="utf-8") if (root / "project.yml").is_file() else ""
    audit.check("bundle id is Wild Circuits", "PRODUCT_BUNDLE_IDENTIFIER: com.wildcircuits36611.teamhub" in project)
    audit.check("release version is 2.0", 'MARKETING_VERSION: "2.0"' in project)
    audit.check("release build is 16", 'CURRENT_PROJECT_VERSION: "16"' in project)
    audit.check("iOS 17 deployment target", 'iOS: "17.0"' in project)
    audit.check("Firebase pinned", 'exactVersion: "12.6.0"' in project)
    audit.check("GoogleSignIn pinned", 'exactVersion: "9.0.0"' in project)
    audit.check("MLX pinned", 'exactVersion: "2.31.3"' in project)
    audit.check("device entitlements configured",
                '"CODE_SIGN_ENTITLEMENTS[sdk=iphoneos*]": scripts/Device.entitlements' in project)

    firebase_path = root / "Resources/GoogleService-Info.plist"
    if firebase_path.is_file():
        try:
            firebase = plistlib.loads(firebase_path.read_bytes())
            audit.check("Firebase config matches the app bundle and live project",
                        firebase.get("BUNDLE_ID") == "com.wildcircuits36611.teamhub"
                        and firebase.get("PROJECT_ID") == "wild-circuits-team-hub"
                        and all(firebase.get(key) for key in
                                ("API_KEY", "GOOGLE_APP_ID", "CLIENT_ID", "REVERSED_CLIENT_ID")))
        except (plistlib.InvalidFileException, ValueError, TypeError):
            audit.check("Firebase config parses", False)
    else:
        audit.check("Firebase config is present for local builds", False)

    device_entitlements = (root / "scripts/Device.entitlements").read_text(encoding="utf-8") \
        if (root / "scripts/Device.entitlements").is_file() else ""
    simulator_entitlements = (root / "scripts/Simulator.entitlements").read_text(encoding="utf-8") \
        if (root / "scripts/Simulator.entitlements").is_file() else ""
    audit.check("Apple sign-in entitlement present for device and simulator",
                "com.apple.developer.applesignin" in device_entitlements
                and "com.apple.developer.applesignin" in simulator_entitlements)

    app_store_workflow_path = root / ".github/workflows/app-store.yml"
    app_store_workflow = app_store_workflow_path.read_text(encoding="utf-8") \
        if app_store_workflow_path.is_file() else ""
    audit.check("App Store workflow is manual, cloud-signed and secret-guarded",
                all(token in app_store_workflow for token in [
                    "workflow_dispatch", "macos-26", "FTCTEAMHUB_APPLE_TEAM_ID",
                    "FTCTEAMHUB_ASC_KEY_ID", "FTCTEAMHUB_ASC_ISSUER_ID",
                    "FTCTEAMHUB_ASC_PRIVATE_KEY_P8", "scripts/build-app-store-ipa.sh",
                    "Remove App Store Connect API key"])
                and "ABCDE12345" not in app_store_workflow)
    export_template_path = root / "scripts/ExportOptions.app-store.plist.example"
    export_template = export_template_path.read_text(encoding="utf-8") \
        if export_template_path.is_file() else ""
    audit.check("App Store export template uses app-store-connect, distribution signing and upload symbols",
                all(token in export_template for token in [
                    "app-store-connect", "uploadSymbols", "manageAppVersionAndBuildNumber", "teamID",
                    "signingCertificate", "Apple Distribution"]))
    store_build_path = root / "scripts/build-app-store-ipa.sh"
    store_build = store_build_path.read_text(encoding="utf-8") if store_build_path.is_file() else ""
    verify_ipa_path = root / "scripts/verify-ipa.py"
    verify_ipa = verify_ipa_path.read_text(encoding="utf-8") if verify_ipa_path.is_file() else ""
    audit.check("App Store build script archives unsigned, cloud-signs at export and verifies the IPA",
                all(token in store_build for token in [
                    "CODE_SIGNING_ALLOWED=NO", "CODE_SIGNING_REQUIRED=NO", 'CODE_SIGN_IDENTITY=""',
                    "codesign --force --sign - --entitlements scripts/Device.entitlements",
                    "-allowProvisioningUpdates", "-authenticationKeyPath", "-authenticationKeyID",
                    "-authenticationKeyIssuerID", "codesign --verify --deep --strict",
                    "Apple Distribution", "com.apple.developer.applesignin",
                    "verify-ipa.py", "--signed", "Set :destination upload",
                    "git status --porcelain"])
                and store_build.count("-exportArchive") == 2
                and store_build.count('"${auth_flags[@]}"') == 2
                and 'archivePath "$archive" "${build_settings[@]}"' in store_build
                and "--signed" in verify_ipa and "privacy manifest embedded" in verify_ipa)
    shots_workflow_path = root / ".github/workflows/app-store-screenshots.yml"
    shots_workflow = shots_workflow_path.read_text(encoding="utf-8") \
        if shots_workflow_path.is_file() else ""
    shots_script_path = root / "scripts/capture-app-store-screenshots.sh"
    shots_script = shots_script_path.read_text(encoding="utf-8") if shots_script_path.is_file() else ""
    shots_test_path = root / "UITests/AppStoreScreenshotTests.swift"
    shots_test = shots_test_path.read_text(encoding="utf-8") if shots_test_path.is_file() else ""
    audit.check("App Store screenshot workflow captures iPhone and iPad sets",
                "workflow_dispatch" in shots_workflow and "macos-26" in shots_workflow
                and all(token in shots_workflow for token in ["iphone", "iphone-medium", "ipad",
                                                              "scripts/capture-app-store-screenshots.sh"])
                and all(token in shots_script for token in [
                    "export-xcresult-screenshots.py", "FTCTeamHubUITests/AppStoreScreenshotTests",
                    "status_bar", "iPhone 17 Pro Max", "iPad Pro 13-inch", "iphone-medium"])
                and all(token in (root / "scripts/export-xcresult-screenshots.py").read_text(encoding="utf-8")
                        for token in ["iphone-medium", "1206, 2622", "2064, 2752"])
                and all(name in shots_test for name in [
                    "01-home-dark", "02-match-day-brief-dark", "03-hub-dark",
                    "04-invite-ready-dark", "05-team-chat-dark", "06-scouting-light",
                    "07-work-tasks-light", "08-team-access-light", "09-sign-in-legal-light",
                    "10-settings-about-light", "--ui-testing-membership", "settings-privacy-policy",
                    "settings-about", "settings-credit"]))

    stored_updated: list[str] = []
    for name in ["App", "Core", "Features", "Shared", "Previews"]:
        folder = root / name
        if not folder.is_dir():
            continue
        for path in folder.rglob("*.swift"):
            text = path.read_text(encoding="utf-8")
            pattern = r"^\s*(?:@Attribute\([^)]*\)\s+)?(?:private\s+|fileprivate\s+|internal\s+|public\s+)?var\s+updated\s*:\s*Date\b"
            for match in re.finditer(pattern, text, re.M):
                line = text.count("\n", 0, match.start()) + 1
                stored_updated.append(f"{path.relative_to(root).as_posix()}:{line}")
    audit.check("no stored SwiftData field named updated", not stored_updated,
                "; ".join(stored_updated[:5]))

    info_path = root / "Resources/Info.plist"
    if info_path.is_file():
        info = plistlib.loads(info_path.read_bytes())
        audit.check("launch screen key present", "UILaunchScreen" in info)
        launch_screen = info.get("UILaunchScreen")
        audit.check("launch screen is obsidian with no stretched logo",
                    isinstance(launch_screen, dict)
                    and launch_screen.get("UIColorName") == "LaunchBackground"
                    and "UIImageName" not in launch_screen)
        launch_colors_path = root / "Resources/Assets.xcassets/LaunchBackground.colorset/Contents.json"
        try:
            launch_colors = json.loads(launch_colors_path.read_text(encoding="utf-8"))
            components = [item.get("color", {}).get("components", {})
                          for item in launch_colors.get("colors", [])]
            obsidian_launch = bool(components) and all(
                abs(float(component.get("red", -1)) - 7 / 255) < 0.002
                and abs(float(component.get("green", -1)) - 7 / 255) < 0.002
                and abs(float(component.get("blue", -1)) - 10 / 255) < 0.002
                for component in components
            )
        except (OSError, ValueError, TypeError, AttributeError):
            obsidian_launch = False
        audit.check("launch background color is deep obsidian", obsidian_launch)
        camera_purpose = info.get("NSCameraUsageDescription", "")
        audit.check("camera purpose string explains the benefit and privacy",
                    bool(camera_purpose) and len(camera_purpose) >= 80
                    and "QR" in camera_purpose and "this device" in camera_purpose)
        usage_keys = {key for key in info if key.startswith("NS") and key.endswith("UsageDescription")}
        audit.check("only the camera permission is declared", usage_keys == {"NSCameraUsageDescription"},
                    "; ".join(sorted(usage_keys)))
        audit.check("no App Tracking Transparency usage key",
                    "NSUserTrackingUsageDescription" not in info)
        audit.check("no App Transport Security exceptions in Info.plist",
                    "NSAppTransportSecurity" not in info and "NSAllowsArbitraryLoads" not in info)
        audit.check("bundle id uses build setting", info.get("CFBundleIdentifier") == "$(PRODUCT_BUNDLE_IDENTIFIER)")
        audit.check("export compliance key declares exempt encryption only",
                    info.get("ITSAppUsesNonExemptEncryption") is False)
    else:
        audit.check("Resources/Info.plist exists", False)

    privacy_path = root / "Resources/PrivacyInfo.xcprivacy"
    if privacy_path.is_file():
        try:
            privacy = plistlib.loads(privacy_path.read_bytes())
            audit.check("privacy manifest disables tracking", privacy.get("NSPrivacyTracking") is False)
            declared_types = {
                item.get("NSPrivacyCollectedDataType")
                for item in privacy.get("NSPrivacyCollectedDataTypes", [])
                if isinstance(item, dict)
            }
            expected_types = {
                "NSPrivacyCollectedDataTypeName", "NSPrivacyCollectedDataTypeEmailAddress",
                "NSPrivacyCollectedDataTypeUserID",
                "NSPrivacyCollectedDataTypeOtherFinancialInfo",
                "NSPrivacyCollectedDataTypeEmailsOrTextMessages",
                "NSPrivacyCollectedDataTypeOtherUserContent",
            }
            audit.check("privacy manifest declares the exact six app-collected data types",
                        declared_types == expected_types,
                        f"{len(declared_types)} types declared")
            audit.check("privacy manifest does not declare phone collection or tracking domains",
                        "NSPrivacyCollectedDataTypePhoneNumber" not in declared_types
                        and privacy.get("NSPrivacyTrackingDomains") == [])
            accessed = {
                item.get("NSPrivacyAccessedAPIType"): set(item.get("NSPrivacyAccessedAPITypeReasons", []))
                for item in privacy.get("NSPrivacyAccessedAPITypes", [])
                if isinstance(item, dict)
            }
            audit.check("privacy manifest declares UserDefaults reason",
                        "CA92.1" in accessed.get("NSPrivacyAccessedAPICategoryUserDefaults", set()))
            audit.check("privacy manifest declares disk space reason",
                        "E174.1" in accessed.get("NSPrivacyAccessedAPICategoryDiskSpace", set()))
        except (plistlib.InvalidFileException, ValueError, TypeError):
            audit.check("privacy manifest parses", False)

    icon = root / "Resources/Assets.xcassets/AppIcon.appiconset/Contents.json"
    if icon.is_file():
        icon_json = icon.read_text(encoding="utf-8")
        audit.check("single 1024 app icon", '"size" : "1024x1024"' in icon_json)
        icon_png = root / "Resources/Assets.xcassets/AppIcon.appiconset/ftc-team-hub-app-icon.png"
        audit.check("app icon image present", icon_png.is_file())
        if icon_png.is_file():
            raw = icon_png.read_bytes()
            opaque = (len(raw) >= 26 and raw[:8] == b"\x89PNG\r\n\x1a\n"
                      and raw[25] in (0, 2, 3) and b"tRNS" not in raw)
            audit.check("app icon is opaque 1024 RGB PNG", opaque)
    else:
        audit.check("app icon catalog exists", False)

    index_path = root / "firebase/firestore.indexes.json"
    index_text = index_path.read_text(encoding="utf-8") if index_path.is_file() else ""
    audit.check("firestore index config matches automatic-index queries",
                '"collectionGroup": "records"' in index_text and '"fieldPath": "data"' in index_text and '"collectionGroup": "messages"' not in index_text)

    ai_hits: list[str] = []
    secret_hits: list[str] = []
    for path in iter_text_files(root):
        relative = path.relative_to(root).as_posix()
        if "GoogleService-Info.plist" in relative:
            # Firebase iOS configuration is public client configuration, not a private key.
            continue
        try:
            text = path.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue
        parts = path.relative_to(root).parts
        historical = "archive" in parts or "portfolio" in parts
        if not historical and (path.suffix == ".swift" or path.suffix in {".plist", ".mjs"}):
            for match in CLOUD_AI_PATTERN.finditer(text):
                line = text.count("\n", 0, match.start()) + 1
                ai_hits.append(f"{relative}:{line}:{match.group(0)}")
        if path.suffix in {".swift", ".plist", ".yml", ".yaml", ".json", ".mjs", ".js", ".py", ".sh"}:
            for label, pattern in SECRET_PATTERNS.items():
                if pattern.search(text):
                    secret_hits.append(f"{relative}:{label}")
    forbidden = forbidden_files(root)
    audit.check("no cloud-AI provider in current runtime sources", not ai_hits, "; ".join(ai_hits[:5]))
    audit.check("no private credentials or signing material anywhere (including archive)",
                not secret_hits and not forbidden, "; ".join((secret_hits + forbidden)[:5]))

    view_model = (root / "Core/Auth/AuthenticationViewModel.swift").read_text(encoding="utf-8") \
        if (root / "Core/Auth/AuthenticationViewModel.swift").is_file() else ""
    safety = (root / "Shared/Utilities/ContentSafety.swift").read_text(encoding="utf-8") \
        if (root / "Shared/Utilities/ContentSafety.swift").is_file() else ""
    workspace_source = (root / "Core/Data/SharedWorkspace.swift").read_text(encoding="utf-8") \
        if (root / "Core/Data/SharedWorkspace.swift").is_file() else ""
    assistant_source = (root / "Features/Film/LocalAssistant.swift").read_text(encoding="utf-8") \
        if (root / "Features/Film/LocalAssistant.swift").is_file() else ""
    mlx_source = (root / "Features/Film/MLXQuestionEngine.swift").read_text(encoding="utf-8") \
        if (root / "Features/Film/MLXQuestionEngine.swift").is_file() else ""
    audit.check("content safety filter covers chat, records, team names and AI inputs and outputs",
                all(marker in safety for marker in ["enum ContentSafety", "static func isUnsafe", "static func isUnsafe(payload: Data)",
                                                    "static func filteredAIResponse", "case record = \"record\""])
                and "ContentSafety.validate(text, field: .message)" in workspace_source
                and "ContentSafety.isUnsafe(payload: record.payload)" in workspace_source
                and "ContentSafety.validate(teamName, field: .teamName)" in view_model
                and "ContentSafety.validate(question, field: .question)" in assistant_source
                and "ContentSafety.filteredAIResponse(response.content)" in assistant_source
                and "ContentSafety.filteredAIResponse(result.content)" in assistant_source
                and "ContentSafety.validate(question, field: .question)" in mlx_source
                and "ContentSafety.filteredAIResponse(output)" in mlx_source)
    assistant_views = (root / "Features/Film/LocalAssistantViews.swift").read_text(encoding="utf-8") \
        if (root / "Features/Film/LocalAssistantViews.swift").is_file() else ""
    disclosure_views = (root / "Features/Film/AIDisclosureViews.swift").read_text(encoding="utf-8") \
        if (root / "Features/Film/AIDisclosureViews.swift").is_file() else ""
    audit.check("first-time AI disclosure requires explicit consent and names providers",
                all(marker in disclosure_views for marker in [
                    "struct AIDataDisclosureView", "I Agree", "Not Now", "interactiveDismissDisabled",
                    "Apple Foundation Models", "Hugging Face", "AppLinks.modelDownloadOrigin",
                    "struct AIDisclosureNotice", "struct AIReportView"])
                and all(marker in assistant_views for marker in [
                    "showingDisclosure", "AIDataDisclosureView", "AIPrivacy.accept(uid:",
                    "AIPrivacy.isAccepted(uid:", "pendingAction", "Report Answer", "AIReportView"]))
    audit.check("film review gates analyze behind AI consent and reports observations",
                all(marker in assistant_views for marker in [
                    "pendingReview", "showingDisclosure", "Report AI Observation", "reportingObservation",
                    "AIReportView(surface: \"Film review observation\""]))
    chat_source = (root / "Features/Team/TeamChatView.swift").read_text(encoding="utf-8") \
        if (root / "Features/Team/TeamChatView.swift").is_file() else ""
    audit.check("chat messages have visible Report and Block buttons",
                all(marker in chat_source for marker in [
                    "Button(\"Report\", systemImage: \"flag\"", "Button(\"Block\", systemImage: \"hand.raised\"",
                    "onReport:", "onBlock:", "Report Message", "Block Teammate"]))
    gitignore = (root / ".gitignore").read_text(encoding="utf-8") if (root / ".gitignore").is_file() else ""
    audit.check(".gitignore excludes env files and signing material",
                all(pattern in gitignore.splitlines() for pattern in [".env", ".env.*", "*.p8", "*.p12", "*.mobileprovision"]))
    placeholder_hits: list[str] = []
    tracking_hits: list[str] = []
    token_hits: list[str] = []
    required_reason_hits: list[str] = []
    for name in ["App", "Core", "Features", "Shared", "Previews"]:
        folder = root / name
        if not folder.is_dir():
            continue
        for path in folder.rglob("*.swift"):
            source = path.read_text(encoding="utf-8")
            relative = path.relative_to(root).as_posix()
            for marker in ["TODO", "FIXME", "Lorem ipsum", "Coming soon"]:
                if marker in source:
                    placeholder_hits.append(f"{relative}:{marker}")
            for banned in ["import AdSupport", "import AppTrackingTransparency", "ASIdentifierManager", "ATTrackingManager"]:
                if banned in source:
                    tracking_hits.append(f"{relative}:{banned}")
            if re.search(r"UserDefaults[^\n]*(token|password|secret|credential)", source, re.I):
                token_hits.append(relative)
            for api in [".contentModificationDateKey", ".creationDateKey", ".contentAccessDateKey", "systemUptime", "mach_absolute_time"]:
                if api in source:
                    required_reason_hits.append(f"{relative}:{api}")
    audit.check("no placeholder text or TODO markers in app sources", not placeholder_hits, "; ".join(placeholder_hits[:5]))
    audit.check("no IDFA or App Tracking Transparency SDK is used", not tracking_hits, "; ".join(tracking_hits[:5]))
    audit.check("no tokens or passwords stored in UserDefaults", not token_hits, "; ".join(token_hits[:5]))
    audit.check("no undeclared file-timestamp or boot-time Required Reason APIs in app sources",
                not required_reason_hits, "; ".join(required_reason_hits[:5]))

    rules = (root / "firebase/firestore.rules").read_text(encoding="utf-8") if (root / "firebase/firestore.rules").is_file() else ""
    for marker in ["verifiedAccount()", "workspaces/{team}", "workspaceUsers/{uid}/memberships", "invites/{address}",
                   "'apple.com'", "administrator(team)", "financeFields", "'financeEntry'", "'bomLine'", "'meeting'",
                   "financeRecords", "createsWorkspace", "validApprover", "financeKind"]:
        audit.check(f"rules include {marker}", marker in rules)

    messages_block = re.search(r"match /messages/\{id\} \{(.*?)\n      \}", rules, re.S)
    moderation_path = root / "Core/Data/WorkspaceModeration.swift"
    moderation = moderation_path.read_text(encoding="utf-8") if moderation_path.is_file() else ""
    audit.check("team leads can remove reported chat messages",
                bool(messages_block) and "allow delete: if coordinator(team);" in messages_block.group(1)
                and "func removeReportedMessage" in moderation)

    shared_workspace = (root / "Core/Data/SharedWorkspace.swift").read_text(encoding="utf-8") \
        if (root / "Core/Data/SharedWorkspace.swift").is_file() else ""
    shared_record = (root / "Core/Data/SharedRecord.swift").read_text(encoding="utf-8") \
        if (root / "Core/Data/SharedRecord.swift").is_file() else ""
    edge_test_text = (root / "firebase/edge-cases.test.mjs").read_text(encoding="utf-8") \
        if (root / "firebase/edge-cases.test.mjs").is_file() else ""
    checklist_source = (root / "Features/Pit/ChecklistViews.swift").read_text(encoding="utf-8") \
        if (root / "Features/Pit/ChecklistViews.swift").is_file() else ""
    audit.check("non-coordinators cannot list legacy finance documents from records",
                "allow list: if coordinator(team)\n          || (member(team) && resource.data.kind in ['task', 'note', 'idea', 'inventory'" in rules
                and "static var memberVisibleKinds: [String]" in shared_record
                and "enum SharedRecordKind: String, Codable, CaseIterable" in shared_record
                and "team.canCoordinate ? records : records.whereField(\"kind\", in: SharedRecordKind.memberVisibleKinds)" in shared_workspace)
    audit.check("finance approvers must be the acting coordinator or preserve the recorded approver",
                "resource.data.data.get('approvedBy', '') == value" in rules
                and "function validApprover(team, value)" in rules)
    audit.check("task rules require every field the app decodes and the client falls back safely",
                "'tags' in data && data.tags is list && data.tags.size() <= 20\n          && 'dateCreated' in data && data.dateCreated is number" in rules
                and "data.keys().hasOnly(['id', 'title', 'assignedToID', 'status', 'priority', 'deadline', 'tags', 'dateCreated', 'notes'])" in rules
                and "tags = (try? container.decode([String].self, forKey: .tags)) ?? []" in shared_record
                and "dateCreated = (try? container.decode(Date.self, forKey: .dateCreated))" in shared_record)
    audit.check("notebook author names must match the author's roster name",
                "data.authorName == get(memberPath(team, author)).data.name" in rules
                and "authorName = try container.decode(String.self, forKey: .authorName)" in shared_record)
    audit.check("signed-off checklist runs stay immutable and cannot borrow another member's name",
                "data.items == resource.data.data.items" in rules
                and "|| data == resource.data.data))" in rules
                and "data.completedBy == request.auth.uid" in rules
                and "run.completedBy = auth.currentUser?.id" in checklist_source
                and "shared?.members.first(where: { $0.id == completedBy })?.name" in checklist_source)
    audit.check("pending writes wait for the member name sync before sending notes",
                "membersLoaded = true" in shared_workspace
                and "nameSyncPending = true" in shared_workspace
                and "recordsReady, membersLoaded, !nameSyncPending, !flushing" in shared_workspace)
    audit.check("practice readiness needs both readyBy and readyAt from the acting coordinator",
                "(!('readyBy' in data) && !('readyAt' in data))" in rules
                and "data.readyBy == request.auth.uid && data.readyAt is number" in rules)
    audit.check("revocation invalidates older invitations and records revokedAt",
                "get(invite).data.invitedAt > get(memberPath(team, uid)).data.revokedAt" in rules
                and "request.resource.data.revokedAt == request.time" in rules
                and "!TeamRoles.isAdministrator(member.role), TeamRoles.invitable.contains(member.role)" in shared_workspace
                and '"active": false, "revokedAt": FieldValue.serverTimestamp()' in shared_workspace
                and '"active": false, "role": "member", "revokedAt": FieldValue.serverTimestamp()' in view_model)
    audit.check("emulator tests cover every security hardening case",
                all(name in edge_test_text for name in [
                    "non-coordinators cannot list legacy finance documents from records",
                    "practice session readiness requires a coordinator to set both fields together",
                    "a signed-off checklist run keeps its contents after completion",
                    "revoking a member invalidates a pre-existing invitation",
                    "a coordinator cannot approve finance under another coordinator name",
                    "task writes require the fields the app needs to decode a task",
                    "notebook entries must use the author roster name",
                    "an inactive member without a revocation timestamp cannot accept an invite"]))
    deps_text = (root / "firebase/package.json").read_text(encoding="utf-8") \
        if (root / "firebase/package.json").is_file() else ""
    workspace_yaml = (root / "firebase/pnpm-workspace.yaml").read_text(encoding="utf-8") \
        if (root / "firebase/pnpm-workspace.yaml").is_file() else ""
    ios_workflow = (root / ".github/workflows/ios.yml").read_text(encoding="utf-8") \
        if (root / ".github/workflows/ios.yml").is_file() else ""
    audit.check("Firebase dev dependencies and pnpm overrides are pinned to patched versions",
                '"@firebase/rules-unit-testing": "6.0.0"' in deps_text
                and '"firebase": "13.5.1"' in deps_text
                and '"firebase-tools": "16.0.1"' in deps_text
                and "cross-spawn: 7.1.2" in workspace_yaml
                and "tar: 8.2.0" in workspace_yaml
                and "websocket-driver: 0.8.3" in workspace_yaml
                and '"glob@>=9.0.0 <14.0.0": 14.0.9' in workspace_yaml)
    audit.check("CI uses Node 24 and Java 25 for the patched Firebase emulator toolchain",
                ios_workflow.count("node-version: '24'") >= 2
                and ios_workflow.count("java-version: '25'") >= 2
                and "node-version: '22'" not in ios_workflow
                and "java-version: '21'" not in ios_workflow)

    audit.check("Sign in with Apple implemented",
                "func signInWithApple" in view_model and "ASAuthorizationAppleIDRequest" in view_model)
    audit.check("provider reauthentication implemented",
                all(name in view_model for name in
                    ["reauthenticateWithApple", "reauthenticateWithGoogle", "reauthenticateWithPassword"]))
    audit.check("account deletion with ownership handoff implemented",
                "func deleteAccount" in view_model and "ownershipHandoffRequired" in view_model
                and "AccountLocalData.scheduleRemoval" in view_model
                and "performScheduledRemovals" in view_model)
    audit.check("Apple token revocation attempted during deletion",
                "revokeToken(withAuthorizationCode:" in view_model
                and "authorizationCode" in view_model)

    canonical_repo = "https://github.com/absingh-code/ftc-APP-Abhi"
    old_repo = "github.com/absingh-code/ftc-engineering-portfolio"
    app_links = (root / "Shared/AppLinks.swift").read_text(encoding="utf-8") \
        if (root / "Shared/AppLinks.swift").is_file() else ""
    legal_views = (root / "Shared/LegalViews.swift").read_text(encoding="utf-8") \
        if (root / "Shared/LegalViews.swift").is_file() else ""
    team_source = (root / "Features/Team/TeamTabView.swift").read_text(encoding="utf-8") \
        if (root / "Features/Team/TeamTabView.swift").is_file() else ""
    auth_view = (root / "Core/Auth/AuthenticationView.swift").read_text(encoding="utf-8") \
        if (root / "Core/Auth/AuthenticationView.swift").is_file() else ""
    app_source_github = []
    for base in ["App", "Core", "Features", "Shared"]:
        folder = root / base
        if folder.is_dir():
            for path in folder.rglob("*.swift"):
                if "github.com" in path.read_text(encoding="utf-8").lower():
                    app_source_github.append(path.relative_to(root).as_posix())
    audit.check("app source has no GitHub links", not app_source_github, ", ".join(app_source_github[:5]))
    legal_resources = ["Resources/legal-privacy-policy.md", "Resources/legal-terms-of-use.md",
                       "Resources/legal-support.md"]
    legal_texts = {name: (root / name).read_text(encoding="utf-8") if (root / name).is_file() else ""
                   for name in legal_resources}
    audit.check("bundled legal documents exist, contain the contact email and no GitHub links",
                all("ftc36611@gmail.com" in body for body in legal_texts.values())
                and all("github.com" not in body.lower() for body in legal_texts.values())
                and "Privacy Policy — Team Hub" in legal_texts["Resources/legal-privacy-policy.md"]
                and "Terms of Use — Team Hub" in legal_texts["Resources/legal-terms-of-use.md"]
                and "## Get help" in legal_texts["Resources/legal-support.md"])
    audit.check("AppLinks defines bundled legal resources and mailto contact with no external legal URLs",
                all(marker in app_links for marker in [
                    "static let CONTACT_EMAIL = \"ftc36611@gmail.com\"", "static let legalConsentVersion = 1",
                    "PRIVACY_RESOURCE = \"legal-privacy-policy\"", "TERMS_RESOURCE = \"legal-terms-of-use\"",
                    "SUPPORT_RESOURCE = \"legal-support\"", "static func mailURL(subject: String) -> URL",
                    "mailto:\\(CONTACT_EMAIL)?subject=", "supportMailURL", "issueMailURL"])
                and all(token not in app_links for token in
                        ["PRIVACY_POLICY_URL", "TERMS_URL", "SUPPORT_URL", "ISSUES_URL", "github.com"]))
    audit.check("legal views render bundled documents locally and open Mail for contact",
                all(marker in legal_views for marker in [
                    "enum LegalDocument", "struct LegalDocumentSheet", "struct LegalDocumentBody",
                    "struct LegalConsentFooter", "struct LegalDocumentRow", "struct ContactSupportRow",
                    "struct LegalAgreementToggle", "struct LegalConsentGateView",
                    "By continuing, you agree to our", "Terms of Use", "Privacy Policy",
                    "Bundle.main.url(forResource:", "openURL(", "minHeight: 44",
                    "init(document: LegalDocument)", "legal-gate-agree", "legal-gate-decline", "legal-agree-toggle"])
                and all(token not in legal_views for token in
                        ["SFSafariViewController", "SafariView", "WKWebView", "WebLink", "github.com"]))
    audit.check("legal consent gate is shown at launch and skipped only for UI testing",
                all(marker in (root / "App/ContentView.swift").read_text(encoding="utf-8")
                    for marker in ["LegalConsentGateView", "legalConsentVersion", "needsLegalConsent",
                                   "--ui-testing-"])
                and "Agree & Continue" in legal_views)
    audit.check("create account asks for a name and requires agreeing to the Privacy Policy",
                all(marker in auth_view for marker in [
                    "TextField(\"Your name\"", "LegalAgreementToggle(isOn: $agreedToLegal)",
                    "agreedToLegal", "canCreateAccount", "step == .create ? name : nil"])
                and auth_view.count("LegalConsentFooter()") >= 4)
    audit.check("Settings shows Privacy, Terms, Support, version and build from bundled documents",
                all(marker in team_source for marker in [
                    "CFBundleShortVersionString", "CFBundleVersion", "Legal & Support",
                    "LegalDocumentRow", "ContactSupportRow", "LegalDocument.privacy", "LegalDocument.terms",
                    "settings-privacy-policy", "settings-terms", "settings-support-guide",
                    "settings-support", "settings-issue", "AppLinks.CONTACT_EMAIL"])
                and old_repo not in team_source and canonical_repo not in team_source
                and "github.com" not in team_source.lower())
    about_view = (root / "Features/Team/AboutView.swift").read_text(encoding="utf-8") \
        if (root / "Features/Team/AboutView.swift").is_file() else ""
    about_info = plistlib.loads((root / "Resources/Info.plist").read_bytes()) \
        if (root / "Resources/Info.plist").is_file() else {}
    audit.check("About screen shows full creator credit and copyright",
                all(marker in about_view for marker in [
                    "struct AboutTeamHubView", "Made and created by Aabheer Singh",
                    "FTC Team 36611 · Wild Circuits", "© 2026 Aabheer Singh. All rights reserved.",
                    "Full credit for the app’s concept, design and development goes to Aabheer Singh"])
                and all(marker in team_source for marker in [
                    "AboutTeamHubView()", "Label(\"About Team Hub\"", "Created by", "Aabheer Singh",
                    "Made and created by Aabheer Singh"])
                and about_info.get("NSHumanReadableCopyright") == "© 2026 Aabheer Singh. All rights reserved.")
    store_docs = root / "docs/app-store"
    stale_docs = [path.name for path in sorted(store_docs.glob("*.md"))
                  if old_repo in path.read_text(encoding="utf-8")] if store_docs.is_dir() else ["missing"]
    live_docs = all((store_docs / name).is_file()
                    and "ftc36611@gmail.com" in (store_docs / name).read_text(encoding="utf-8")
                    and "github.com" not in (store_docs / name).read_text(encoding="utf-8").lower()
                    for name in ["privacy-policy.md", "terms-of-use.md", "support.md"])
    audit.check("App Store docs match the bundled local legal documents and contact email",
                not stale_docs and live_docs, "; ".join(stale_docs[:5]))
    policy_text = (store_docs / "privacy-policy.md").read_text(encoding="utf-8") \
        if (store_docs / "privacy-policy.md").is_file() else ""
    terms_text = (store_docs / "terms-of-use.md").read_text(encoding="utf-8") \
        if (store_docs / "terms-of-use.md").is_file() else ""
    audit.check("privacy policy covers GDPR/CCPA rights, 100% free app and no phone collection",
                all(marker in policy_text for marker in [
                    "100% free", "do not sell", "GDPR", "CCPA", "CPRA", "legal bases",
                    "Standard Contractual Clauses", "data protection authority", "Global Privacy Control",
                    "Children's privacy", "Retention and deletion", "We do not ask for or store your phone number"])
                and "Phone number** if you choose" not in policy_text)
    audit.check("Terms of Use document covers free service, acceptable use, AI, deletion and Apple terms",
                all(marker in terms_text for marker in [
                    "Terms of Use", "100% free", "Acceptable use", "User-generated content",
                    "AI features", "Account deletion", "Apple-specific terms", "Limitation of liability"]))
    guide_text = (root / "APP_STORE_SUBMISSION_GUIDE.md").read_text(encoding="utf-8") \
        if (root / "APP_STORE_SUBMISSION_GUIDE.md").is_file() else ""
    audit.check("submission guide covers bundled in-app legal documents, App Privacy tables and review notes",
                all(marker in guide_text for marker in [
                    "In-app legal documents and contact checklist", "Shared/AppLinks.swift", "CONTACT_EMAIL",
                    "LegalDocumentSheet", "ftc36611@gmail.com", "Bundled in-app Privacy Policy and Terms of Use",
                    "# Privacy Policy — Team Hub", "# Terms of Use — Team Hub",
                    "App Privacy", "Data Used to Track You", "Data Linked to You", "Data Not Linked to You",
                    "Other Diagnostic Data", "Copy-paste review notes", "Demo credentials setup",
                    "Account requirement (Guideline 5.1.1(ii))", "no account-free section is advertised"])
                and "](privacy-policy.md)" not in guide_text and len(guide_text) > 20000
                and "github.com" not in guide_text.lower())
    roles_text = (root / "Shared/TeamRoles.swift").read_text(encoding="utf-8") \
        if (root / "Shared/TeamRoles.swift").is_file() else ""
    catalog_text = (root / "Core/Data/PartsCatalog.swift").read_text(encoding="utf-8") \
        if (root / "Core/Data/PartsCatalog.swift").is_file() else ""
    catalog_view = (root / "Features/Operations/PartsCatalogView.swift").read_text(encoding="utf-8") \
        if (root / "Features/Operations/PartsCatalogView.swift").is_file() else ""
    finance_text = (root / "Features/Operations/FinanceViews.swift").read_text(encoding="utf-8")
    procurement_text = (root / "Features/Operations/ProcurementViews.swift").read_text(encoding="utf-8")
    tests_text = (root / "Tests/TeamOnboardingTests.swift").read_text(encoding="utf-8") \
        if (root / "Tests/TeamOnboardingTests.swift").is_file() else ""
    audit.check("shared team roles add Mentor and Coach coordinators and a single-line invite list",
                all(marker in roles_text for marker in [
                    "enum TeamRoles", "coordinators: Set<String> = [\"admin\", \"mentor\", \"coach\"]",
                    "writers: Set<String> = [\"admin\", \"mentor\", \"coach\", \"member\", \"scout\"]",
                    "struct InviteRoleOption", "static let inviteOptions", "\"Mentor\"", "\"Coach\""])
                and all(marker in team_source for marker in ["TeamRoles.inviteOptions", "roleRow(", "invite-role-"])
                and "roleDetail" not in team_source
                and all("TeamRoles." in (root / name).read_text(encoding="utf-8")
                        for name in ["Core/Auth/AuthenticationViewModel.swift", "Core/Auth/AppleSignIn.swift",
                                     "Core/Auth/DeleteAccountView.swift", "Core/Data/SharedWorkspace.swift",
                                     "Core/Data/TeamPortability.swift", "Features/Operations/MeetingViews.swift"]))
    audit.check("Firestore rules allow Mentor and Coach coordinators and invitation roles",
                all(marker in rules for marker in [
                    "role(team) in ['admin', 'mentor', 'coach']; }",
                    "role(team) in ['admin', 'mentor', 'coach', 'member', 'scout']; }",
                    "value in ['member', 'scout', 'viewer', 'mentor', 'coach']; }",
                    "function coordinator(team) { return member(team) && role(team) in ['admin', 'mentor', 'coach']; }",
                    "resource.data.role in ['mentor', 'coach', 'member', 'scout', 'viewer']",
                    "affectedKeys().hasOnly(['name'])"])
                and "'coach'" in rules)
    audit.check("display names are captured or derived instead of defaulting to Team member",
                all(marker in view_model for marker in [
                    "resolvedDisplayName", "fallbackName(from:", "cleanedName(",
                    "authenticate(email: String, password: String, create: Bool, name: String? = nil)",
                    "updateDisplayName(user.name, for: account)", "account.displayName != displayName",
                    "SharedWorkspace(db: db, team: access, uid: current.id, displayName: current.name)"])
                and all(marker in (root / "Core/Data/SharedWorkspace.swift").read_text(encoding="utf-8")
                        for marker in ["displayName: String = \"\"", "syncOwnDisplayName(from:",
                                       "updateData([\"name\": name])"])
                and "testDisplayNamesUseEnteredNameOrEmailInsteadOfTeamMember" in tests_text
                and "fallbackName(from:" in tests_text
                and "testAcceptInviteAcceptsMentorAndCoachInvitations" in tests_text)
    audit.check("invite success shows a shareable link and code and says the app does not send email",
                all(marker in team_source for marker in [
                    "ftcteamhub://join?code=", "HubCopyPill(text: inviteLink", "Share Invite Link",
                    "Team Hub does not send email", "Invitation ready"])
                and "HubToast" not in team_source)
    audit.check("parts catalog picker covers major FTC vendors and feeds finance, procurement and part plan",
                all(marker in catalog_text for marker in [
                    "struct CatalogPart", "estimatedCents", "enum PartsCatalog",
                    "\"goBILDA\", \"REV Robotics\", \"AndyMark\", \"TETRIX\"", "static func search",
                    "static func partNumber(for", "static func purchaseNote(for"])
                and "PartsCatalog.purchaseNote(for: part)" in procurement_text
                and "PartsCatalog.partNumber(for: part)" in procurement_text
                and all(marker in catalog_view for marker in [
                    "struct PartsCatalogPicker", "Parts Catalog", "Prices are USD list-price estimates",
                    "onSelect(part)", "searchable("])
                and all(marker in finance_text for marker in [
                    "PartsCatalogPicker", "catalogPart: CatalogPart? = nil", "applyCatalog",
                    "Add part from catalog", "Choose from parts catalog"])
                and procurement_text.count("PartsCatalogPicker") >= 2
                and procurement_text.count("Choose from parts catalog") >= 2
                and all(marker in procurement_text for marker in ["applyCatalog", "PartsCatalog.purchaseNote(for: part)"]))
    runbook_text = (store_docs / "submission-runbook.md").read_text(encoding="utf-8") \
        if (store_docs / "submission-runbook.md").is_file() else ""
    audit.check("submission runbook points to the guide's App Privacy tables",
                "APP_STORE_SUBMISSION_GUIDE.md" in runbook_text and "seven data types" not in runbook_text)
    listing_text = (store_docs / "app-store-connect-listing.md").read_text(encoding="utf-8") \
        if (store_docs / "app-store-connect-listing.md").is_file() else ""
    notes_marker = "### Copy-paste review notes"
    notes_fence = guide_text.find("```text", guide_text.find(notes_marker)) if notes_marker in guide_text else -1
    notes_close = guide_text.find("\n```", notes_fence + 7) if notes_fence >= 0 else -1
    notes_block = (guide_text[notes_fence + 7:notes_close].replace("\r\n", "\n").strip("\n")
                   if notes_fence >= 0 and notes_close > notes_fence else "")
    notes_bytes = len(notes_block.encode("utf-8"))
    audit.check("App Store Connect listing checklist covers privacy, age rating, pricing, availability, review notes and demo accounts",
                all(marker in listing_text for marker in [
                    "App Privacy", "Age rating", "Pricing", "Availability", "App Review Information",
                    "Create and seed the two review demo accounts", "Override to Higher Age Rating",
                    "All Countries or Regions", "App Store software", "Sign-in required", "4,000 bytes",
                    "GitHub Actions is not used", "publish-2.0-mac.md"]))
    publish_text = (store_docs / "publish-2.0.md").read_text(encoding="utf-8") \
        if (store_docs / "publish-2.0.md").is_file() else ""
    audit.check("publish-2.0 start page points to the Mac-only guide and marks the Actions route not used",
                all(marker in publish_text for marker in [
                    "2.0 (16)", "publish-2.0-mac.md", "GitHub Actions build route is not used",
                    "Do not start run 6", "Do not upload build 16 twice", "24–48 hours",
                    "Release This Version", "Review Admin", "Review Viewer"]))
    mac_guide_text = (store_docs / "publish-2.0-mac.md").read_text(encoding="utf-8") \
        if (store_docs / "publish-2.0-mac.md").is_file() else ""
    audit.check("Mac beginner guide has all four parts, the Xcode boundary and per-step failure fixes",
                all(marker in mac_guide_text for marker in [
                    "# Part 1 — On the Mac in Xcode", "# Part 2 — In App Store Connect",
                    "# Part 3 — On iPhone and iPad with TestFlight", "# Part 4 — Submit, wait, release",
                    "Xcode ends here", "Step 9 — Upload to App Store Connect",
                    "Step 24 — Release after approval",
                    "absingh-code/ftc-APP-Abhi", "63A8R325TS", "FTCTeamHub", "2.0 (16)",
                    "com.wildcircuits36611.teamhub", "macOS Tahoe", "Xcode 26.6", "xcodegen generate",
                    "brew install xcodegen", "Any iOS Device (arm64)", "Automatically manage signing",
                    "Xcode → Settings…", "Accounts", "Sign in with Apple", "Product → Archive",
                    "xcode-select -p", "command line tools instance", "xcode-select -s /Applications/Xcode.app/Contents/Developer",
                    "Update to recommended settings", "Communication with Apple failed", "mix-swift_Cmlx",
                    "Register Device", "Personal Team", "Membership details", "Perform Changes",
                    "Upload Symbols Failed", "dSYM", "FirebaseFirestoreInternal", "Uploaded to Apple",
                    "copy-paste plain text", "no asterisks or backticks", "2026 Aabheer Singh", "Apple adds the ©",
                    "Distribute App", "App Store Connect", "Upload succeeded.", "24–48 hours",
                    "GitHub Actions build route is **not used**", "Re-run failed jobs",
                    "two uploads with the same build number", "Do not start GitHub Actions run 6",
                    "Privacy Policy URL", "wild-circuits-team-hub", "Override to Higher Age Rating",
                    "Make this app available on Apple Vision Pro", "Release This Version",
                    "Delete Account Permanently", "Add Builds", "WHAT TO TEST", "Ready for Review",
                    "Draft Submission", "Submit for Review", "Pending Developer Release",
                    "Processing for Distribution"])
                and mac_guide_text.count("If it fails:") >= 12
                and mac_guide_text.count("You should see:") >= 10)
    audit.check("Mac beginner guide defines each term in plain words for a first-time Xcode user",
                all(marker in mac_guide_text for marker in [
                    "| **Xcode** |", "| **certificate** |", "| **provisioning profile** |",
                    "| **archive** |", "| **upload** |", "| **TestFlight** |",
                    "| **App Store Connect** |", "| **App Review** |", "| **bundle ID** |",
                    "| **XcodeGen** |", "| **Homebrew**"]))
    audit.check("GitHub Actions build route is marked not used and gives no runnable steps",
                all(marker in runbook_text for marker in [
                    "NOT USED for build 16", "publish-2.0-mac.md", "Do not start run 6"])
                and "Click **Run workflow** and wait" not in runbook_text
                and "You can now trigger **App Store signed release**" not in runbook_text
                and "Open GitHub → **Actions** → **App Store signed release** → **Run workflow**" not in runbook_text
                and "FTCTeamHub-app-store-6" not in runbook_text
                and all(marker in listing_text for marker in [
                    "GitHub Actions is not used", "do not start run 6", "publish-2.0-mac.md"])
                and all(marker in guide_text for marker in [
                    "GitHub Actions is not used", "publish-2.0-mac.md"])
                and all(marker in app_store_workflow for marker in [
                    "NOT USED for build 2.0 (16)", "publish-2.0-mac.md"]))
    app_listing_text = (store_docs / "app-store-listing.md").read_text(encoding="utf-8") \
        if (store_docs / "app-store-listing.md").is_file() else ""
    desc_start = app_listing_text.find("## Description (copy-paste plain text)")
    desc_fence = app_listing_text.find("```text", desc_start) if desc_start >= 0 else -1
    desc_close = app_listing_text.find("\n```", desc_fence + 7) if desc_fence >= 0 else -1
    desc_block = (app_listing_text[desc_fence + 7:desc_close].strip("\n")
                  if desc_fence >= 0 and desc_close > desc_fence else "")
    audit.check("App Store description has a plain-text copy block with no Markdown and fits 4,000 characters",
                desc_start >= 0 and 0 < len(desc_block) <= 4000
                and "**" not in desc_block and "`" not in desc_block
                and all(marker in desc_block for marker in [
                    "Match day and scouting", "Team collaboration", "Operations for coordinators",
                    "made and created by Aabheer Singh", "not affiliated with", "FTCScout"]),
                f"{len(desc_block)} characters")
    audit.check("review notes block fits App Store Connect's 4,000-byte limit and puts the second demo account in Notes",
                notes_fence >= 0 and notes_close > notes_fence and 0 < notes_bytes <= 4000
                and all(token in notes_block for token in ["<admin-email>", "<admin-password>", "<viewer-email>", "<viewer-password>", "<workspace-code>"])
                and "Details for additional accounts should be included in the Notes field" in guide_text
                and "listed in Sign-In Information to test restricted" not in guide_text,
                f"{notes_bytes} bytes")
    audit.check("no phone verification feature remains in the app",
                not (root / "Core/Auth/PhoneVerificationView.swift").exists()
                and all(marker not in view_model for marker in
                        ["requestPhoneCode", "verifyPhoneCode", "isPhoneConfigured", "phoneVerified"])
                and "Phone verification" not in team_source)
    ai_privacy = (root / "Shared/AIPrivacy.swift").read_text(encoding="utf-8") \
        if (root / "Shared/AIPrivacy.swift").is_file() else ""
    audit.check("AI consent and reports are account-scoped and cleared on deletion",
                all(marker in ai_privacy for marker in [
                    "enum AIPrivacy", "consentKey(uid:", "reportsKey(uid:", "static func clear(uid:",
                    "legacyReportsKey", "enum AIOutputReportStore"])
                and "AIPrivacy.clear(uid: uid)" in (root / "Core/Auth/AppleSignIn.swift").read_text(encoding="utf-8")
                and "AIOutputReportStore.record(uid: auth.currentUser?.id ?? \"\"" in
                    (root / "Features/Film/AIDisclosureViews.swift").read_text(encoding="utf-8"))

    onboarding_tests = root / "Tests/TeamOnboardingTests.swift"
    onboarding_text = onboarding_tests.read_text(encoding="utf-8") if onboarding_tests.is_file() else ""
    onboarding_count = count_tests(onboarding_tests)
    app_unit = count_tests(root / "Tests/FTCTeamHubTests.swift") + onboarding_count
    native = count_tests(root / "Tests/NativeCollaborationTests.swift")
    ui_tests = count_tests(root / "UITests/WorkspaceSmokeTests.swift")
    audit.check("app unit tests present", app_unit >= 35, f"{app_unit} test functions")
    audit.check("direct onboarding tests call createTeam and acceptInvite",
                onboarding_count >= 15
                and "FakeOnboardingBackend" in onboarding_text
                and ".createTeam(" in onboarding_text and ".acceptInvite(" in onboarding_text
                and ".handleInviteLink(" in onboarding_text,
                f"{onboarding_count} onboarding test functions")
    audit.check("native integration test present", native >= 2, f"{native} test functions")
    audit.check("UI smoke tests present", ui_tests >= 14, f"{ui_tests} test functions")
    ui_test_text = (root / "UITests/WorkspaceSmokeTests.swift").read_text(encoding="utf-8") \
        if (root / "UITests/WorkspaceSmokeTests.swift").is_file() else ""
    audit.check("launch splash capture test fixture is present",
                "func testLaunchSplash()" in ui_test_text
                and "Launch-splash-dark" in ui_test_text
                and "--ui-testing-splash" in ((root / "App/ContentView.swift").read_text(encoding="utf-8")
                                               if (root / "App/ContentView.swift").is_file() else ""))
    audit.check("simulator fixtures cover Hub, Team Access, invite sheet and appearance studio",
                "--ui-testing-membership" in view_model
                and "--ui-testing-invite" in (root / "Features/Team/TeamTabView.swift").read_text(encoding="utf-8")
                and "--ui-testing-invite" in ui_test_text
                and "studio-preview" in (root / "Features/Team/AppearanceStudioView.swift").read_text(encoding="utf-8")
                and all(f'"{name}"' in ui_test_text for name in [
                    "Hub-dark", "Invite-teammate-dark", "Invite-ready-dark",
                    "Team-access-join-light", "Team-access-create-light", "Appearance-cobalt-light"]))

    onboarding_backend = (root / "Core/Auth/TeamOnboardingBackend.swift").read_text(encoding="utf-8") \
        if (root / "Core/Auth/TeamOnboardingBackend.swift").is_file() else ""
    audit.check("onboarding uses the injectable backend seam",
                "protocol TeamOnboardingBackend" in onboarding_backend
                and "struct FirestoreTeamOnboardingBackend" in onboarding_backend
                and "activeOnboarding()" in view_model
                and "installOnboardingForTesting" in view_model
                and "service.createWorkspace" in view_model
                and "service.joinWorkspace" in view_model)
    audit.check("invite links are preserved through sign-in",
                "func handleInviteLink" in view_model and "static func inviteCode(from url: URL)" in view_model
                and "enum PendingInvite" in view_model and "pendingInviteCode" in view_model
                and "ftcteamhub" in view_model)

    team_tab = (root / "Features/Team/TeamTabView.swift").read_text(encoding="utf-8") \
        if (root / "Features/Team/TeamTabView.swift").is_file() else ""
    audit.check("Hub keeps value-based Work and Pit navigation",
                "NavigationLink(value: HubArea.work)" in team_tab
                and "NavigationLink(value: HubArea.pit)" in team_tab
                and "NavigationLink { WorkTabView() }" not in team_tab
                and "NavigationLink { PitTabView() }" not in team_tab)

    design = (root / "Core/DesignSystem/DS.swift").read_text(encoding="utf-8") \
        if (root / "Core/DesignSystem/DS.swift").is_file() else ""
    launch_path = root / "App/WildCircuitsLaunchView.swift"
    launch_text = launch_path.read_text(encoding="utf-8") if launch_path.is_file() else ""
    content_path = root / "App/ContentView.swift"
    content_text = content_path.read_text(encoding="utf-8") if content_path.is_file() else ""
    audit.check("minimal vector HubMark replaces the old logo in app views",
                "struct HubMark: Shape" in design and "struct HubMarkView" in design
                and "[(14, 15), (20, 9), (20, 55), (14, 55)]" in design
                and not (root / "Resources/Assets.xcassets/TeamHubMark.imageset").exists()
                and all("TeamHubMark" not in path.read_text(encoding="utf-8")
                        for name in ["App", "Core", "Features", "Shared", "Previews"]
                        for path in (root / name).rglob("*.swift")))
    audit.check("splash is a full-bleed obsidian orb with no text",
                "struct FrostedOrbView" in launch_text and "RadialGradient" in launch_text
                and "LinearGradient" in launch_text and "Text(" not in launch_text
                and "HubMark" not in launch_text and "LaunchPalette.obsidian" in launch_text)
    audit.check("splash holds briefly then crossfades into the app and skips UI tests",
                "WildCircuitsLaunchView(animated:" in content_text and "dismissSplash" in content_text
                and "hasPrefix(\"--ui-testing\")" in content_text
                and "Restoring session" not in content_text
                and ".transition(.opacity)" in content_text)
    audit.check("alabaster/obsidian tokens and curated accents exist",
                all(token in design for token in ["0xF5F5F7", "0x07070A", "0x111114", "0xF26419", "0x2563EB"])
                and "case signal, cobalt, emerald, mono" in design
                and "else { return .mono }" in design
                and "struct HubSegmentedPill" in design and "struct HubCopyPill" in design)
    audit.check("primary and secondary actions show a disabled state",
                design.count("@Environment(\\.isEnabled)") >= 2
                and "isEnabled ? DS.Color.onAction : DS.Color.muted" in design
                and "isEnabled ? DS.Color.ink : DS.Color.muted" in design)
    audit.check("invite success uses the card as its only confirmation",
                "struct HubToast" not in design
                and "toast" not in team_tab.lower()
                and "Text(\"Invitation ready\")" in team_tab
                and "Invitation saved for" not in team_tab)
    audit.check("Google button uses the four-color vector G",
                "struct GoogleGlyph" in design and "struct GoogleGPiece" in design
                and "point(46.98, 24.55)" in design
                and all(token in design for token in ["0xEA4335", "0x4285F4", "0xFBBC05", "0x34A853"])
                and "GoogleGlyph()" in design and "GoogleButtonLabel" in design
                and "GoogleButtonLabel()" in (root / "Core/Auth/AuthenticationView.swift").read_text(encoding="utf-8")
                and "GoogleButtonLabel()" in (root / "Core/Auth/DeleteAccountView.swift").read_text(encoding="utf-8"))
    studio_path = root / "Features/Team/AppearanceStudioView.swift"
    studio = studio_path.read_text(encoding="utf-8") if studio_path.is_file() else ""
    audit.check("personalization studio persists surface, accent and clock",
                "@AppStorage(\"appearance\")" in studio and "@AppStorage(\"accentChoice\")" in studio
                and "@AppStorage(\"clock24Hour\")" in studio and "StudioPreview" in studio
                and "AppearanceStudioView()" in (root / "Features/Team/TeamTabView.swift").read_text(encoding="utf-8"))
    assert ui_test_text, "UI test source missing"
    audit.check("Team Access and Appearance studio use separate UI tests",
                "func testTeamAccessJoinAndCreate()" in ui_test_text
                and "func testAppearanceStudio()" in ui_test_text
                and "testTeamAccessAndAppearanceStudio" not in ui_test_text
                and "tabBars.firstMatch" in ui_test_text
                and "floatingTabBarClearance()" in studio)
    audit.check("Appearance studio test drags and asserts the Clock control clears the tab bar",
                "thenDragTo" in ui_test_text
                and "clock.frame.maxY <= bar.frame.minY" in ui_test_text
                and "if bar.exists" not in ui_test_text
                and "XCTAssertTrue(bar.exists" in ui_test_text
                and 'studio.buttons["24-hour"]' in ui_test_text)
    ui_sources = "\n".join(path.read_text(encoding="utf-8")
                           for name in ["App", "Core", "Features", "Shared"]
                           for path in (root / name).rglob("*.swift")
                           if path.name != "WildCircuitsLaunchView.swift")
    audit.check("gradients and glows live only in the launch screen",
                all(token not in ui_sources for token in
                    ["LinearGradient", "RadialGradient", "AngularGradient", "sparkles",
                     ".blur(", ".shadow(", "Color.purple", "Color.cyan"]))
    today_path = root / "Features/Today/TodayTabView.swift"
    workspace_path = root / "Features/Competition/CompetitionWorkspace.swift"
    competition_path = root / "Features/Competition/CompetitionTabView.swift"
    today_text = today_path.read_text(encoding="utf-8") if today_path.is_file() else ""
    workspace_text = workspace_path.read_text(encoding="utf-8") if workspace_path.is_file() else ""
    competition_text = competition_path.read_text(encoding="utf-8") if competition_path.is_file() else ""
    audit.check("Home pull-to-refresh re-fetches events and detail",
                ".refreshable { await competition.refreshAll() }" in today_text
                and ".refreshable { await workspace.refreshAll() }" in competition_text
                and "func refreshAll() async" in workspace_text
                and "await loadEvents(refresh: true)" in workspace_text
                and "await loadSelected(refresh: true)" in workspace_text
                and "await refreshAll()" in workspace_text)
    audit.check("Home next-match card has a loading skeleton and an error Retry",
                ".redacted(reason: .placeholder)" in today_text
                and "competition.eventError" in today_text
                and 'DataNotice(title: "Schedule unavailable"' in today_text
                and "Task { await competition.refreshAll() }" in today_text)
    if info_path.is_file():
        info_for_links = plistlib.loads(info_path.read_bytes())
        schemes = [scheme for entry in info_for_links.get("CFBundleURLTypes", [])
                   if isinstance(entry, dict) for scheme in entry.get("CFBundleURLSchemes", [])]
        audit.check("ftcteamhub invite URL scheme registered", "ftcteamhub" in schemes, ", ".join(schemes))
    else:
        audit.check("ftcteamhub invite URL scheme registered", False, "Info.plist missing")

    for relative in [
        "docs/release-report.md", "docs/implementation-checklist.md", "docs/known-limitations.md",
        "docs/release.md", "docs/signed-build.md", "docs/design-system.md", "docs/schema.md", "docs/architecture.md",
        "docs/data-provenance.md", "docs/migration.md", "docs/assistant.md", "docs/account-lifecycle.md",
        "docs/operations.md", "docs/source-inventory.md", "docs/screenshots/README.md",
        "docs/app-store/screenshots/README.md", "release/README.md", "release/SHA256SUMS.txt",
    ]:
        audit.check(f"release documentation {relative}", (root / relative).is_file())

    shots = sorted((root / "docs/screenshots").glob("*.png"))
    audit.check("24 CI screenshots present", len(shots) == 24, f"{len(shots)} PNG files")
    audit.check("launch splash capture is present",
                (root / "docs/screenshots/launch-splash-dark.png").is_file())

    app_store_names = [
        "01-home-dark", "02-match-day-brief-dark", "03-hub-dark", "04-invite-ready-dark",
        "05-team-chat-dark", "06-scouting-light", "07-work-tasks-light", "08-team-access-light",
        "09-sign-in-legal-light", "10-settings-about-light",
    ]
    app_store_sizes = {
        "iphone": {(1320, 2868), (1290, 2796), (1260, 2736)},
        "iphone-medium": {(1206, 2622), (1179, 2556)},
        "ipad": {(2064, 2752), (2048, 2732)},
    }
    app_store_ok = True
    app_store_details = []
    for folder, accepted_sizes in app_store_sizes.items():
        files = sorted((root / "docs/app-store/screenshots" / folder).glob("*.png"))
        names = [item.name for item in files]
        sizes = [png_dimensions(item) for item in files]
        good = names == [name + ".png" for name in app_store_names] and all(
            size in accepted_sizes for size in sizes)
        app_store_ok = app_store_ok and good
        app_store_details.append(f"{folder}: {len(files)} PNG" + ("" if good else " (bad names or size)"))
    audit.check("App Store screenshots present for large iPhone, medium iPhone and 13-inch iPad",
                app_store_ok, "; ".join(app_store_details))

    restore = (root / "firebase/restore-workspace.mjs").read_text(encoding="utf-8") \
        if (root / "firebase/restore-workspace.mjs").is_file() else ""
    audit.check("workspace restore accepts operations records",
                all(f"'{kind}'" in restore for kind in ["budget", "financeEntry", "purchase", "bomLine", "meeting"]))

    if manifest.is_file():
        expected = [line.strip() for line in manifest.read_text(encoding="utf-8").splitlines() if line.strip()]
        actual = manifest_hashes(root)
        audit.check("app target matches the source integrity manifest", expected == actual,
                    f"{len(actual)} files hashed")
        if expected != actual:
            missing = sorted(set(expected) - set(actual))
            added = sorted(set(actual) - set(expected))
            if missing:
                print("  missing or changed: " + ", ".join(item.split("  ", 1)[-1] for item in missing[:8]))
            if added:
                print("  new or changed: " + ", ".join(item.split("  ", 1)[-1] for item in added[:8]))
    else:
        audit.warn("source integrity manifest not present", str(manifest))

    head = git_value(root, "rev-parse", "HEAD")
    if head:
        commit_file = root / "release/commit.txt"
        if commit_file.is_file():
            artifact_commit = commit_file.read_text(encoding="utf-8").strip()
            audit.check("artifact commit.txt records the 1.5 release commit",
                        artifact_commit == args.expected_commit, artifact_commit)
        else:
            audit.warn("release/commit.txt missing", "cannot cross-check the artifact commit")
        if head.startswith(args.expected_commit[:12]):
            audit.check("git HEAD is the release commit", True, head)
        else:
            audit.check("git history contains the 1.5 release commit",
                        git_is_ancestor(root, args.expected_commit, head),
                        f"HEAD {head[:12]}")
        status = git_value(root, "status", "--porcelain")
        if status:
            audit.warn("working tree contains packaging changes",
                       f"{len(status.splitlines())} entries; app-target drift is checked by the manifest")
    else:
        audit.warn("git metadata unavailable", "cannot verify HEAD; manifest still applies")

    return audit.report()


if __name__ == "__main__":
    sys.exit(main())
