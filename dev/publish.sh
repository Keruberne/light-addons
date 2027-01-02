#!/usr/bin/env bash
# From the working folder to the branch "test" on GitHub, only when every test is good: bash publish.sh "what changed"
# Only the owner's own updater (--admin) takes that branch. release.sh gives it to everybody, when he says so.
set -euo pipefail
B=/home/claude/build; R="${REPO_DIR:-/home/claude/light-addons}"; cd "$B"
[ -n "${1:-}" ] || { echo "say what changed"; exit 1; }
bad=$(ls *_test.py | xargs -P 5 -I{} sh -c 'timeout 280 python3 {} >/tmp/{}.log 2>&1 || echo {}')
[ -z "$bad" ] || { echo "FAILED: $bad"; exit 1; }
git -C "$R" checkout -q test
! git -C "$R" ls-remote --exit-code origin test >/dev/null || git -C "$R" pull -q --ff-only origin test
for n in Pathlight Lootlight Professionlight Talentlight Encounterlight Combolight AnsheUI Friendlight Threatlight Baglight; do
	rm -rf "$R/$n"; cp -r "$B/$n" "$R/$n"; find "$R/$n" -name __pycache__ -prune -exec rm -rf {} +
	grep -q "$(sed -n 's/^## Version: *//p' "$R/$n/$n.toc" | tr -d '\r')" <(grep -h "VERSION" "$R/$n"/*.lua) || { echo "$n: the version in the code differs from the .toc"; exit 1; }
done
mkdir -p "$R/dev/sv"; rm -f "$R"/dev/*.py
cp "$B"/*.py "$B"/*.json "$B/stat.txt" "$B/Menu.lua" "$B/setup.sh" "$B/publish.sh" "$B/release.sh" "$R/dev/"
mkdir -p "$R/dev/voice"; cp "$B"/voice/*.py "$R/dev/voice/"; rm -rf "$R/dev/sv"; mkdir -p "$R/dev/sv/txt"; cp "$B"/sv/*.py "$B/sv/miss.sh" "$R/dev/sv/"; cp "$B"/sv/txt/*.txt "$R/dev/sv/txt/"
# Names that must not be in public go in ~/.light-private, one pattern a line.
if [ -s ~/.light-private ] && grep -rniE -f ~/.light-private "$R" --exclude-dir=.git; then echo "PRIVATE: look above"; exit 1; fi
git -C "$R" add -A
git -C "$R" diff --cached --quiet && { echo "nothing new"; exit 0; }
git -C "$R" commit -qm "$1"
git -C "$R" push -q origin test
echo "published to test: $1"
