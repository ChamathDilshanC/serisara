#!/usr/bin/env bash
#
# File: bootstrap.sh
# Description: Prepares a fresh clone for local work: submodules, Python and Node packages,
#   local Supabase and Redis. Safe to run again. Never touches a hosted service.
# Usage: bash scripts/bootstrap.sh
# Author: ChamathDilshanC
# Created: 2026-12-17
# Last Modified: 2026-12-22

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
readonly BACKEND="apps/backend"
readonly MOBILE="apps/mobile"
readonly WEB="apps/web"

step() { printf '\n==> %s\n' "$1"; }
fail() { printf 'Error: %s\n' "$1" >&2; exit 1; }

step "Checking tools"
for tool in git uv npm npx docker; do
  command -v "$tool" >/dev/null || fail "$tool is missing. See CONTRIBUTING.md."
done
docker info >/dev/null 2>&1 || fail "Docker is not running."

step "Fetching submodules"
for module in "$BACKEND" "$MOBILE" "$WEB"; do
  if [[ -e "$module/.git" ]]; then
    # An update would move a checked-out branch to the pinned commit.
    echo "$module is already there and stays on $(git -C "$module" rev-parse --abbrev-ref HEAD)."
  else
    git submodule update --init --recursive "$module"
  fi
done
git config --local push.recurseSubmodules check

create_env() {
  if [[ -e .env ]]; then
    echo ".env exists and is left unchanged."
  else
    cp .env.example .env
    echo "Created .env from .env.example."
  fi
}

# The first mobile commits have no package yet.
if [[ -e "$MOBILE/package.json" ]]; then
  step "Preparing the mobile app"
  (cd "$MOBILE" && npm ci --no-fund --no-audit && create_env)
fi

step "Preparing the website"
(cd "$WEB" && npm ci --no-fund --no-audit)

cd "$BACKEND"

step "Installing Python packages"
uv sync --frozen

step "Creating the backend's .env"
create_env
echo "Fill in the Google and Supabase keys when you need them."

step "Starting local Supabase"
npx --yes supabase start >/dev/null
echo "Running. Show addresses and keys with: npx supabase status"

step "Starting local Redis"
docker compose up --detach --wait

step "Done"
echo "Start the API with: cd $BACKEND && uv run uvicorn app.main:app --reload"
echo "Start the app with: cd $MOBILE && npm start"
echo "Start the website with: cd $WEB && npm run dev"
