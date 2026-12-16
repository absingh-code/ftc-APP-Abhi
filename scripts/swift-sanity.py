#!/usr/bin/env python3
"""Lightweight Swift source sanity checks for hosts without Xcode.

This is not a compiler. It catches the mistakes a text editor cannot see on a
Windows checkout: unbalanced delimiters, duplicate top-level type names, a
SwiftData model that was never added to the workspace schema, and a view that
lost its body. It is intentionally dependency-free and fast enough for CI.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOTS = ["App", "Core", "Features", "Shared", "Previews"]
PAIRS = {"{": "}", "(": ")", "[": "]"}
CLOSERS = {value: key for key, value in PAIRS.items()}


def strip_literals(text: str) -> str:
    """Replace comments and string literals with spaces, preserving newlines."""
    out: list[str] = []
    i = 0
    depth = 0
    n = len(text)
    while i < n:
        char = text[i]
        nxt = text[i + 1] if i + 1 < n else ""
        if depth == 0 and char == "/" and nxt == "/":
            while i < n and text[i] != "\n":
                out.append(" ")
                i += 1
            continue
        if depth == 0 and char == "/" and nxt == "*":
            out.append("  ")
            i += 2
            while i < n - 1 and not (text[i] == "*" and text[i + 1] == "/"):
                out.append("\n" if text[i] == "\n" else " ")
                i += 1
            out.append("  ")
            i += 2
            continue
        if char == '"':
            if text[i:i + 3] == '"""':
                out.append("   ")
                i += 3
                while i < n - 2 and text[i:i + 3] != '"""':
                    out.append("\n" if text[i] == "\n" else " ")
                    i += 1
                out.append("   ")
                i += 3
                continue
            out.append(" ")
            i += 1
            while i < n:
                if text[i] == "\\":
                    out.append(" ")
                    i += 1
                    if i < n:
                        out.append(" ")
                        i += 1
                    continue
                if text[i] == '"':
                    out.append(" ")
                    i += 1
                    break
                out.append("\n" if text[i] == "\n" else " ")
                i += 1
            continue
        out.append(char)
        i += 1
    return "".join(out)


def delimiter_errors(path: Path, text: str) -> list[str]:
    stack: list[tuple[str, int]] = []
    errors: list[str] = []
    for line_no, line in enumerate(text.splitlines(), 1):
        for char in line:
            if char in PAIRS:
                stack.append((char, line_no))
            elif char in CLOSERS:
                if not stack:
                    errors.append(f"{path}:{line_no}: unmatched {char!r}")
                elif stack[-1][0] != CLOSERS[char]:
                    opener, opened = stack[-1]
                    errors.append(f"{path}:{line_no}: {char!r} closes {opener!r} opened on line {opened}")
                    stack.pop()
                else:
                    stack.pop()
        if len(errors) > 12:
            return errors
    for opener, line_no in stack[-8:]:
        errors.append(f"{path}:{line_no}: unclosed {opener!r}")
    return errors


def main() -> int:
    root = Path(__file__).resolve().parents[1]
    files = sorted(path for name in ROOTS for path in (root / name).rglob("*.swift"))
    if not files:
        print("FAIL: no Swift files found")
        return 1

    errors: list[str] = []
    types: dict[str, str] = {}
    models: list[tuple[str, Path]] = []
    view_names: set[str] = set()
    type_pattern = re.compile(r"^(?:@\w+\s+)?(?:public |internal |private |fileprivate )?(?:final )?"
                              r"(?:class|struct|enum|actor|protocol)\s+([A-Za-z_][A-Za-z0-9_]*)", re.M)
    model_pattern = re.compile(r"@Model\s+(?:final\s+)?class\s+([A-Za-z_][A-Za-z0-9_]*)")
    view_pattern = re.compile(r"^(?:struct|final class)\s+([A-Za-z_][A-Za-z0-9_]*View)\b", re.M)
    body_pattern = re.compile(r"\bvar\s+body\s*:\s*some\s+View")

    for path in files:
        relative = path.relative_to(root)
        raw = path.read_text(encoding="utf-8", errors="replace")
        clean = strip_literals(raw)
        errors.extend(delimiter_errors(relative, clean))
        for name in type_pattern.findall(raw):
            if name in types and types[name] != str(relative):
                errors.append(f"duplicate top-level type {name}: {types[name]} and {relative}")
            else:
                types[name] = str(relative)
        models.extend((name, relative) for name in model_pattern.findall(raw))
        view_names.update(view_pattern.findall(raw))
        for name in view_pattern.findall(raw):
            # A view can put body in an extension, so only flag the file when no
            # body exists anywhere under that name.
            if not body_pattern.search(raw) and f"extension {name}" not in raw:
                errors.append(f"{relative}: view {name} has no `var body: some View` in its file")

    store = (root / "Core/Data/WorkspaceStore.swift").read_text(encoding="utf-8")
    current_block = store.split("static let current", 1)[-1]
    for name, relative in models:
        if f"{name}.self" not in current_block and name != "AppUser":
            # AppUser is checked separately below because it appears in legacy too.
            errors.append(f"{relative}: SwiftData model {name} is not in WorkspaceStore.current")
    if "AppUser.self" not in current_block:
        errors.append("WorkspaceStore.current is missing AppUser")

    kind_file = (root / "Core/Data/SharedRecord.swift").read_text(encoding="utf-8")
    kind_match = re.search(r"enum SharedRecordKind: String, Codable \{(.*?)\n\}", kind_file, re.S)
    if kind_match:
        cases = set()
        for statement in re.findall(r"case\s+([^\n]+)", kind_match.group(1)):
            for item in statement.split(","):
                name = item.strip().split("=")[0].strip()
                if re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", name):
                    cases.add(name)
        for required in ["budget", "financeEntry", "purchase", "bomLine", "meeting"]:
            if required not in cases:
                errors.append(f"SharedRecordKind is missing {required}")
        title_match = re.search(r"extension SharedRecordKind \{(.*)\n\}", kind_file, re.S)
        if title_match:
            for case in cases:
                if f"case .{case}:" not in title_match.group(1):
                    errors.append(f"SharedRecordKind.title is missing {case}")

    rules = (root / "firebase/firestore.rules").read_text(encoding="utf-8")
    kind_rule = re.search(r"function recordKind\(kind\) \{(.*?)\n    \}", rules, re.S)
    if kind_rule:
        for required in ["'budget'", "'financeEntry'", "'purchase'", "'bomLine'", "'meeting'"]:
            if required not in kind_rule.group(1):
                errors.append(f"Firestore recordKind is missing {required}")

    print(f"Checked {len(files)} Swift files, {len(types)} top-level types, {len(models)} SwiftData models, {len(view_names)} views.")
    if errors:
        print(f"FAIL: {len(errors)} issue(s)")
        for error in errors:
            print(" - " + error)
        return 1
    print("PASS: delimiters balanced, no duplicate types, all models in schema, all new record kinds wired.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
