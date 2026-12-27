# shellcheck shell=bash
# Shared by install.sh, backup.sh and restore.sh.
REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
STATE=${XDG_STATE_HOME:-$HOME/.local/state}/ubuntu-hyprland-rice
BACKUPS=$STATE/backups
MARK="# ubuntu-hyprland-rice"

say() { printf '\033[1;34m::\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }
die() { warn "$*"; exit 1; }

# "file in the repo<TAB>path under $HOME", one per line.
manifest() {
    local f
    cd "$REPO" || return
    while read -r f; do
        case $f in
            config/*/conf.d/*) ;; # per machine, see install.sh
            config/starship/*) printf '%s\t%s\n' "$f" .config/starship.toml ;;
            config/*) printf '%s\t%s\n' "$f" ".$f" ;;
            home/*) printf '%s\t%s\n' "$f" "${f#home/}" ;;
        esac
    done < <(find config home -type f ! -name '*.pyc' | sort)
    printf '%s\t%s\n' scripts/utilities/panel-tun .local/bin/panel-tun
}

# Files changed in place rather than replaced; saved in backups too.
edited() {
    printf '%s\n' .zshrc .tmux.conf .config/btop/btop.conf \
        .config/hypr/conf.d/machine.conf .config/hypr/wallpaper .config/hypr/lock-wallpaper
}

# A repo file as it should be installed: @HOME@ becomes the home folder.
render() { sed "s#@HOME@#$HOME#g" "$REPO/$1"; }
