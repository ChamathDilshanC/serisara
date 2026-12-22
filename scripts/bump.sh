#!/usr/bin/env bash
#
# File: bump.sh
# Description: Moves a submodule to its newest merged commit on a new branch and commits the
#   pointer. Pushes nothing. Does nothing if the pointer is already current.
# Usage: bash scripts/bump.sh <backend|mobile|web> <topic>    creates chore/bump-<name>-<topic>
# Author: ChamathDilshanC
# Created: 2026-12-17
# Last Modified: 2026-12-22

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

fail() { printf 'Error: %s\n' "$1" >&2; exit 1; }

name="${1:-}"
topic="${2:-}"
[[ "$name" =~ ^(backend|mobile|web)$ && "$topic" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] ||
  fail "Usage: bash scripts/bump.sh <backend|mobile|web> <kebab-case-topic>"
readonly MODULE="apps/$name"
branch="chore/bump-$name-$topic"

[[ -e "$MODULE/.git" ]] || fail "$MODULE is missing. Run scripts/bootstrap.sh first."
[[ -z "$(git status --porcelain --untracked-files=no --ignore-submodules=all)" ]] || fail "Uncommitted changes in this repository."
[[ -z "$(git -C "$MODULE" status --porcelain --untracked-files=no)" ]] || fail "Uncommitted changes in $MODULE."

git fetch --quiet origin
git -C "$MODULE" fetch --quiet origin

target="$(git -C "$MODULE" rev-parse origin/main)"
pinned="$(git rev-parse "origin/main:$MODULE")"
if [[ "$pinned" == "$target" ]]; then
  echo "Nothing to do: main already pins ${target:0:7}."
  exit 0
fi
if git show-ref --quiet "refs/heads/$branch"; then
  [[ "$(git rev-parse "$branch:$MODULE")" == "$target" ]] || fail "The branch $branch exists. Use another topic."
  echo "Nothing to do: $branch already pins ${target:0:7}."
  exit 0
fi

git switch --quiet main
git pull --quiet --ff-only origin main
git -C "$MODULE" switch --quiet main
git -C "$MODULE" merge --quiet --ff-only origin/main

git switch --quiet --create "$branch"
git add "$MODULE"
git commit --quiet --message "chore: bump $name to ${target:0:7}"

echo "Committed on $branch: ${pinned:0:7} -> ${target:0:7}"
git -C "$MODULE" log --oneline --first-parent "$pinned..$target"
echo "Next: git push -u origin $branch, then open a pull request."
