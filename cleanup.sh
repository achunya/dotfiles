#!/usr/bin/env bash
# Remove packages this setup does not need from this computer.
#
#   ./cleanup.sh
#
# Asks about each group. pacman then lists everything it would remove and asks
# again, so read that list before you say yes. install.sh never runs this.

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/scripts/common.sh"
(( EUID != 0 )) || die "Run this as your normal user, not root."
command -v pacman >/dev/null || die "This needs Arch Linux (pacman not found)"

LEFTOVERS=(
    paru-debug              # debug files for an old paru
    bluez-deprecated-tools  # replaced by bluez-utils
    wireless_tools          # replaced by iw
    swaync                  # mako shows the notifications now
)
# Kept on purpose: nautilus, xdg-desktop-portal-gnome and gnome-keyring (niri uses
# them), papers and loupe (viewers), gnome-disk-utility, gnome-calculator
GNOME=(
    gdm gnome-shell gnome-session gnome-settings-daemon gnome-control-center
    gnome-remote-desktop gnome-software gnome-tour gnome-tweaks gnome-user-docs
    gnome-user-share gnome-backgrounds gnome-color-manager gnome-console gnome-logs
    gnome-calendar gnome-characters gnome-clocks gnome-connections gnome-contacts
    gnome-font-viewer gnome-maps gnome-music gnome-text-editor gnome-weather
    baobab decibels epiphany evince orca rygel showtime simple-scan snapshot sushi yelp
)

# Print the given packages that are installed
installed() { comm -12 <(printf '%s\n' "$@" | sort -u) <(pacman -Qq | sort -u); }

remove() {
    local pkgs=()
    mapfile -t pkgs < <(installed "$@")
    (( ${#pkgs[@]} )) || { info "None of these are installed"; return 0; }
    sudo pacman -Rns "${pkgs[@]}" || warn "Nothing was removed (you said no, or another package needs one of these)"
}

step "Protecting what the setup needs"
# Marked as wanted, they cannot disappear as a leftover of something else
listed=()
for f in core desktop dev apps heavy hardware-intel hardware-amd; do
    mapfile -t -O "${#listed[@]}" listed < <(read_list "$REPO/packages/$f.txt")
done
mapfile -t keep < <(installed "${listed[@]}")
(( ${#keep[@]} )) || die "None of the listed packages are installed. Run ./install.sh first."
sudo pacman -D --asexplicit "${keep[@]}" >/dev/null
info "${#keep[@]} packages marked as wanted"

step "Leftovers"
info "${LEFTOVERS[*]}"
if ask "Remove these?"; then remove "${LEFTOVERS[@]}"; fi

step "CUDA (NVIDIA only, several GB)"
if [[ -z $(installed cuda) ]]; then
    info "Not installed"
elif grep -qi 0x10de /sys/bus/pci/devices/*/vendor 2>/dev/null; then
    info "This computer has an NVIDIA card, so I left it alone"
elif ask "There is no NVIDIA card here. Remove CUDA?"; then
    remove cuda
fi

step "The GNOME desktop and its apps"
login=$(basename "$(readlink /etc/systemd/system/display-manager.service || true)")
if [[ -z $(installed gnome-shell) ]]; then
    info "Not installed"
elif [[ $login == gdm* ]]; then
    warn "GDM is your login screen, so I left GNOME alone. To switch to ly first:"
    info "  sudo systemctl disable gdm.service getty@tty2.service"
    info "  sudo systemctl enable ly@tty2.service"
    info "Restart, check that you can log in to niri, then run this again."
elif [[ ${XDG_CURRENT_DESKTOP:-} == *GNOME* ]]; then
    warn "You are using GNOME right now. Log in to niri and run this again."
else
    info "Only say yes if you never log in to GNOME."
    if ask "Remove GNOME?"; then remove "${GNOME[@]}"; fi
fi

step "Packages nothing needs any more"
mapfile -t orphans < <(pacman -Qdtq || true)
if (( ${#orphans[@]} )); then
    info "${orphans[*]}"
    if ask "Remove these?"; then remove "${orphans[@]}"; fi
else
    info "None"
fi
step "Done"
