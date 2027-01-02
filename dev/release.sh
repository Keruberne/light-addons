#!/usr/bin/env bash
# The test version becomes the one everybody gets: bash release.sh yes. Only when the owner has said "release" in his own words.
set -euo pipefail
R="${REPO_DIR:-/home/claude/light-addons}"
git -C "$R" fetch -q origin +main:refs/remotes/origin/main +test:refs/remotes/origin/test
git -C "$R" log --oneline origin/main..origin/test
[ "${1:-}" = yes ] || { echo "This is what would be released. To do it: bash release.sh yes"; exit 0; }
git -C "$R" push -q origin origin/test:refs/heads/main # only forward: it refuses when main has something that test lacks
echo "released"
