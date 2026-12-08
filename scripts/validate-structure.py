#!/usr/bin/env python3
"""Check the team-skills repo structure.

Checks:
- .claude-plugin/marketplace.json parses and has name, owner, plugins[] with name and source
- each relative plugin source exists and its .claude-plugin/plugin.json parses, with a name
  that matches the marketplace entry name
- every skill folder under a plugin has SKILL.md with YAML frontmatter containing name and
  description, and the frontmatter name matches the folder name
- if .cursor-plugin/marketplace.json exists (Cursor team marketplace), it parses and has name,
  owner.name, and plugins[] with name and source; each source exists and its
  .cursor-plugin/plugin.json parses with a name matching the marketplace entry; a plugin
  listed in both marketplaces has the same version in both plugin manifests
- no CRLF line endings, no UTF-8 BOM, no em dashes in text files

Standard library only. Run from anywhere: python3 scripts/validate-structure.py
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
errors = []


def err(msg):
    errors.append(msg)


def load_json(path):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except FileNotFoundError:
        err(f"missing file: {path.relative_to(ROOT)}")
    except json.JSONDecodeError as e:
        err(f"invalid JSON in {path.relative_to(ROOT)}: {e}")
    return None


def frontmatter(text):
    lines = text.split("\n")
    if not lines or lines[0].strip() != "---":
        return None
    for i in range(1, len(lines)):
        if lines[i].strip() == "---":
            fields = {}
            for line in lines[1:i]:
                if ":" in line and not line.startswith((" ", "\t", "-")):
                    key, value = line.split(":", 1)
                    fields[key.strip()] = value.strip().strip('"').strip("'")
            return fields
    return None


def check_marketplace():
    mk = load_json(ROOT / ".claude-plugin" / "marketplace.json")
    if mk is None:
        return []
    for key in ("name", "owner", "plugins"):
        if key not in mk:
            err(f"marketplace.json: missing required field '{key}'")
    if isinstance(mk.get("owner"), dict) and "name" not in mk["owner"]:
        err("marketplace.json: owner.name is required")
    plugin_dirs = []
    for i, entry in enumerate(mk.get("plugins") or []):
        for key in ("name", "source"):
            if key not in entry:
                err(f"marketplace.json: plugins[{i}] missing required field '{key}'")
        source = entry.get("source")
        if not isinstance(source, str):
            continue  # remote sources are not checked here
        plugin_dir = (ROOT / source).resolve()
        if ".." in Path(source).parts:
            err(f"marketplace.json: plugins[{i}] source contains '..': {source}")
        if not plugin_dir.is_dir():
            err(f"marketplace.json: plugins[{i}] source does not exist: {source}")
            continue
        manifest = load_json(plugin_dir / ".claude-plugin" / "plugin.json")
        if manifest is None:
            continue
        if "name" not in manifest:
            err(f"{source}: plugin.json missing required field 'name'")
        elif manifest["name"] != entry.get("name"):
            err(f"{source}: plugin.json name '{manifest['name']}' differs from marketplace entry '{entry.get('name')}'")
        if "version" in entry and "version" in manifest and entry["version"] != manifest["version"]:
            err(f"{source}: version in marketplace entry differs from plugin.json")
        plugin_dirs.append(plugin_dir)
    return plugin_dirs


def _manifest_versions(plugin_dir):
    versions = {}
    for kind in ("claude", "cursor"):
        path = plugin_dir / f".{kind}-plugin" / "plugin.json"
        if path.is_file():
            data = load_json(path)
            if isinstance(data, dict):
                versions[kind] = data.get("version")
    return versions


def check_cursor_marketplace():
    path = ROOT / ".cursor-plugin" / "marketplace.json"
    if not path.is_file():
        return []
    mk = load_json(path)
    if mk is None:
        return []
    for key in ("name", "owner", "plugins"):
        if key not in mk:
            err(f".cursor-plugin/marketplace.json: missing required field '{key}'")
    if isinstance(mk.get("owner"), dict) and "name" not in mk["owner"]:
        err(".cursor-plugin/marketplace.json: owner.name is required")
    plugin_root = ""
    if isinstance(mk.get("metadata"), dict):
        plugin_root = mk["metadata"].get("pluginRoot") or ""
    plugin_dirs = []
    for i, entry in enumerate(mk.get("plugins") or []):
        for key in ("name", "source"):
            if key not in entry:
                err(f".cursor-plugin/marketplace.json: plugins[{i}] missing required field '{key}'")
        source = entry.get("source")
        if not isinstance(source, str):
            continue
        if ".." in Path(source).parts:
            err(f".cursor-plugin/marketplace.json: plugins[{i}] source contains '..': {source}")
        plugin_dir = (ROOT / plugin_root / source).resolve()
        if not plugin_dir.is_dir():
            err(f".cursor-plugin/marketplace.json: plugins[{i}] source does not exist: {source}")
            continue
        manifest = load_json(plugin_dir / ".cursor-plugin" / "plugin.json")
        if manifest is None:
            continue
        if "name" not in manifest:
            err(f"{source}: .cursor-plugin/plugin.json missing required field 'name'")
        elif manifest["name"] != entry.get("name"):
            err(f"{source}: .cursor-plugin/plugin.json name '{manifest['name']}' differs from marketplace entry '{entry.get('name')}'")
        versions = _manifest_versions(plugin_dir)
        if len(versions) == 2 and versions["claude"] != versions["cursor"]:
            err(f"{source}: .claude-plugin/plugin.json version '{versions['claude']}' differs from .cursor-plugin/plugin.json version '{versions['cursor']}'")
        plugin_dirs.append(plugin_dir)
    return plugin_dirs


def check_skills(plugin_dirs):
    count = 0
    for plugin_dir in plugin_dirs:
        skills_dir = plugin_dir / "skills"
        if not skills_dir.is_dir():
            err(f"{plugin_dir.relative_to(ROOT)}: no skills/ directory")
            continue
        for skill_dir in sorted(p for p in skills_dir.iterdir() if p.is_dir()):
            rel = skill_dir.relative_to(ROOT)
            skill_md = skill_dir / "SKILL.md"
            if not skill_md.is_file():
                err(f"{rel}: missing SKILL.md")
                continue
            fm = frontmatter(skill_md.read_text(encoding="utf-8"))
            if fm is None:
                err(f"{rel}/SKILL.md: no YAML frontmatter")
                continue
            for key in ("name", "description"):
                if not fm.get(key):
                    err(f"{rel}/SKILL.md: frontmatter missing '{key}'")
            if fm.get("name") and fm["name"] != skill_dir.name:
                err(f"{rel}/SKILL.md: frontmatter name '{fm['name']}' differs from folder '{skill_dir.name}'")
            count += 1
    return count


TEXT_SUFFIXES = {".md", ".json", ".yml", ".yaml", ".py", ".txt", ""}


def check_text_files():
    for path in sorted(ROOT.rglob("*")):
        if not path.is_file() or ".git" in path.relative_to(ROOT).parts:
            continue
        if path.suffix not in TEXT_SUFFIXES:
            continue
        data = path.read_bytes()
        rel = path.relative_to(ROOT)
        if data.startswith(b"\xef\xbb\xbf"):
            err(f"{rel}: starts with a UTF-8 BOM")
        if b"\r\n" in data:
            err(f"{rel}: has CRLF line endings (expected LF)")
        if "\u2014".encode("utf-8") in data:
            err(f"{rel}: contains an em dash")


def main():
    plugin_dirs = check_marketplace()
    for d in check_cursor_marketplace():
        if d not in plugin_dirs:
            plugin_dirs.append(d)
    skills = check_skills(plugin_dirs)
    check_text_files()
    if errors:
        print("Structure check failed:")
        for e in errors:
            print(f"  - {e}")
        return 1
    print(f"Structure check passed: {len(plugin_dirs)} plugin(s), {skills} skill(s).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
