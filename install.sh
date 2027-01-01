#!/bin/bash
# Install the desktop. Safe to run again: only what differs is changed.
#   ./install.sh                 packages, then settings
#   ./install.sh --check         only show what is missing or different
#   ./install.sh --diff          the same, with the differences
#   --no-packages   leave apt alone      --yes   do not ask
#   --reload        apply to the running session when done
set -euo pipefail
. "$(dirname "$(readlink -f "$0")")/scripts/system/lib.sh"

PACKAGES=(hyprland waybar mako-notifier rofi hyprlock hypridle swaybg grim slurp swappy wl-clipboard
    xdg-desktop-portal-hyprland hyprland-qtutils xwayland x11-xserver-utils dex jq libnotify-bin
    alacritty tmux starship btop fastfetch playerctl wireplumber pavucontrol blueman network-manager-gnome nwg-displays
    bluez python3-gi gir1.2-nm-1.0
    lxpolkit thunar qt6ct papirus-icon-theme bibata-cursor-theme fonts-inter)
GTK_VERSION=v6.5
GTK_SHA256=a81780fadfc432be0fc3d89c4ebb41aa28e4f032d42c36f9789c57dd10cfa41c
GTK_URL=https://github.com/lassekongo83/adw-gtk3/releases/download/$GTK_VERSION/adw-gtk3$GTK_VERSION.tar.xz
THEMES=${XDG_DATA_HOME:-$HOME/.local/share}/themes

check= diff= yes= packages=1 reload=
for a in "$@"; do
    case $a in
        --check) check=1 ;;
        --diff) check=1 diff=1 ;;
        --yes) yes=1 ;;
        --no-packages) packages= ;;
        --reload) reload=1 ;;
        *) sed -n '2,8s/^# \{0,1\}//p' "$0"; exit 2 ;;
    esac
done
[ "$(id -u)" -ne 0 ] || die "Run this as your own user, not root"
ask() {
    [ -n "$yes" ] && return
    local a
    read -rp "$1 [y/N] " a
    [[ $a == [yY]* ]]
}

# --- what is missing or different ---
missing=()
for p in "${PACKAGES[@]}"; do
    [ "$(dpkg-query -W -f='${db:Status-Status}' "$p" 2>/dev/null)" = installed ] || missing+=("$p")
done
changed=()
while IFS=$'\t' read -r src dst; do
    render "$src" | cmp -s - "$HOME/$dst" && continue
    changed+=("$src"$'\t'"$dst")
done < <(manifest)
hooks=()
grep -qF 'zsh/rice.zsh' "$HOME/.zshrc" 2>/dev/null || hooks+=(.zshrc)
grep -qF 'tmux/theme.conf' "$HOME/.tmux.conf" 2>/dev/null || hooks+=(.tmux.conf)
fonts=$(fc-list ':family=JetBrainsMono Nerd Font Propo' | head -n1)

[ ${#missing[@]} -eq 0 ] || say "Missing packages: ${missing[*]}"
[ -d "$THEMES/adw-gtk3-dark" ] || say "Missing theme: adw-gtk3 $GTK_VERSION"
[ -n "$fonts" ] || warn "Missing font: JetBrainsMono Nerd Font (https://www.nerdfonts.com), needed for the bar icons"
for c in "${changed[@]}"; do
    dst=${c#*$'\t'}
    if [ -e "$HOME/$dst" ]; then echo "   update  ~/$dst"; else echo "   new     ~/$dst"; fi
    [ -z "$diff" ] || render "${c%%$'\t'*}" | diff -u "$HOME/$dst" - 2>/dev/null | tail -n +3 || true
done
for h in "${hooks[@]}"; do echo "   add one line to ~/$h"; done
[ -z "$check" ] || exit 0

# --- packages ---
if [ -n "$packages" ] && [ ${#missing[@]} -gt 0 ]; then
    ask "Install ${#missing[@]} packages with apt?" || die "Stopped"
    sudo apt-get install -y --no-install-recommends "${missing[@]}"
fi

# --- GTK theme: pinned version, checked before it is unpacked ---
if [ ! -d "$THEMES/adw-gtk3-dark" ]; then
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    curl -fsSL "$GTK_URL" -o "$tmp/theme.tar.xz"
    echo "$GTK_SHA256  $tmp/theme.tar.xz" | sha256sum -c --quiet || die "The theme download does not match its checksum"
    mkdir -p "$THEMES"
    tar -C "$THEMES" -xJf "$tmp/theme.tar.xz"
    say "Installed adw-gtk3 $GTK_VERSION"
fi

# --- settings ---
if [ ${#changed[@]} -gt 0 ] || [ ${#hooks[@]} -gt 0 ]; then
    ask "Apply these changes? Everything is backed up first." || die "Stopped"
    say "Backup: $("$REPO/backup.sh" before-install)"
    for c in "${changed[@]}"; do
        src=${c%%$'\t'*} dst=$HOME/${c#*$'\t'}
        mkdir -p "$(dirname "$dst")"
        render "$src" > "$dst.new"
        chmod --reference="$REPO/$src" "$dst.new"
        mv -f "$dst.new" "$dst" # a running program never sees half a file
    done
    for h in "${hooks[@]}"; do
        case $h in
            .zshrc) line='[ -r ~/.config/zsh/rice.zsh ] && source ~/.config/zsh/rice.zsh' ;;
            .tmux.conf) line='source-file -q ~/.config/tmux/theme.conf' ;;
        esac
        printf '\n%s\n%s\n' "$MARK" "$line" >> "$HOME/$h"
    done
else
    say "Settings are up to date"
fi

# --- this machine: written once, then yours ---
hypr=$HOME/.config/hypr/conf.d/machine.conf
if [ ! -e "$hypr" ]; then
    mkdir -p "$(dirname "$hypr")"
    touch "$HOME/.config/hypr/"{monitors,workspaces}.conf
    {
        echo "# This machine only. install.sh never changes this file again."
        echo "# Positions, rates, on and off: saved by the Display menu (Super+Shift+C) in these two files."
        echo "source = ~/.config/hypr/monitors.conf"
        echo "source = ~/.config/hypr/workspaces.conf"
        x=0 ws=1
        # the kernel's names for connected screens are the ones Hyprland uses
        for d in $(grep -l '^connected' /sys/class/drm/card*-*/status 2>/dev/null | grep -v eDP) \
            $(grep -l '^connected' /sys/class/drm/card*-eDP*/status 2>/dev/null); do
            d=${d%/status} name=${d##*/card}
            name=${name#*-}
            echo "monitor = $name, preferred, ${x}x0, 1" >> "$HOME/.config/hypr/monitors.conf"
            echo "workspace = $ws, monitor:$name, default:true"
            width=$(head -n1 "$d/modes")
            x=$((x + ${width%%x*})) ws=$((ws + 1))
        done
    } > "$hypr"
    say "Wrote $hypr"
fi
# Ubuntu starts these with every graphical session; Hyprland's own script does it here.
systemctl --user mask waybar.service hypridle.service mako.service >/dev/null 2>&1 || true

# --- wallpaper: only if none is chosen yet ---
if [ ! -s "$HOME/.config/hypr/wallpaper" ]; then
    paper=$HOME/Pictures/Wallpapers/wallhaven-9oelqx.png
    mkdir -p "${paper%/*}" "$HOME/.config/hypr"
    [ -e "$paper" ] || cp "$REPO/wallpapers/wallhaven-9oelqx.png" "$paper"
    echo "$paper" > "$HOME/.config/hypr/wallpaper"
fi

# --- settings kept in databases or rewritten by their program ---
gset() { gsettings set org.gnome.desktop.interface "$1" "$2" 2>/dev/null || warn "gsettings: could not set $1"; }
gset gtk-theme adw-gtk3-dark
gset icon-theme Papirus-Dark
gset cursor-theme Bibata-Modern-Classic
gset cursor-size 30
gset font-name 'Inter 10'
gset monospace-font-name 'JetBrainsMono Nerd Font 10'
gset color-scheme prefer-dark
# The bar has its own Bluetooth icon. Blueman stays for its pairing prompts, without a tray icon.
# ShowConnected has to go as well: it loads the icon again at every login.
for plugin in StatusIcon ShowConnected; do
    plugins=$(gsettings get org.blueman.general plugin-list 2>/dev/null || true)
    case $plugins in
        "" | *"'!$plugin'"*) ;;
        "@as []" | "[]") gsettings set org.blueman.general plugin-list "['!$plugin']" ;;
        *) gsettings set org.blueman.general plugin-list "${plugins%]}, '!$plugin']" ;;
    esac
done
btop=$HOME/.config/btop/btop.conf
if [ -f "$btop" ] && ! pgrep -xu "$(id -u)" btop >/dev/null; then
    sed -i 's/^color_theme = .*/color_theme = "vantablack"/' "$btop"
fi

if [ -n "$reload" ]; then
    "$HOME/.config/hypr/scripts/reload"
    say "Done and applied. The cursor, and the prompt in open terminals, change at the next login."
else
    say "Done. Apply it with: ~/.config/hypr/scripts/reload"
fi
