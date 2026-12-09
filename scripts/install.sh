#!/usr/bin/env bash
# Install the session-handoff git commands: copy the wip scripts to a fixed path, set the global aliases.
# Safe to run again — it overwrites both with the current version.
set -euo pipefail

src=$(cd "$(dirname "$0")" && pwd)
dest="$HOME/.claude/scripts/session-handoff"

command -v git >/dev/null || { echo "install: git not found" >&2; exit 1; }
mkdir -p "$dest"
cp "$src/wip-save.sh" "$src/wip-restore.sh" "$dest/"
git config --global alias.wip '!bash "$HOME/.claude/scripts/session-handoff/wip-save.sh"'
git config --global alias.wip-restore '!bash "$HOME/.claude/scripts/session-handoff/wip-restore.sh"'

echo "install: scripts -> $dest"
echo "install: git wip         = $(git config --global --get alias.wip)"
echo "install: git wip-restore = $(git config --global --get alias.wip-restore)"
