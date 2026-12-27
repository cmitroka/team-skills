#!/usr/bin/env bash
# Link the shared factory-skills into your user-level Cursor skills folder (~/.cursor/skills).
#
# For every skill folder under plugins/factory-skills/skills/ in this repo, creates a symlink at
# ~/.cursor/skills/<skill-name> that points to the skill folder in this repo. Nothing is copied,
# so a "git pull" in team-skills updates the installed skills.
#
# Safe by default:
#   - If the correct symlink already exists, it says so and does nothing.
#   - If a real folder, or a link to somewhere else, already exists at that name, it warns and
#     skips it. Pass --force to replace it.
#
# Usage:
#   scripts/install-factory-skills.sh              # install or check
#   scripts/install-factory-skills.sh --uninstall  # remove only links that point into factory-skills
#   scripts/install-factory-skills.sh --force      # replace an existing real folder or other link

set -u

usage() {
  sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'
}

force=0
uninstall=0
for arg in "$@"; do
  case "$arg" in
    --force) force=1 ;;
    --uninstall) uninstall=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage >&2; exit 1 ;;
  esac
done

script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
repo_root=$(cd "$script_dir/.." && pwd -P)
skills_source="$repo_root/plugins/factory-skills/skills"
target_root="$HOME/.cursor/skills"

# Print the absolute, symlink-resolved path of an existing path.
resolve() {
  local p="$1"
  if [ -d "$p" ]; then
    (cd "$p" && pwd -P)
  else
    local d b
    d=$(dirname "$p")
    b=$(basename "$p")
    echo "$(cd "$d" 2>/dev/null && pwd -P)/$b"
  fi
}

# If $1 is a symlink, print the absolute path it points to (resolved); otherwise print nothing.
link_target() {
  local p="$1"
  [ -L "$p" ] || return 0
  local t
  t=$(readlink "$p")
  case "$t" in
    /*) ;;
    *) t="$(dirname "$p")/$t" ;;
  esac
  if [ -e "$t" ]; then
    resolve "$t"
  else
    echo "${t%/}"
  fi
}

inside_plugin() {
  case "$1/" in
    "$skills_source"/*) return 0 ;;
    *) return 1 ;;
  esac
}


echo "team-skills repo: $repo_root"
echo "Cursor user skills folder: $target_root"
echo

if [ "$uninstall" -eq 1 ]; then
  if [ ! -d "$target_root" ]; then
    echo "Nothing to remove: $target_root does not exist."
    exit 0
  fi
  removed=0
  for entry in "$target_root"/* "$target_root"/.[!.]*; do
    [ -L "$entry" ] || continue
    t=$(link_target "$entry")
    if inside_plugin "$t"; then
      rm "$entry"
      echo "Removed link: $entry -> $t"
      removed=$((removed + 1))
    else
      echo "Left alone (link not pointing into factory-skills): $entry -> $t"
    fi
  done
  echo
  echo "Uninstall done: $removed link(s) removed."
  exit 0
fi

if [ ! -d "$skills_source" ]; then
  echo "Skills folder not found: $skills_source" >&2
  exit 1
fi

if [ ! -d "$target_root" ]; then
  mkdir -p "$target_root"
  echo "Created $target_root"
fi

linked=0; already=0; skipped=0; replaced=0
for skill in "$skills_source"/*/; do
  [ -d "$skill" ] || continue
  skill=${skill%/}
  name=$(basename "$skill")
  if [ ! -f "$skill/SKILL.md" ]; then
    echo "Skipped $name: no SKILL.md in $skill"
    continue
  fi
  source_path=$(resolve "$skill")
  link="$target_root/$name"

  if [ -e "$link" ] || [ -L "$link" ]; then
    t=$(link_target "$link")
    if [ -n "$t" ] && [ "$t" = "$source_path" ]; then
      echo "Already linked: $link -> $source_path"
      already=$((already + 1))
      continue
    fi
    if [ -L "$link" ]; then
      what="a link to $t"
    elif [ -d "$link" ]; then
      what="a real folder"
    else
      what="a file"
    fi
    if [ "$force" -ne 1 ]; then
      echo "WARNING: Skipped $name: $link is $what. Nothing was deleted. Re-run with --force to replace it." >&2
      skipped=$((skipped + 1))
      continue
    fi
    if [ -L "$link" ] || [ -f "$link" ]; then
      rm "$link"
    else
      rm -rf "$link"
    fi
    echo "Replaced ($what): $link"
    replaced=$((replaced + 1))
  fi

  ln -s "$source_path" "$link"
  echo "Linked: $link -> $source_path"
  linked=$((linked + 1))
done

echo
echo "Done: $linked linked, $already already linked, $replaced replaced, $skipped skipped."
echo "To update later: run 'git pull' in $repo_root."
[ "$skipped" -gt 0 ] && exit 2
exit 0
