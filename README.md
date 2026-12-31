# Arch + Hyprland + CachyOS.

The goal of these dotfiles is maximum performance and greatest customization.

[![OS](https://img.shields.io/badge/OS-Arch%20Linux-blue?logo=arch-linux)](https://archlinux.org)
[![WM](https://img.shields.io/badge/WM-Hyprland-blue?logo=hyprland)](https://hyprland.org)
[![Kernel](https://img.shields.io/badge/Kernel-Linux--CachyOS-green)](https://cachyos.org)

![Desktop](.github/assets/img-1.png)
![Desktop](.github/assets/img-2.png)
![Desktop](.github/assets/img-3.png)
---

## Stack

### Core

| Role           | Tool                |
| -------------- | ------------------- |
| kernel iso     | Arch Linux          |
| Kernel         | Linux-cachyos       |
| Repos          | CachyOS             |
| Window Manager | Hyprland            |
| Network        | iwd + Knot Resolver |
| Launcher       | Anyrun              |
| Status bar     | Ironbar             |
| Notifications  | swaync              |
| Login Manager  | greetd + regreet    |
| Power menu     | wlogout             |

### TUIs

| Role           | Tool     |
| -------------- | -------- |
| Terminal       | Kitty    |
|                | Starship |
| Shell 1        | Nushell  |
| Shell 2        | zsh      |
| Editor         | Lazyvim  |
| File Manager 1 | Yazi     |
| Music          | ncmpcpp  |
| Bluetooth      | bluetui  |

### GUIs

| Role           | Tool           |
| -------------- | -------------- |
| File Manager 1 | Nautilus       |
| File Manager 2 | spacedrive     |
| Editor         | zed editor     |
| Browser 1      | Helium Browser |
| Browser 2      | Zen Browser    |

---

## Install

### Enable & Connect to the network

```sh
ip addr

sudo ip link set wlan0 up
sudo ip link set enp0s3 up

sudo systemctl enable --now iwd
iwctl station wlan0 connect "SSID"

sudo dhcpcd
```

### Clone and run

```sh
git clone https://github.com/fuis18/dotfiles.git

```

Edit /etc/knot-resolver/config.yaml for your dns

```sh
sudo bash dotfiles/setup.sh
sudo zsh dotfiles/post.sh
```

> For full disk partitioning and bootloader setup, see [SETUP.md](./SETUP.md).

## Greeter (greetd + regreet + cage)

By default the greeter runs inside **pacman's stock cage** (`/usr/bin/cage`) —
nothing extra is compiled during install. An **optional patched cage** lives in
`/usr/local/bin/cage` (pacman's cage stays untouched, so package updates never break it).

| Piece                              | Role                                                                                                     |
| ---------------------------------- | -------------------------------------------------------------------------------------------------------- |
| `etc/greetd/config.toml`           | greetd config: just runs the wrapper below                                                               |
| `etc/greetd/start-greeter`         | dbus session + cage + regreet, auto-detects `/usr/local/bin/cage`, sets `CAGE_FORCE_MODE`, logs          |
| `build/cage/build.sh`              | optional enable step: downloads cage 0.3.1, applies the patch, builds, installs to `/usr/local/bin/cage` |
| `build/cage/force-1920x1080.patch` | makes cage honour `CAGE_FORCE_MODE=WxH@Hz` (or `off`)                                                    |

### Optional: patched cage fix

**When you need it**: panels whose EDID preferred mode doesn't match the Hyprland
session resolution. On the eDP panel the preferred mode is `1366x768@60`, and cage
upstream always picks the preferred mode — so the greeter rendered at 1366x768 while
Hyprland runs at `1920x1080`, making the whole greeter UI look ~41% larger. The patch
forces a custom mode that i915 scales to the panel, the same path Hyprland uses.
Laptops whose panel already prefers the right mode don't need this.

**Enable / disable** (one command each, no file editing):

```sh
sudo sh build/cage/build.sh    # enable: builds and installs /usr/local/bin/cage
sudo rm /usr/local/bin/cage    # disable: fall back to stock cage
sudo systemctl restart greetd  # apply (see note below)
```

`start-greeter` auto-detects `/usr/local/bin/cage`: if present it runs the patched
cage with `CAGE_FORCE_MODE=1920x1080@60`, otherwise it runs stock `/usr/bin/cage`.
To use a different mode, edit the default in `etc/greetd/start-greeter` (values:
`WxH@Hz` or `off`). Building needs the usual toolchain (meson, ninja, wlroots headers).

**Cursor size**: the greeter uses `cursor-size=42` because GTK4 draws the cursor at
`1024 / cursor_theme_size` px (42 → ≈24 px, matching the desktop). That value is read
by the settings portal from `/var/lib/greetd/.config`, so the `greeter` user's home in
`/etc/passwd` must be `/var/lib/greetd` — `install/system-1.sh` enforces it.

**greetd runs `command` as `exec <command>`**: a `VAR=x ...` prefix in `config.toml`
would be taken as the binary and the greeter never starts. Keep all setup inside
`start-greeter` instead.

**After changing `config.toml` or `start-greeter`**: `sudo systemctl restart greetd`
(config is read only at startup). With `vt = 1` a restart steals VT1 from a running
session — cleaner to just reboot.

**Verify**:

```sh
tail -f /var/log/greetd/greeter.log   # with the fix: "Modo forzado 1920x1080@60 aplicado en eDP-1"
                                      # without it: no such line (stock cage, preferred mode)
```

## TODO

- Ironbar to AGS
- Arch to Boruin (s6 & 66)
- config niri
