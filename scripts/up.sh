#!/bin/sh
# Sync fork with upstream and reinstall: upstream/main -> main -> mine -> ~/.local/bin/emeraldian
set -eu

cd "$(git rev-parse --show-toplevel)"

if [ -n "$(git status --porcelain)" ]; then
  echo "Working tree not clean — commit or stash first:"
  git status -s
  exit 1
fi

if ! command -v cargo >/dev/null 2>&1; then
  echo "cargo is required to build Emeraldian" >&2
  exit 1
fi

git fetch upstream

git checkout -q main
git merge --ff-only upstream/main
git push -q origin main

git checkout -q mine
if ! git merge --no-edit main; then
  echo ""
  echo "Merge conflict — resolve, commit, then run:"
  echo "  cargo install --path crates/emeraldian --locked --root \"$HOME/.local\" --force"
  exit 1
fi
git push -q origin mine

cargo install --path crates/emeraldian --locked --root "$HOME/.local" --force
