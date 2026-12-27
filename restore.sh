#!/bin/bash
# Put saved settings back.
#   ./restore.sh             the first backup: how things were before this project
#   ./restore.sh --list      show the backups
#   ./restore.sh NAME        a particular one
# Add --yes to skip the question. What is there now is backed up first.
set -euo pipefail
. "$(dirname "$(readlink -f "$0")")/scripts/system/lib.sh"

yes= name=
for a in "$@"; do
    case $a in
        --list) ls -1 "$BACKUPS" 2>/dev/null || echo "No backups yet"; exit ;;
        --yes) yes=1 ;;
        -*) sed -n '2,6s/^# \{0,1\}//p' "$0"; exit 2 ;;
        *) name=$a ;;
    esac
done
[ -n "$name" ] || name=$(find "$BACKUPS" -mindepth 1 -maxdepth 1 -printf '%f\n' 2>/dev/null | sort | head -n1)
src=$BACKUPS/$name
[ -n "$name" ] && [ -f "$src/files.tar.gz" ] || die "No such backup: ${name:-none found} (try --list)"

if [ -z "$yes" ]; then
    read -rp "Restore $name? Current settings are backed up first. [y/N] " a
    [[ $a == [yY]* ]] || exit 1
fi
say "Current settings saved in $("$REPO/backup.sh" before-restore)"
tar -C "$HOME" -xzf "$src/files.tar.gz"
while read -r f; do
    [ -z "$f" ] || rm -f -- "$HOME/$f"
done < "$src/absent.txt"
while IFS=$'\t' read -r k v; do
    [ -z "$v" ] || gsettings set org.gnome.desktop.interface "$k" "$v" || true
done < "$src/gsettings.tsv"
say "Restored $name. Packages were left installed."
say "Apply it with: ~/.config/hypr/scripts/reload   (cursor and prompt: next login)"
