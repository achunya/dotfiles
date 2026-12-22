# My Arch Linux dotfiles

niri, Waybar, fuzzel, mako, foot, fish, Zellij and Neovim in one crimson theme.

## New computer

Install Arch first (with `archinstall`, for example), log in as your normal user, then:

```bash
sudo pacman -Syu --needed git
git clone https://github.com/achunya/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

It asks about the big package groups at the start, then runs on its own. Restart when it is done.
Old configs are backed up to `~/.dotfiles-backup`. To see what it would do first: `./install.sh --dry-run`

## Saving changes

After changing a config on your computer:

```bash
cd ~/dotfiles
./update.sh
```

It copies your live configs here, shows what changed, and asks before it commits and pushes.

## Putting configs back

```bash
./install.sh --configs              # all configs and the theme, no packages
./install.sh --configs fish waybar  # only these
```

## Removing packages you do not need

```bash
./cleanup.sh
```

It asks about each group (leftovers, CUDA, GNOME), and pacman shows the full list before anything goes.

## What is where

| Path | What it is |
|---|---|
| `configs.txt` | Which configs are saved, and where they live. Add a line to add an app. |
| `packages/core.txt`, `desktop.txt` | Always installed |
| `packages/hardware-*.txt` | Picked by CPU |
| `packages/dev.txt`, `apps.txt`, `heavy.txt` | `install.sh` asks about each |
| `packages/services.txt` | Services that get turned on |
| `packages/unlisted.txt` | Written by `update.sh`: installed here, but in no list |
| `scripts/crimson-icons.py` | Makes the red app icons for fuzzel. Run again after Papirus updates. |

## Not included

- Kernel, bootloader and NVIDIA drivers: they depend on the computer.
- Packet Tracer: Cisco needs you to download the file yourself, then `paru -S packettracer`.
- Passwords, SSH keys and logins. Never put them here.

After installing, if you need them:

```bash
sudo ufw enable                                  # firewall
sudo usermod -aG docker,libvirt,wireshark $USER  # use these without sudo
gh auth login                                    # push to GitHub
```

`docker` group members can get full root access, so leave it out if you share the computer.
