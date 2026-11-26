#!/usr/bin/env bash
# Put the repo back to the start of the demo. Local only: it never pushes.
#
# Discards uncommitted changes in src/ and test/, removes the v1.1.0 notes and
# the local v1.1.0 tag, then switches to main and refreshes the demo branches
# from origin.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo"

git restore --staged --worktree -- src test
rm -f docs/releases/v1.1.0.md
rmdir docs/releases docs 2>/dev/null || true

git switch --quiet main
if git rev-parse -q --verify refs/tags/v1.1.0 >/dev/null; then
  git tag -d v1.1.0 >/dev/null
  echo "removed local tag v1.1.0"
fi

if git fetch --quiet --tags origin 2>/dev/null; then
  git merge --ff-only --quiet origin/main || echo "warn: local main has diverged from origin/main"
  git branch -f release/v1.1.0-rc1 origin/release/v1.1.0-rc1 2>/dev/null || true
else
  echo "warn: could not reach origin, branches were not refreshed"
fi

if git ls-remote --exit-code --tags origin v1.1.0 >/dev/null 2>&1; then
  echo "WARNING: origin has a v1.1.0 tag. Remove it with: git push --delete origin v1.1.0"
fi

echo "on $(git rev-parse --abbrev-ref HEAD)"
git status --short
