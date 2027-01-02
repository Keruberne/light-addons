#!/usr/bin/env bash
# Lays out the working folder again from this repository: bash dev/setup.sh [folder, default /home/claude/build]
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)"; B="${1:-/home/claude/build}"
[ -e "$B" ] && { echo "$B is there already"; exit 1; }
mkdir -p "$B"
cp -r "$R"/dev/. "$B/"; rm -f "$B/README.md"
for n in Pathlight Lootlight Professionlight Talentlight Encounterlight Combolight AnsheUI Friendlight Threatlight Baglight; do cp -r "$R/$n" "$B/$n"; done
python3 -c "import lupa.lua51" 2>/dev/null || pip install --break-system-packages -q lupa
P=/home/claude/src/polestar
if [ ! -d $P ]; then echo "Polestar is missing. The data scripts and some tests need it (commit 9f56f01aac0498f838c356a80ffac883a151de69): git clone https://github.com/Polestar-Guides/polestar $P"; fi
echo "Ready in $B"
