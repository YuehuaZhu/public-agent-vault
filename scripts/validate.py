#!/usr/bin/env python3
"""Validate public-agent-vault skills, routers, JSON manifests, and secret hygiene."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

SECRET_PATTERNS = [
    ("OpenAI/API key", re.compile(r"\bsk-[A-Za-z0-9_-]{24,}\b")),
    ("GitHub PAT", re.compile(r"\bgh[pousr]_[A-Za-z0-9]{24,}\b")),
    ("Private Key", re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----")),
    ("Personal macOS path", re.compile(r"/Users/zhuyuehua(?:/|\b)")),
]

IGNORE_SCAN_PARTS = {".git", "node_modules", "__pycache__"}


def parse_frontmatter(path: Path) -> tuple[dict, str]:
    txt = path.read_text(encoding="utf-8", errors="ignore")
    if not txt.startswith("---"):
        raise ValueError("missing YAML frontmatter opening ---")
    parts = txt.split("---", 2)
    if len(parts) < 3:
        raise ValueError("unclosed YAML frontmatter")
    try:
        import yaml  # type: ignore

        meta = yaml.safe_load(parts[1])
    except ModuleNotFoundError:
        # Minimal fallback parser when PyYAML is not installed (e.g. bare CI)
        meta = {}
        for line in parts[1].splitlines():
            m = re.match(r"^([a-zA-Z0-9_-]+):\s*(.*)$", line)
            if m:
                meta[m.group(1)] = m.group(2).strip()
    if not isinstance(meta, dict):
        raise ValueError("frontmatter is not a YAML mapping")
    if not meta.get("name") or not meta.get("description"):
        raise ValueError("frontmatter missing required name or description")
    return meta, parts[2]


def main() -> int:
    errors: list[str] = []

    # 1. Required top-level files
    for rel in [
        "README.md",
        "PLAN.md",
        "agents.toml",
        "instructions/AGENTS.md",
        "instructions/personal.example.md",
        "cli/tools.json",
        "mcp/servers.example.json",
        ".claude-plugin/marketplace.json",
    ]:
        if not (ROOT / rel).exists():
            errors.append(f"Missing required file: {rel}")

    # 2. JSON syntax validation
    for rel in ["cli/tools.json", "mcp/servers.example.json", ".claude-plugin/marketplace.json"]:
        p = ROOT / rel
        if p.exists():
            try:
                json.loads(p.read_text(encoding="utf-8"))
            except Exception as exc:
                errors.append(f"Invalid JSON in {rel}: {exc}")

    # 3. Validate all SKILL.md files under skills/ and domains/
    skill_files = sorted(
        list((ROOT / "skills").rglob("SKILL.md"))
        + (list((ROOT / "domains").rglob("SKILL.md")) if (ROOT / "domains").exists() else [])
    )
    if not skill_files:
        errors.append("No SKILL.md files found under skills/")

    for md in skill_files:
        try:
            parse_frontmatter(md)
        except Exception as exc:
            errors.append(f"Invalid SKILL.md ({md.relative_to(ROOT)}): {exc}")

    # 4. Validate router MECE coverage & zero broken relative links
    for router_name, sub_prefix in [("lark-router", "lark-"), ("wecom-router", "wecomcli-")]:
        rdir = ROOT / "skills" / router_name
        rmd = rdir / "SKILL.md"
        if not rmd.exists():
            errors.append(f"Missing router: skills/{router_name}/SKILL.md")
            continue
        body = rmd.read_text(encoding="utf-8")
        linked = set(re.findall(r"\]\(([^)]+\.md)\)", body))
        for target in sorted(linked):
            if not (rdir / target).exists():
                errors.append(f"Broken link in {router_name}/SKILL.md -> {target}")
        subdirs = sorted(
            p.name for p in rdir.iterdir() if p.is_dir() and p.name.startswith(sub_prefix) and (p / "SKILL.md").exists()
        )
        for sub in subdirs:
            expected = f"{sub}/SKILL.md"
            if expected not in linked:
                errors.append(f"Unindexed module in {router_name}/SKILL.md: {expected}")

    # 5. Secret & personal path hygiene scan (skip validate.py itself)
    self_path = Path(__file__).resolve()
    for p in ROOT.rglob("*"):
        if not p.is_file() or p.resolve() == self_path:
            continue
        if any(part in IGNORE_SCAN_PARTS for part in p.parts):
            continue
        if p.suffix.lower() in {".png", ".jpg", ".jpeg", ".gif", ".webp", ".ico", ".zip", ".woff2"}:
            continue
        try:
            txt = p.read_text(encoding="utf-8")
        except Exception:
            continue
        for label, pat in SECRET_PATTERNS:
            if pat.search(txt):
                errors.append(f"Hygiene alert [{label}] in {p.relative_to(ROOT)}")

    if errors:
        print("VALIDATION FAILED:")
        for e in errors:
            print(f"  - {e}")
        return 1

    print(f"VALIDATION OK: {len(skill_files)} SKILL.md files, routers MECE verified, 0 hygiene issues.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
