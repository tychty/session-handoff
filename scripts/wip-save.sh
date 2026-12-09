#!/usr/bin/env bash
# git wip — save the working state to a new branch wip/<branch>/<yyyymmdd-hhmmss> and push it.
#
# Two commits on top of HEAD: "staged" (the index as it is) and "unstaged" (everything else,
# untracked files included). Both skip hooks and both are made even when empty, so the save is
# always <real commits> + 2. You stay on the wip branch; the original branch is not touched.
# `git wip-restore` undoes it.
set -euo pipefail

die() { echo "git wip: $*" >&2; exit 1; }

STAGED_MSG="WIP(handoff): staged — temporary"
UNSTAGED_MSG="WIP(handoff): unstaged — temporary"
remote=${WIP_REMOTE:-origin}

cd "$(git rev-parse --show-toplevel)"
branch=$(git symbolic-ref --quiet --short HEAD) || die "detached HEAD: switch to a branch first"
case $branch in wip/*) die "already on a wip branch ($branch): run 'git wip-restore' first" ;; esac
git rev-parse --verify --quiet HEAD >/dev/null || die "the branch has no commits yet"
url=$(git remote get-url "$remote" 2>/dev/null) || die "no remote '$remote'"

if [ -z "$(git status --porcelain)" ] && [ -z "$(git rev-list -n1 HEAD --not --remotes="$remote")" ]; then
  echo "git wip: nothing to save — clean tree and HEAD is already on $remote"
  exit 0
fi

wip="wip/$branch/$(date +%Y%m%d-%H%M%S)"
git switch --quiet -c "$wip"
trap 'echo "git wip: failed — you are on $wip; run git wip-restore to get back" >&2' ERR
git commit --quiet --no-verify --allow-empty -m "$STAGED_MSG"
git add -A
git commit --quiet --no-verify --allow-empty -m "$UNSTAGED_MSG"

# ci.skip keeps GitLab from starting a pipeline; a server without push options gets a plain push.
git push --quiet -u -o ci.skip "$remote" "$wip" 2>/dev/null || git push --quiet -u "$remote" "$wip"
trap - ERR

web=$(printf '%s' "$url" | sed -E 's#^git@([^:]+):#https://\1/#; s#^ssh://([^@]+@)?([^/:]+)(:[0-9]+)?/#https://\2/#; s#\.git$##')
case $web in https://github.com/*) link="$web/tree/$wip" ;; https://*) link="$web/-/tree/$wip" ;; *) link="" ;; esac

echo "git wip: saved $branch -> $wip"
[ -n "$link" ] && echo "$link"
echo "Undo here or on another machine: check out $wip, then git wip-restore"
