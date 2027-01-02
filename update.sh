#!/usr/bin/env bash
# Gets the newest Light addons from GitHub and puts them in World of Warcraft's AddOns folder.
#   bash update.sh            update
#   bash update.sh --install  also make a "Update Light addons" icon in the app menu and on the desktop
#   bash update.sh --anshe    also get An'she UI, the new look; --no-anshe: take it away again. Without either it asks once
#   bash update.sh --voice    also get the voice that reads Pathlight's tips aloud (English); from then on it is kept up to date
#   bash update.sh --data     also say each time whether there is newer game data than the addons are built from; --no-data: no longer
#   bash update.sh --admin    the test version, before it is released to the others; --no-admin: back to the released one
#   bash update.sh --auto     update by itself from now on, at login and every four hours, with a message when there was something; --no-auto: no longer
#   bash update.sh --folder "/path/to/Interface/AddOns"   use this folder from now on
# The folders it replaces are kept in ~/.local/share/light-addons/before. Settings in the game are never touched.
set -euo pipefail
REPO="Keruberne/light-addons"
VOICE="${LIGHT_VOICE:-https://github.com/$REPO/archive/refs/heads/voice.tar.gz}"
API="${LIGHT_API:-https://api.github.com/repos/Polestar-Guides/polestar/commits}"
VOICETOC="${LIGHT_VOICETOC:-https://raw.githubusercontent.com/$REPO/voice/Pathlight_Voice/Pathlight_Voice.toc}"
ADDONS=(Pathlight Lootlight Professionlight Talentlight Encounterlight Combolight Friendlight Threatlight Baglight) # An'she UI is a choice: see below
CONF="${XDG_CONFIG_HOME:-$HOME/.config}/light-addons/folder"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}/light-addons"
SELF="$DATA/update.sh"
install=no
admin=""
auto=""
quiet=no
voice=no
anshe=""
data=""
folder=""
while [ $# -gt 0 ]; do
	case "$1" in
		--install) install=yes ;;
		--voice) voice=yes ;;
		--anshe) anshe=yes ;;
		--no-anshe) anshe=no ;;
		--data) data=yes ;;
		--no-data) data=no ;;
		--admin) admin=yes ;;
		--no-admin) admin=no ;;
		--auto) auto=yes ;;
		--no-auto) auto=no ;;
		--quiet) quiet=yes ;; # what the timer uses
		--folder) folder="${2:-}"; shift ;;
		*) echo "I don't know \"$1\"."; exit 2 ;;
	esac
	shift
done
fail() { echo; echo "Not updated: $1"; exit 1; }
# ---- two versions: "main" is released, "test" is tried by the admin first
ADMIN="$(dirname "$CONF")/admin"
mkdir -p "$(dirname "$CONF")" "$DATA"
if [ "$admin" = yes ]; then : > "$ADMIN"; elif [ "$admin" = no ]; then rm -f "$ADMIN"; fi
BRANCH=main
if [ -f "$ADMIN" ]; then BRANCH=test; echo "Admin: this is the test version."; fi
URL="${LIGHT_URL:-https://github.com/$REPO/archive/refs/heads/$BRANCH.tar.gz}"
for c in curl tar find; do command -v "$c" >/dev/null || fail "the program $c is missing."; done

# ---- where the addons live
[ -z "$folder" ] && [ -f "$CONF" ] && folder="$(cat "$CONF")"
if [ -z "$folder" ]; then
	echo "Looking for the AddOns folder of World of Warcraft..."
	mapfile -t all < <(find "$HOME" /mnt /media /run/media -type d -path '*/Interface/AddOns' -prune -print 2>/dev/null | sort -u)
	have=()
	for a in "${all[@]}"; do for n in "${ADDONS[@]}"; do if [ -d "$a/$n" ]; then have+=("$a"); break; fi; done; done
	[ ${#have[@]} -gt 0 ] && all=("${have[@]}") # where one of them is already
	if [ ${#all[@]} -eq 1 ]; then folder="${all[0]}"
	elif [ ${#all[@]} -gt 1 ]; then
		echo "There is more than one:"
		for i in "${!all[@]}"; do echo "  $((i + 1))) ${all[$i]}"; done
		read -r -p "Which number? " n || true
		[[ "${n:-}" =~ ^[0-9]+$ ]] && [ "$n" -ge 1 ] && [ "$n" -le ${#all[@]} ] || fail "no folder was chosen."
		folder="${all[$((n - 1))]}"
	fi
fi
[ -n "$folder" ] || fail "I can't find the AddOns folder. Run this again with: --folder \"/path/to/Interface/AddOns\""
folder="${folder%/}"
[ -d "$folder" ] || fail "this folder isn't there: $folder"
[ "$(basename "$folder")" = "AddOns" ] || fail "this isn't an AddOns folder: $folder"
mkdir -p "$(dirname "$CONF")" "$DATA"
printf '%s\n' "$folder" > "$CONF"

# ---- An'she UI changes how the game looks, so it is only there for who wants it. It is asked once.
# The file says that it was asked: whoever said no, or took the folder away, hears no more of it.
NOANSHE="$(dirname "$CONF")/no-anshe"
if [ -z "$anshe" ]; then
	if [ -d "$folder/AnsheUI" ]; then anshe=yes
	elif [ -f "$NOANSHE" ] || [ -d "$DATA/before/AnsheUI" ]; then anshe=later
	elif [ -t 0 ]; then
		echo
		echo "An'she UI is an extra: a new look with threat colours on the plates of enemies, and signs when you are stunned or hidden."
		read -r -p "Do you want it? (y/n) " a || a=""
		case "$a" in [yYjJ]*) anshe=yes ;; [nN]*) anshe=later; : > "$NOANSHE" ;; *) anshe=ask ;; esac
	else anshe=ask; fi
fi
if [ "$anshe" = yes ]; then ADDONS+=(AnsheUI); fi

# ---- the newest version: everything is checked before anything is replaced
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
# By itself it first asks for the number of the newest change, which is a few letters, and downloads only when that is new.
SEENREV="$DATA/rev"
rev="$(curl -fsSL --max-time 20 -H 'Accept: application/vnd.github.sha' "${LIGHT_REV:-https://api.github.com/repos/$REPO/commits/$BRANCH}" 2>/dev/null || true)"
[[ "$rev" =~ ^[0-9a-f]{40}$ ]] || rev=""
if [ "$quiet" = yes ] && { [ -z "$rev" ] || [ "$rev" = "$(cat "$SEENREV" 2>/dev/null || true)" ]; }; then echo "Nothing new."; exit 0; fi
echo "Getting the newest version..."
curl -fsSL --retry 2 --max-time 120 -o "$tmp/new.tar.gz" "$URL" || fail "GitHub can't be reached. Is the internet on?"
mkdir "$tmp/new"
tar -xzf "$tmp/new.tar.gz" -C "$tmp/new" --strip-components=1 || fail "the download was damaged. Try again."
for n in "${ADDONS[@]}"; do [ -s "$tmp/new/$n/$n.toc" ] || fail "$n is missing in the download."; done

version() { sed -n 's/^## Version: *//p' "$1" 2>/dev/null | tr -d '\r' | head -n 1; }
parts() { grep -v '^## Version' "$1" 2>/dev/null | tr -d '\r'; (cd "$(dirname "$1")" 2>/dev/null && find . -type f -not -path "./source/*" | sort) || true; } # the lists of files and what is saved
changed=0
restart=no
for n in "${ADDONS[@]}"; do
	new="$tmp/new/$n"; old="$folder/$n"
	if [ -L "$old" ]; then echo "  $n: left alone, it is a link to another folder"; continue; fi
	if [ -d "$old" ] && diff -rq "$new" "$old" >/dev/null 2>&1; then
		echo "  $n $(version "$new/$n.toc"): already the newest"
		continue
	fi
	from="$(version "$old/$n.toc" || true)"
	if [ ! -d "$old" ] || [ "$(parts "$old/$n.toc")" != "$(parts "$new/$n.toc")" ]; then restart=yes; fi
	rm -rf "$folder/.$n.new"
	cp -r "$new" "$folder/.$n.new"
	if [ -d "$old" ]; then
		mkdir -p "$DATA/before"
		rm -rf "$DATA/before/$n"
		cp -r "$old" "$DATA/before/$n"
		rm -rf "$old"
	fi
	mv "$folder/.$n.new" "$old"
	echo "  $n: ${from:-not there} -> $(version "$old/$n.toc")"
	changed=$((changed + 1))
done

if [ "$anshe" = yes ] || [ "$anshe" = no ]; then : > "$NOANSHE"; fi
if [ "$anshe" = no ]; then
	if [ -d "$folder/AnsheUI" ] && [ ! -L "$folder/AnsheUI" ]; then
		mkdir -p "$DATA/before"
		rm -rf "$DATA/before/AnsheUI"
		mv "$folder/AnsheUI" "$DATA/before/AnsheUI"
		echo "  AnsheUI: taken away"
		changed=$((changed + 1)); restart=yes
	fi
fi

# ---- the voice: a big download, so only where it is wanted and only when there is a newer one
V="$folder/Pathlight_Voice"
if [ "$voice" = yes ] || [ -d "$V" ]; then
	if ! curl -fsSL --retry 2 --max-time 60 -o "$tmp/voice.toc" "$VOICETOC"; then echo "  Voice: GitHub can't be reached, so it stays as it is"
	elif [ -L "$V" ]; then echo "  Voice: left alone, it is a link to another folder"
	elif [ -d "$V" ] && [ "$(version "$V/Pathlight_Voice.toc")" = "$(version "$tmp/voice.toc")" ]; then echo "  Voice $(version "$tmp/voice.toc"): already the newest"
	else
		echo "  Getting the voice, this can take a minute..."
		mkdir "$tmp/voice"
		if curl -fsSL --retry 2 --max-time 900 -o "$tmp/voice.tar.gz" "$VOICE" && tar -xzf "$tmp/voice.tar.gz" -C "$tmp/voice" --strip-components=1 && [ -s "$tmp/voice/Pathlight_Voice/Index.lua" ]; then
			rm -rf "$folder/.Pathlight_Voice.new"
			cp -r "$tmp/voice/Pathlight_Voice" "$folder/.Pathlight_Voice.new"
			from="$(version "$V/Pathlight_Voice.toc" || true)"
			rm -rf "$V"
			mv "$folder/.Pathlight_Voice.new" "$V"
			echo "  Voice: ${from:-not there} -> $(version "$V/Pathlight_Voice.toc")"
			changed=$((changed + 1)); restart=yes
		else echo "  Voice: the download failed, so it stays as it is"; fi
	fi
fi

# ---- only where it was asked for: is there newer game data? It looks, it changes nothing.
WANT="$(dirname "$CONF")/data"
if [ "$data" = yes ]; then : > "$WANT"; elif [ "$data" = no ]; then rm -f "$WANT"; fi
if [ -f "$WANT" ]; then
	since="$(sed -n 's/^since //p' "$tmp/new/dev/data.txt" 2>/dev/null | tr -d '\r' | head -n 1)"
	day() { LC_ALL=C date -u -d "$1" '+%-d %B %Y' 2>/dev/null || echo "${1%%T*}"; }
	if [[ "$since" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:]{8}Z$ ]]; then
		echo
		echo "Game data in the addons: from $(day "$since")"
		# GitHub answers only so many questions an hour: a full answer is kept for twelve hours.
		SEEN="$DATA/data-seen"
		now="$(date +%s)"
		key="" at=""
		[ -f "$SEEN" ] && { read -r at key < "$SEEN" || true; }
		if [ "$data" != yes ] && [ "$key" = "$since" ] && [[ "$at" =~ ^[0-9]+$ ]] && [ $((now - at)) -ge 0 ] && [ $((now - at)) -lt 43200 ]; then
			tail -n +2 "$SEEN"
			echo "  Looked up at $(date -d "@$at" +%H:%M 2>/dev/null || echo "an earlier run"). It looks again after twelve hours."
		else
			news=0 why=""
			: > "$tmp/seen"
			while IFS=$'\t' read -r what path; do
				[ -n "$path" ] || continue
				code="$(curl -sS --max-time 15 -o "$tmp/got" -w '%{http_code}' "$API?path=$path&since=$since&per_page=50" 2>/dev/null || true)"
				got="$(cat "$tmp/got" 2>/dev/null || true)"; rm -f "$tmp/got"
				if [ "${got:0:1}" != "[" ]; then
					case "$code" in 403|429) why="GitHub has had too many questions from here for now. Try again in an hour." ;; *) why="GitHub gave no answer. Try again later." ;; esac
					break
				fi
				last="$(grep -oE '"date": *"[^"]+"' <<<"$got" | grep -oE '[0-9]{4}-[0-9T:-]+Z' | sort | tail -n 1 || true)"
				if [ -z "$last" ]; then printf '  %-14s %s\n' "$what:" "nothing new"
				else
					n="$(grep -o '"comment_count"' <<<"$got" | wc -l)"
					[ "$n" -ge 50 ] && n="50 or more"
					printf '  %-14s %s\n' "$what:" "NEW, $n change$([ "$n" = 1 ] || echo s), the last on $(day "$last")"; news=1
				fi >> "$tmp/seen"
			done < <(grep -v -e '^#' -e '^since ' "$tmp/new/dev/data.txt" | tr -d '\r')
			if [ -n "$why" ]; then echo "  Not checked: $why Your addons are not affected."
			else
				[ $news = 0 ] || echo "  Ask Claude to look at what is new. Your addons stay as they are until then." >> "$tmp/seen"
				cat "$tmp/seen"
				{ echo "$now $since"; cat "$tmp/seen"; } > "$SEEN"
			fi
		fi
	fi
fi

# ---- this updater itself, and its icon
# A new updater may know of an addon that this one does not: then the next run by itself must not think that nothing is new
if [ -s "$tmp/new/update.sh" ] && ! cmp -s "$tmp/new/update.sh" "$SELF"; then rev=""; rm -f "$SEENREV"; fi
if [ -s "$tmp/new/update.sh" ]; then cp "$tmp/new/update.sh" "$SELF.new" && mv "$SELF.new" "$SELF"; fi
icon="system-software-update"
if [ -s "$tmp/new/art/updater.png" ]; then cp "$tmp/new/art/updater.png" "$DATA/updater.png" && icon="$DATA/updater.png"; fi
desk="$(command -v xdg-user-dir >/dev/null && xdg-user-dir DESKTOP || echo "$HOME/Desktop")"
for d in "${XDG_DATA_HOME:-$HOME/.local/share}/applications/light-addons.desktop" "$desk/light-addons.desktop"; do # made before it had its own picture
	if [ -f "$d" ] && [ ! -L "$d" ] && grep -q '^Icon=system-software-update$' "$d"; then sed -i "s|^Icon=system-software-update\$|Icon=$icon|" "$d" || true; fi
done
if [ "$install" = yes ]; then
	apps="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
	mkdir -p "$apps"
	cat > "$apps/light-addons.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Update Light addons
Comment=Gets the newest Light addons for World of Warcraft
Exec=bash -c "bash '$SELF'; echo; read -r -p 'Press Enter to close. '"
Icon=$icon
Terminal=true
Categories=Game;
EOF
	if [ -d "$desk" ] && [ "$desk" != "$HOME" ]; then cp "$apps/light-addons.desktop" "$desk/"; chmod +x "$desk/light-addons.desktop"; fi
	echo "The icon \"Update Light addons\" is ready."
fi

if [ -n "$rev" ]; then printf '%s\n' "$rev" > "$SEENREV"; fi
# ---- by itself: a timer of the desktop's own user, nothing for the whole computer
units="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
if [ "$auto" = yes ]; then
	if command -v systemctl >/dev/null; then
		mkdir -p "$units"
		printf '[Unit]\nDescription=Update Light addons\n\n[Service]\nType=oneshot\nExecStart=/usr/bin/env bash "%s" --quiet\n' "$SELF" > "$units/light-addons.service"
		printf '[Unit]\nDescription=Update Light addons now and then\n\n[Timer]\nOnStartupSec=2min\nOnUnitActiveSec=4h\n\n[Install]\nWantedBy=timers.target\n' > "$units/light-addons.timer"
		if systemctl --user daemon-reload && systemctl --user enable --now light-addons.timer >/dev/null 2>&1; then echo "It updates by itself from now on."
		else echo "Updating by itself could not be turned on. The icon still works."; fi
	else echo "Updating by itself needs systemd, which isn't here. The icon still works."; fi
elif [ "$auto" = no ]; then
	systemctl --user disable --now light-addons.timer >/dev/null 2>&1 || true
	rm -f "$units/light-addons.service" "$units/light-addons.timer"
	echo "It no longer updates by itself."
fi
if [ "$quiet" = yes ] && [ $changed -gt 0 ] && command -v notify-send >/dev/null; then
	if [ $restart = yes ]; then say="Is the game running? Close it and start it again."; else say="Is the game running? Click the sun button by the minimap, then Reload."; fi
	notify-send -a "Light addons" -i "$icon" "Light addons are updated" "$say" || true
fi

echo
if [ $changed -eq 0 ]; then echo "You already have the newest of everything."
elif [ $restart = yes ]; then echo "Done. If the game is running, close it and start it again: there are new files."
else echo "Done. If the game is running: click the sun button by the minimap, then Reload. Or type /reload in the chat."; fi
