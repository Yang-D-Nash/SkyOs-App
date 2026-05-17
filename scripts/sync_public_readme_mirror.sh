#!/usr/bin/env bash
# Mirror README + public documentation to Yang-D-Nash/SkyOS-Readme-Public without shipping source code.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TARGET_REPO="${PUBLIC_README_TARGET_REPO:-Yang-D-Nash/SkyOS-Readme-Public}"
TARGET_BRANCH="${PUBLIC_README_BRANCH:-main}"
WORKDIR="${TMPDIR:-/tmp}/public-readme-clean-$$"

cleanup() { rm -rf "$WORKDIR"; }
trap cleanup EXIT

if [[ -z "${PUBLIC_REPO_TOKEN:-}" && -z "${GITHUB_TOKEN:-}" ]]; then
  echo "Set PUBLIC_REPO_TOKEN or GITHUB_TOKEN for push access." >&2
  exit 1
fi

TOKEN="${PUBLIC_REPO_TOKEN:-${GITHUB_TOKEN}}"
clone_url="https://x-access-token:${TOKEN}@github.com/${TARGET_REPO}.git"

git clone --depth 1 --branch "$TARGET_BRANCH" "$clone_url" "$WORKDIR"

find "$WORKDIR" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +

cp "$ROOT/README.md" "$WORKDIR/README.md"
cp -R "$ROOT/docs" "$WORKDIR/docs"
cp -R "$ROOT/screenshots" "$WORKDIR/screenshots"

for file in manual-test-checklist.md app-check-rollout.md; do
  if [[ -f "$ROOT/$file" ]]; then
    cp "$ROOT/$file" "$WORKDIR/$file"
  fi
done

cd "$WORKDIR"
if git diff --quiet; then
  echo "Public README mirror already up to date."
  exit 0
fi

git config user.name "readme-sync-bot"
git config user.email "readme-sync-bot@users.noreply.github.com"
git add -A
git commit -m "Sync public README mirror from private repository"
git push origin "$TARGET_BRANCH"
echo "Pushed public mirror to ${TARGET_REPO} (${TARGET_BRANCH})."
