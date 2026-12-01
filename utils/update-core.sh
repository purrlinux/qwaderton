#!/bin/sh
set -x
TMP="$(mktemp -d)" || exit 1
REPO="git@github.com:purrlinux/qwaderton"
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
git clone --quiet "$REPO" "$TMP/repo" || exit 1
cd "$TMP/repo" || exit 1
cp -r "$TMP/repo/repos/core" "$TMP/"
git checkout -B core origin/core 2>/dev/null ||
        git checkout --orphan core
find . -mindepth 1 -maxdepth 1 ! -name .git \
        -exec rm -rf {} +
mv "$TMP"/core/* . || exit 1
git add -A
if ! git diff --cached --quiet; then
    git config user.name "Repository Publisher"
    git config user.email "publisher@localhost"

    git commit -m "Update core repository $(date +%H:%M-%d.%m.%Y)" || exit 1
    git push origin HEAD:refs/heads/core || exit 1
fi
cd /
rm -rf "$TMP"
trap - EXIT HUP INT TERM
