#!/usr/bin/env python3
"""Validate the repository and keep the Claude Code plugin copy in sync.

Usage:
    python scripts/check.py          # validate only; exit 1 on any problem
    python scripts/check.py --sync   # refresh the plugin copy, then validate

The canonical skills live in skills/. The Claude Code plugin ships a
generated copy in plugins/arabic-content-master/skills/,
because a git-hosted plugin can only use files inside its own directory.
Edit the canonical skills only, then run --sync. Python 3.8+, stdlib only.
"""
import filecmp
import json
import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
NAME = "arabic-content-master"
SKILLS = ROOT / "skills"
PLUGIN = ROOT / "plugins" / NAME
PLUGIN_SKILLS = PLUGIN / "skills"
SPEC_KEYS = {"name", "description", "license", "compatibility", "metadata", "allowed-tools"}
LINK = re.compile(r"\]\(([^)\s]+)\)")

problems = []


def fail(msg):
    problems.append(msg)


def frontmatter(text):
    """Parse the small YAML subset used in SKILL.md (scalars, folded blocks, one-level maps)."""
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        raise ValueError("SKILL.md must start with a '---' frontmatter line")
    end = lines.index("---", 1)
    data, key, block = {}, None, None
    for line in lines[1:end]:
        if line.startswith((" ", "\t")) and key:
            if block is not None:
                block.append(line.strip())
            else:
                k, _, v = line.strip().partition(":")
                data[key][k.strip()] = v.strip().strip('"')
            continue
        key, _, value = line.partition(":")
        key, value = key.strip(), value.strip()
        if value in (">", ">-", "|", "|-"):
            block = []
            data[key] = block
        elif value == "":
            block = None
            data[key] = {}
        else:
            block = None
            data[key] = value.strip('"')
    for k, v in data.items():
        if isinstance(v, list):
            data[k] = " ".join(v)
    return data, lines[end + 1:]


def check_skill(skill_dir):
    entrypoint = skill_dir / "SKILL.md"
    label = entrypoint.relative_to(ROOT)
    if not entrypoint.is_file():
        return fail(f"{label}: missing skill entrypoint")
    text = entrypoint.read_text(encoding="utf-8")
    try:
        meta, body = frontmatter(text)
    except ValueError as e:
        return fail(f"{label}: {e}")
    for key in set(meta) - SPEC_KEYS:
        fail(f"{label}: frontmatter key '{key}' is not in the Agent Skills spec")
    name = meta.get("name", "")
    if not (re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", name) and len(name) <= 64):
        fail(f"{label}: invalid name '{name}'")
    if name != skill_dir.name:
        fail(f"{label}: name '{name}' does not match directory '{skill_dir.name}'")
    desc = meta.get("description", "")
    if not 1 <= len(desc) <= 1024:
        fail(f"{label}: description length {len(desc)} is outside 1-1024")
    if len(body) >= 500:
        fail(f"{label}: body has {len(body)} lines; the spec recommends under 500")
    for md in skill_dir.rglob("*.md"):
        for target in LINK.findall(md.read_text(encoding="utf-8")):
            if re.match(r"[a-z]+:|#", target):
                continue
            path = (md.parent / target.split("#")[0]).resolve()
            if not path.exists():
                fail(f"{md.relative_to(ROOT)}: broken link '{target}'")
            elif skill_dir.resolve() not in path.parents and path != skill_dir.resolve():
                fail(f"{md.relative_to(ROOT)}: link '{target}' leaves the skill folder")
    return meta


def check_manifests():
    market = json.loads((ROOT / ".claude-plugin" / "marketplace.json").read_text(encoding="utf-8"))
    plugin = json.loads((PLUGIN / ".claude-plugin" / "plugin.json").read_text(encoding="utf-8"))
    if market.get("name") != NAME or not market.get("owner", {}).get("name"):
        fail("marketplace.json: name or owner.name is wrong")
    entries = {p.get("name"): p for p in market.get("plugins", [])}
    entry = entries.get(NAME)
    if not entry:
        return fail(f"marketplace.json: no plugin entry named '{NAME}'")
    source = entry.get("source", "")
    if not source.startswith("./") or ".." in source or (ROOT / source).resolve() != PLUGIN.resolve():
        fail(f"marketplace.json: source '{source}' must be ./plugins/{NAME}")
    if plugin.get("name") != NAME:
        fail("plugin.json: name is wrong")
    if entry.get("version") != plugin.get("version"):
        fail("marketplace.json and plugin.json versions differ")


def same_tree(a, b):
    cmp = filecmp.dircmp(a, b)
    if cmp.left_only or cmp.right_only or cmp.funny_files:
        return False
    _, mismatch, errors = filecmp.cmpfiles(a, b, cmp.common_files, shallow=False)
    return not mismatch and not errors and all(same_tree(a / d, b / d) for d in cmp.common_dirs)


def main():
    if not (SKILLS / NAME).is_dir():
        fail(f"skills/{NAME}: missing default skill")
    if SKILLS.is_dir():
        for skill_dir in sorted(SKILLS.iterdir()):
            if skill_dir.is_dir():
                check_skill(skill_dir)
    check_manifests()
    if "--sync" in sys.argv and not problems:
        if PLUGIN_SKILLS.exists():
            shutil.rmtree(PLUGIN_SKILLS)
        shutil.copytree(SKILLS, PLUGIN_SKILLS)
        print(f"Synced {SKILLS.relative_to(ROOT)} -> {PLUGIN_SKILLS.relative_to(ROOT)}")
    if SKILLS.is_dir() and (not PLUGIN_SKILLS.is_dir() or not same_tree(SKILLS, PLUGIN_SKILLS)):
        fail(f"{PLUGIN_SKILLS.relative_to(ROOT)} is out of date; run: python scripts/check.py --sync")
    for p in problems:
        print(f"FAIL  {p}")
    print("OK" if not problems else f"{len(problems)} problem(s)")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
