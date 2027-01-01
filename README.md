# Ubuntu Hyprland desktop

A plain black, white and grey Hyprland desktop for Ubuntu 26.04. The bar,
notifications and menus follow [Omarchy](https://github.com/basecamp/omarchy) 3
in its Vantablack theme.

![Desktop](screenshots/desktop.png)
![Bar](screenshots/waybar.png)
![Power menu](screenshots/powermenu.png)

| Part | Tool | Where |
|---|---|---|
| Windows | Hyprland 0.53 | `config/hypr/hyprland.conf` |
| Bar | Waybar | `config/waybar/` |
| Notifications | Mako | `config/mako/` |
| Menus | Rofi | `config/rofi/omarchy.rasi` |
| Wi-Fi menu | [networkmanager-dmenu](https://github.com/firecat53/networkmanager-dmenu) | `config/networkmanager-dmenu/config.ini` |
| Bluetooth menu | [rofi-bluetooth](https://github.com/nickclyde/rofi-bluetooth) | `config/waybar/bars.json` |
| Lock, idle | hyprlock, hypridle | `config/hypr/` |
| Screenshots | grim, slurp, swappy | `config/hypr/scripts/screenshot` |
| Terminal | Alacritty, tmux, Starship, fastfetch | `config/{alacritty,tmux,starship,zsh,fastfetch}/` |
| Apps | adw-gtk3, qt6ct, Papirus, Bibata | `config/{gtk-3.0,gtk-4.0,qt6ct}/` |

`config/waybar/omarchy/` and `config/mako/core.ini` are Omarchy's own files. Local
changes to the bar are in `config/waybar/bars.json` and `style.css`. The menu rebuilds
Omarchy's in Rofi, as Ubuntu does not package Walker.

Shortcuts: [docs/keybindings.md](docs/keybindings.md), or press `Super+K`.
Colours: [docs/palette.md](docs/palette.md).

## Install

```sh
./install.sh --check     # what is missing or different; changes nothing
./install.sh             # asks before installing packages and before writing
./install.sh --reload    # also apply to the running session
```

Safe to run again: it only touches what differs, and saves a backup first. Other
options: `--diff`, `--yes`, `--no-packages`. Then choose **Hyprland** at the login screen.

Install [JetBrainsMono Nerd Font](https://www.nerdfonts.com) yourself, into
`~/.local/share/fonts`. adw-gtk3 is downloaded at a pinned version and checksum.
Ubuntu's own `waybar`, `hypridle` and `mako` user services are masked, as they would
start second copies.

`Super+B` opens Google Chrome and `Super+V` Zed: change them in `hyprland.conf`.

## Layout

```
install.sh  backup.sh  restore.sh
config/     copied to ~/.config (starship.toml goes to its root)
home/       copied to ~
scripts/    installer functions, launcher clean-up, VPN address
wallpapers/ the default wallpaper, used if you have not chosen one
docs/  screenshots/
```

Files are **copied**, not linked: edit here, then run `./install.sh --reload`.
`~/.zshrc` and `~/.tmux.conf` stay yours: one marked line is added to each.

Never overwritten: `~/.config/hypr/conf.d/machine.conf` (screens, written on first
install) and `~/.config/hypr/wallpaper` (the chosen picture).

## Scripts

In `~/.config/hypr/scripts/` unless noted.

| Script | Does |
|---|---|
| `session` | starts everything once, at login |
| `bar` | full bar on the external screen (or the only one), a small one elsewhere |
| `display` | refresh rates, and [nwg-displays](https://github.com/nwg-piotr/nwg-displays) for positions, on and off; goes back unless confirmed (`Super+Shift+C`) |
| `reload` | config, bar and wallpaper again (`Super+Shift+R`) |
| `powermenu`, `notifications`, `clipboard`, `keys` | menus |
| `volume`, `brightness` | change it and show the level |
| `lock`, `screenshot`, `tabs`, `focus-mode`, `battery-warn` | as named |
| `wallpaper` | pick a wallpaper (`Super+Shift+W`) |
| `~/.local/bin/panel-tun` | VPN address for the bar |
| `scripts/system/hide-apps` | hides duplicate and broken launcher entries |

## Restore

```sh
./restore.sh --list      # backups, in ~/.local/state/ubuntu-hyprland-rice/backups
./restore.sh NAME        # a particular one; without a name, the oldest
```

## Troubleshooting

| Problem | Try |
|---|---|
| Bar missing | `Super+Shift+R`; then run `~/.config/hypr/scripts/bar` in a terminal |
| Icons are boxes | install the Nerd Font |
| Config error | `hyprctl configerrors` |
| No notifications | do not disturb may be on: `Super+Shift+N` |
| Session does not start | pick another session, read `~/.cache/hyprland/` |

## Credits

Wallpaper: [wallhaven 9oelqx](https://wallhaven.cc/w/9oelqx), art from the game Phantom Blade Zero;
it belongs to its owners. Bar, notifications and menu look: Omarchy (MIT).
Wi-Fi menu: networkmanager-dmenu (MIT). Bluetooth menu: rofi-bluetooth (GPL-3.0, one
change noted in the file). Their licences are in `docs/licenses/`.
