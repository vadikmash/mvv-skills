#!/usr/bin/env bash
# Symlink every skill in ./skills into the user-level skill directories.
# Usage: scripts/install.sh [--claude] [--cursor]   (default: --claude)
# Existing real directories are never overwritten; move them aside first.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
targets=()
for arg in "$@"; do
  case "$arg" in
    --claude) targets+=("$HOME/.claude/skills") ;;
    --cursor) targets+=("$HOME/.cursor/skills") ;;
    *) echo "unknown option: $arg" >&2; exit 2 ;;
  esac
done
[ ${#targets[@]} -gt 0 ] || targets=("$HOME/.claude/skills")

for target in "${targets[@]}"; do
  mkdir -p "$target"
  for skill in "$repo"/skills/*/; do
    name="$(basename "$skill")"
    dest="$target/$name"
    if [ -L "$dest" ]; then
      ln -sfn "${skill%/}" "$dest"; echo "relinked  $dest"
    elif [ -e "$dest" ]; then
      echo "SKIPPED   $dest exists and is not a symlink (move it aside to install)"
    else
      ln -s "${skill%/}" "$dest"; echo "linked    $dest"
    fi
  done
done
