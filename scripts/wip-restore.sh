#!/usr/bin/env bash
# git wip-restore — undo `git wip`: run it on a wip/<branch>/<timestamp> branch.
#
# Puts <branch> on the last real commit of the save, then brings the changes back as they were:
# staged as staged, unstaged as unstaged, untracked as untracked. Deletes no branch, local or remote.
# Refuses, changing nothing, when that would lose work.
set -euo pipefail

die() { echo "git wip-restore: $*" >&2; exit 1; }

STAGED_MSG="WIP(handoff): staged — temporary"
UNSTAGED_MSG="WIP(handoff): unstaged — temporary"
remote=${WIP_REMOTE:-origin}

cd "$(git rev-parse --show-toplevel)"
wip=$(git symbolic-ref --quiet --short HEAD) || die "detached HEAD: check out a wip/ branch first"
case $wip in wip/*/*) ;; *) die "not on a wip branch (on $wip)" ;; esac
branch=${wip#wip/}
branch=${branch%/*}

[ "$(git log -1 --format=%s HEAD)" = "$UNSTAGED_MSG" ] &&
  [ "$(git log -1 --format=%s HEAD~1)" = "$STAGED_MSG" ] ||
  die "$wip does not end with the two WIP(handoff) commits — was it changed after git wip?"
[ -z "$(git status --porcelain)" ] || die "the working tree has changes: commit or stash them first"

base=$(git rev-parse HEAD~2)
staged=$(git rev-parse HEAD~1)
unstaged=$(git rev-parse HEAD)

if git show-ref --verify --quiet "refs/heads/$branch"; then
  git merge-base --is-ancestor "refs/heads/$branch" "$base" ||
    die "local $branch has commits that are not in this save; moving it would lose them"
fi

git switch --quiet -C "$branch" "$base"
if git show-ref --verify --quiet "refs/remotes/$remote/$branch"; then
  git branch --quiet --set-upstream-to="$remote/$branch" "$branch"
fi

git restore --source="$staged" --staged --worktree -- :/
git restore --source="$unstaged" --worktree -- :/

echo "git wip-restore: back on $branch, changes restored from $wip"
echo "$wip still exists, locally and on $remote; delete it yourself when you no longer need it"
