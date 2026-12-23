#!/usr/bin/env python3
"""Validate cs-thesis-word-kit manifests, skills, scripts, and internal references."""
from __future__ import annotations

import json
import py_compile
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def check_manifests() -> list[str]:
    errors: list[str] = []
    manifest_paths = [
        ROOT / "plugin.json",
        ROOT / ".claude-plugin/plugin.json",
        ROOT / ".claude-plugin/marketplace.json",
        ROOT / ".codex-plugin/plugin.json",
        ROOT / "UPSTREAM_LOCK.json",
    ]
    parsed = {}
    for mp in manifest_paths:
        if not mp.is_file():
            errors.append(f"Missing manifest: {mp.relative_to(ROOT)}")
            continue
        try:
            parsed[mp.relative_to(ROOT).as_posix()] = json.loads(mp.read_text(encoding="utf-8"))
        except json.JSONDecodeError as exc:
            errors.append(f"Invalid JSON in {mp.relative_to(ROOT)}: {exc}")

    # Check Claude Code plugin skill paths all exist
    cc = parsed.get(".claude-plugin/plugin.json", {})
    for rel in cc.get("skills", []):
        sdir = (ROOT / rel).resolve()
        if not (sdir / "SKILL.md").is_file():
            errors.append(f"Claude manifest skill missing SKILL.md: {rel}")

    # Check Codex plugin skills root exists
    cx = parsed.get(".codex-plugin/plugin.json", {})
    cx_skills = cx.get("skills", "")
    if not cx_skills or not (ROOT / cx_skills).is_dir():
        errors.append(f"Codex manifest skills directory missing: {cx_skills}")

    # Check Antigravity rules/AGENTS.md exists
    if not (ROOT / "rules/AGENTS.md").is_file():
        errors.append("Missing Antigravity plugin rule: rules/AGENTS.md")

    return errors


def check_skills() -> tuple[list[str], list[str]]:
    errors: list[str] = []
    seen_names: dict[str, str] = {}
    skill_dirs = sorted(p for p in (ROOT / "skills").iterdir() if p.is_dir())
    if len(skill_dirs) != 8:
        errors.append(f"Expected 8 bundled skills, found {len(skill_dirs)}")

    for sdir in skill_dirs:
        sfile = sdir / "SKILL.md"
        if not sfile.is_file():
            errors.append(f"Missing SKILL.md in skills/{sdir.name}")
            continue
        txt = sfile.read_text(encoding="utf-8")
        m = re.match(r"^---\n(.*?)\n---\n", txt, re.S)
        if not m:
            errors.append(f"Missing YAML frontmatter in skills/{sdir.name}/SKILL.md")
            continue
        fm = m.group(1)
        nm = re.search(r"^name:\s*['\"]?([a-z0-9-]+)['\"]?\s*$", fm, re.M)
        if not nm:
            errors.append(f"Missing/invalid lowercase-hyphenated name in skills/{sdir.name}/SKILL.md")
            continue
        sname = nm.group(1)
        if sname != sdir.name:
            errors.append(f"Skill name mismatch: dir={sdir.name} vs frontmatter name={sname}")
        if sname in seen_names:
            errors.append(f"Duplicate skill name {sname} in {seen_names[sname]} and {sdir.name}")
        seen_names[sname] = sdir.name
        if not re.search(r"^description:\s*\S", fm, re.M):
            errors.append(f"Missing description in skills/{sdir.name}/SKILL.md")

    return errors, sorted(seen_names.keys())


def check_reviewer_refs() -> list[str]:
    errors: list[str] = []
    rev_dir = ROOT / "skills/academic-paper-reviewer"
    sc_refs, sh_refs = set(), set()
    for md in rev_dir.rglob("*.md"):
        txt = md.read_text(encoding="utf-8", errors="ignore")
        sc_refs.update(re.findall(r"scripts/[A-Za-z0-9_./-]+\.(?:py|sh|json)", txt))
        sh_refs.update(re.findall(r"shared/[A-Za-z0-9_./-]+\.md", txt))

    for ref in sorted(sc_refs):
        if not (ROOT / ref).is_file():
            errors.append(f"Missing referenced reviewer script: {ref}")
    for ref in sorted(sh_refs):
        if not (ROOT / ref).is_file():
            errors.append(f"Missing referenced shared protocol: {ref}")
    return errors


def check_python_syntax() -> tuple[list[str], int]:
    errors: list[str] = []
    count = 0
    for pyf in sorted(ROOT.rglob("*.py")):
        count += 1
        try:
            py_compile.compile(str(pyf), doraise=True)
        except py_compile.PyCompileError as exc:
            errors.append(f"Python syntax error in {pyf.relative_to(ROOT)}: {exc}")
    return errors, count


def main() -> int:
    all_errors: list[str] = []
    all_errors.extend(check_manifests())
    sk_errs, skills = check_skills()
    all_errors.extend(sk_errs)
    all_errors.extend(check_reviewer_refs())
    py_errs, py_count = check_python_syntax()
    all_errors.extend(py_errs)

    if all_errors:
        print("[FAIL] Plugin verification failed:")
        for e in all_errors:
            print("  -", e)
        return 1

    print(f"[PASS] cs-thesis-word-kit verified cleanly!")
    print(f"  - Manifests: plugin.json (Antigravity), .claude-plugin/{{plugin,marketplace}}.json, .codex-plugin/plugin.json")
    print(f"  - Skills ({len(skills)}): {', '.join(skills)}")
    print(f"  - Python scripts syntax-checked: {py_count} (0 errors)")
    print(f"  - All reviewer scripts/ & shared/ references verified present.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
