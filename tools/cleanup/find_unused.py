"""Finds anything in Papo that nothing uses («امسح اللي مش مستخدم», ADR-0017).

Run from the project root:   python tools/cleanup/find_unused.py
Exit code 1 when something is found, so CI and the monthly check fail on it.
It never deletes: the list goes to the owner, and deletions are logged in
papo-brain/AUDIT.md under «المسح».

Checks:
  1. Dart files in app/lib that no file imports (main.dart is the entrypoint).
  2. app/assets files that no Dart file or pubspec names.
  3. pubspec dependencies that no Dart file imports.
  4. backend dependencies that no TS file imports.
  5. Scripts in tools/ and app/tool/ that no README, rule, ADR, CLAUDE.md,
     cdk.json, package.json or other script mentions (one-off scripts whose
     job is done).
  6. Junk: *.log, *.zip, __pycache__, .DS_Store, empty folders.
Exempt (the rule's list): papo-brain/decisions, papo-brain/rules,
research_notes, reports, replica, lockfiles, platform folders, generated
files with a checked generator, node_modules, build outputs, and the other
projects under tools/ (rive, rive-mcp, rive-rs-cli, co-rive).
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
APP = ROOT / "app"
BACKEND = ROOT / "backend"

OTHER_PROJECTS = {"rive", "rive-mcp", "rive-rs-cli", "co-rive"}
SKIP_DIRS = {
    "node_modules", ".dart_tool", "build", "cdk.out", ".git", ".idea",
    "Pods", ".gradle", ".kotlin", ".symlinks", "ephemeral",
}
EXEMPT_TOP = {"research_notes", "reports", "replica", ".claude"}


def walk(base: Path):
    for p in base.rglob("*"):
        parts = set(p.relative_to(ROOT).parts)
        if parts & SKIP_DIRS:
            continue
        rel = p.relative_to(ROOT).parts
        if rel and rel[0] in EXEMPT_TOP:
            continue
        if len(rel) > 1 and rel[0] == "tools" and rel[1] in OTHER_PROJECTS:
            continue
        yield p


def text_of(paths) -> str:
    out = []
    for p in paths:
        try:
            out.append(p.read_text(encoding="utf-8"))
        except (UnicodeDecodeError, OSError):
            pass
    return "\n".join(out)


def main() -> int:
    found: list[str] = []
    dart = [p for p in (APP / "lib").rglob("*.dart")] + list((APP / "test").rglob("*.dart")) + list((APP / "testing").rglob("*.dart"))
    dart_text = text_of(dart)

    # 1. unimported Dart files
    for p in (APP / "lib").rglob("*.dart"):
        rel = p.relative_to(APP / "lib").as_posix()
        if rel == "main.dart" or rel.startswith("l10n/gen/") or p.name.endswith(".g.dart"):
            continue
        if f"package:papo/{rel}" not in dart_text and f"part '{p.name}'" not in dart_text:
            found.append(f"dart file nobody imports: app/lib/{rel}")

    # 2. unreferenced assets (icons/svga/fonts are checked by their own generators and tests)
    pubspec = (APP / "pubspec.yaml").read_text(encoding="utf-8")
    for p in (APP / "assets").rglob("*"):
        if not p.is_file() or p.parent.name in {"icons", "svga", "fonts"}:
            continue
        rel = p.relative_to(APP).as_posix()
        if p.name not in dart_text and rel not in pubspec and p.stem not in dart_text:
            found.append(f"asset nobody loads: app/{rel}")

    # 3. Dart packages without an import
    deps_block = pubspec.split("dev_dependencies:")[0].split("dependencies:", 1)[1]
    for dep in re.findall(r"^  ([a-z_0-9]+):", deps_block, re.M):
        if dep in {"flutter", "flutter_localizations"}:
            continue
        if f"package:{dep}/" not in dart_text:
            found.append(f"package nobody imports: {dep} (app/pubspec.yaml)")

    # 4. backend packages without an import
    pkg = json.loads((BACKEND / "package.json").read_text(encoding="utf-8"))
    ts_text = text_of([p for d in ("src", "lib", "bin", "test") for p in (BACKEND / d).rglob("*.ts")])
    ts_text += (BACKEND / "cdk.json").read_text(encoding="utf-8") + json.dumps(pkg.get("scripts", {}))
    for dep in pkg.get("dependencies", {}):
        if f"'{dep}" not in ts_text and f'"{dep}' not in ts_text:
            found.append(f"package nobody imports: {dep} (backend/package.json)")

    # 5. scripts nobody mentions
    docs = [ROOT / "CLAUDE.md", APP / "README.md", BACKEND / "cdk.json", BACKEND / "package.json"]
    docs += list((ROOT / "papo-brain").rglob("*.md"))
    scripts = [p for base in (ROOT / "tools", APP / "tool") for p in walk(base) if p.suffix in {".py", ".dart", ".sh", ".ps1", ".js"}]
    corpus = text_of(docs + scripts + dart)
    for s in scripts:
        rel = s.relative_to(ROOT).as_posix()
        mentions = corpus.count(s.name) - s.read_text(encoding="utf-8", errors="ignore").count(s.name)
        if mentions <= 0:
            found.append(f"script nobody mentions (one-off, job done?): {rel}")

    # 6. junk and empty folders
    for p in walk(ROOT):
        if p.is_file() and (p.suffix in {".log", ".zip"} or p.name == ".DS_Store"):
            found.append(f"junk file: {p.relative_to(ROOT).as_posix()}")
        if p.is_dir() and p.name == "__pycache__":
            found.append(f"python cache: {p.relative_to(ROOT).as_posix()}")
        elif p.is_dir() and not any(p.iterdir()):
            found.append(f"empty folder: {p.relative_to(ROOT).as_posix()}")

    if found:
        print("Unused things («امسح اللي مش مستخدم»):")
        for f in sorted(set(found)):
            print("  -", f)
        return 1
    print("clean: nothing unused found")
    return 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    raise SystemExit(main())
