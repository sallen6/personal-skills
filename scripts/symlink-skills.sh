#!/usr/bin/env bash
# Symlink each skill in ./skills/ into ~/.claude/skills/ so they are picked up
# by Claude Code. Re-runnable: existing correct symlinks are left alone, broken
# or mismatched symlinks are replaced. Refuses to overwrite real files/dirs.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$REPO_ROOT/skills"
DEST_DIR="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"

if [[ ! -d "$SRC_DIR" ]]; then
  echo "error: skills source directory not found: $SRC_DIR" >&2
  exit 1
fi

mkdir -p "$DEST_DIR"

shopt -s nullglob
linked=0
skipped=0
replaced=0

is_dirty() {
  local path="$1"
  # Any uncommitted changes (staged, unstaged, or untracked) under $path.
  [[ -n "$(git -C "$REPO_ROOT" status --porcelain -- "$path" 2>/dev/null)" ]]
}

for skill_path in "$SRC_DIR"/*/; do
  skill_name="$(basename "$skill_path")"
  src="${skill_path%/}"
  dest="$DEST_DIR/$skill_name"

  if is_dirty "$src"; then
    echo "warn    $skill_name has uncommitted changes:" >&2
    git -C "$REPO_ROOT" status --short -- "$src" >&2
    if [[ -t 0 ]]; then
      read -r -p "        Symlink anyway? [y/N] " answer
    else
      answer=""
    fi
    if [[ ! "$answer" =~ ^[Yy]$ ]]; then
      echo "skip    $skill_name (dirty, not symlinked)" >&2
      skipped=$((skipped + 1))
      continue
    fi
  fi

  if [[ -L "$dest" ]]; then
    current="$(readlink "$dest")"
    if [[ "$current" == "$src" ]]; then
      echo "ok      $skill_name (already linked)"
      skipped=$((skipped + 1))
      continue
    fi
    echo "replace $skill_name (was -> $current)"
    rm "$dest"
    ln -s "$src" "$dest"
    replaced=$((replaced + 1))
    continue
  fi

  if [[ -e "$dest" ]]; then
    echo "skip    $skill_name (exists and is not a symlink — leaving it alone)" >&2
    skipped=$((skipped + 1))
    continue
  fi

  ln -s "$src" "$dest"
  echo "link    $skill_name -> $src"
  linked=$((linked + 1))
done

echo
echo "Done. linked=$linked replaced=$replaced skipped=$skipped"
echo "Destination: $DEST_DIR"
