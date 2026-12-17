#!/usr/bin/env bash
#
# File: bump.sh
# Description: Moves the backend submodule to the newest merged commit on a new branch and
#   commits the pointer. Pushes nothing. Does nothing if the pointer is already current.
# Usage: bash scripts/bump.sh <topic>    creates the branch chore/bump-backend-<topic>
# Author: ChamathDilshanC
# Created: 2026-12-17
# Last Modified: 2026-12-17

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
readonly BACKEND="apps/backend"

fail() { printf 'Error: %s\n' "$1" >&2; exit 1; }

topic="${1:-}"
[[ "$topic" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || fail "Usage: bash scripts/bump.sh <kebab-case-topic>"
branch="chore/bump-backend-$topic"

[[ -e "$BACKEND/.git" ]] || fail "$BACKEND is missing. Run scripts/bootstrap.sh first."
[[ -z "$(git status --porcelain --untracked-files=no --ignore-submodules=all)" ]] || fail "Uncommitted changes in this repository."
[[ -z "$(git -C "$BACKEND" status --porcelain --untracked-files=no)" ]] || fail "Uncommitted changes in $BACKEND."

git fetch --quiet origin
git -C "$BACKEND" fetch --quiet origin

target="$(git -C "$BACKEND" rev-parse origin/main)"
pinned="$(git rev-parse "origin/main:$BACKEND")"
if [[ "$pinned" == "$target" ]]; then
  echo "Nothing to do: main already pins ${target:0:7}."
  exit 0
fi
if git show-ref --quiet "refs/heads/$branch"; then
  [[ "$(git rev-parse "$branch:$BACKEND")" == "$target" ]] || fail "The branch $branch exists. Use another topic."
  echo "Nothing to do: $branch already pins ${target:0:7}."
  exit 0
fi

git switch --quiet main
git pull --quiet --ff-only origin main
git -C "$BACKEND" switch --quiet main
git -C "$BACKEND" merge --quiet --ff-only origin/main

git switch --quiet --create "$branch"
git add "$BACKEND"
git commit --quiet --message "chore: bump backend to ${target:0:7}"

echo "Committed on $branch: ${pinned:0:7} -> ${target:0:7}"
git -C "$BACKEND" log --oneline --first-parent "$pinned..$target"
echo "Next: git push -u origin $branch, then open a pull request."
