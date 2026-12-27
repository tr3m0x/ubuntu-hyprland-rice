#!/bin/bash
# Save every file this project manages. Usage: ./backup.sh [LABEL]
# Prints the folder it wrote. Undo with ./restore.sh.
set -euo pipefail
. "$(dirname "$(readlink -f "$0")")/scripts/system/lib.sh"

dir=$BACKUPS/$(date +%Y-%m-%d_%H%M%S)${1:+-${1//[^A-Za-z0-9_-]/_}}
mkdir -p "$dir"
chmod 700 "$STATE" "$dir"

have=()
: > "$dir/absent.txt" # did not exist: restore.sh removes them again
while read -r f; do
    if [ -e "$HOME/$f" ]; then have+=("$f"); else echo "$f" >> "$dir/absent.txt"; fi
done < <({ manifest | cut -f2; edited; } | sort -u)
tar -C "$HOME" -czf "$dir/files.tar.gz" -- "${have[@]}"

for k in gtk-theme icon-theme cursor-theme cursor-size font-name monospace-font-name color-scheme; do
    printf '%s\t%s\n' "$k" "$(gsettings get org.gnome.desktop.interface "$k" 2>/dev/null)"
done > "$dir/gsettings.tsv"
echo "$dir"
