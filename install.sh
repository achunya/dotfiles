#!/usr/bin/env bash
# Set up a fresh Arch Linux install, or put single configs back.
#
#   ./install.sh                    everything (asks about big package groups)
#   ./install.sh --configs          only configs and theme, no packages
#   ./install.sh --configs fish     only the named configs (see configs.txt)
#   ./install.sh --packages         only packages and services
#   ./install.sh --dry-run          show what would happen, change nothing
#
# Existing configs are backed up to ~/.dotfiles-backup first.

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/scripts/common.sh"

DO_PACKAGES=1 DO_CONFIGS=1 DRY=0 ONLY=()
while (( $# )); do
    case $1 in
        --configs)
            DO_PACKAGES=0
            while [[ ${2:-} && ${2:-} != -* ]]; do ONLY+=("$2"); shift; done ;;
        --packages)   DO_CONFIGS=0 ;;
        --dry-run|-n) DRY=1 ;;
        --help|-h)    sed -n '2,10s/^# \{0,1\}//p' "$0"; exit 0 ;;
        *)            die "Unknown option: $1 (try --help)" ;;
    esac
    shift
done
(( DO_PACKAGES || DO_CONFIGS )) || die "Use --configs or --packages, not both"
(( EUID != 0 )) || die "Run this as your normal user, not root. It asks for sudo when needed."

FAILED=()
BACKUP="$HOME/.dotfiles-backup/$(date +%Y-%m-%d_%H-%M-%S)"

# Run a command, or only print it in a dry run
run() {
    if (( DRY )); then info "${DIM}would run: $*${OFF}"; else "$@"; fi
}
# Run something optional: a failure is noted, not fatal
try() {
    local what=$1; shift
    run "$@" || { warn "$what failed"; FAILED+=("$what"); }
}

# ── Packages ─────────────────────────────────────────────────
install_group() {
    local file=$1 pkgs=() pkg
    mapfile -t pkgs < <(read_list "$file")
    (( ${#pkgs[@]} )) || return 0
    step "Installing $(basename "$file" .txt) (${#pkgs[@]} packages)"
    if (( DRY )); then info "${DIM}${pkgs[*]}${OFF}"; return; fi

    local flags=(-S --needed --noconfirm --skipreview --sudoloop)
    paru "${flags[@]}" "${pkgs[@]}" && return
    # One renamed or broken package must not stop the rest
    warn "The group failed, so I am trying the packages one by one"
    for pkg in "${pkgs[@]}"; do
        paru "${flags[@]}" "$pkg" || FAILED+=("package $pkg")
    done
}

enable_multilib() {
    grep -qE '^\[multilib\]' /etc/pacman.conf && return
    info "Turning on the multilib repo for Steam (backup: /etc/pacman.conf.bak)"
    run sudo sed -i.bak '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
    run sudo pacman -Syu --noconfirm
}

install_packages() {
    command -v pacman >/dev/null || die "This needs Arch Linux (pacman not found)"

    # Ask everything first, so the rest can run alone
    step "Which optional packages do you want?"
    local groups=(core desktop) gpu=''
    ask "Programming tools (dev.txt)?"                            && groups+=(dev)
    ask "Everyday apps and games (apps.txt)?"                     && groups+=(apps)
    ask "Big apps: Blender, LaTeX, virtual machines (heavy.txt)?" && groups+=(heavy)

    step "Updating the system"
    run sudo pacman -Syu --needed --noconfirm base-devel git curl rsync

    if ! command -v paru >/dev/null; then
        step "Building paru (the AUR helper)"
        if (( DRY )); then
            info "${DIM}would build paru from the AUR${OFF}"
        else
            local build; build=$(mktemp -d)
            git clone --depth 1 https://aur.archlinux.org/paru.git "$build/paru"
            (cd "$build/paru" && makepkg -si --noconfirm)
            rm -rf "$build"
        fi
    fi

    case $(awk -F': ' '/^vendor_id/ { print $2; exit }' /proc/cpuinfo) in
        GenuineIntel) gpu=intel;  install_group "$REPO/packages/hardware-intel.txt" ;;
        AuthenticAMD) gpu=radeon; install_group "$REPO/packages/hardware-amd.txt" ;;
        *)            warn "Unknown CPU, so I skipped the hardware packages" ;;
    esac

    local group
    for group in "${groups[@]}"; do
        if [[ $group == apps ]]; then
            enable_multilib
            # Chosen here so that steam does not pick a driver for another card
            [[ -n $gpu ]] && try "32-bit graphics driver" sudo pacman -S --needed --noconfirm "lib32-vulkan-$gpu"
        fi
        install_group "$REPO/packages/$group.txt"
    done
}

# ── Configs ──────────────────────────────────────────────────
install_configs() {
    step "Installing configs"
    command -v rsync >/dev/null || die "rsync is missing. Install it with: sudo pacman -S rsync"
    load_configs

    local want i name src dst sudo
    for want in "${ONLY[@]}"; do
        [[ " ${NAMES[*]} " == *" $want "* ]] || die "'$want' is not in configs.txt"
    done

    for i in "${!NAMES[@]}"; do
        name=${NAMES[i]} src=${IN_REPO[i]} dst=${ON_DISK[i]} sudo=()
        [[ ${#ONLY[@]} -eq 0 || " ${ONLY[*]} " == *" $name "* ]] || continue
        if [[ ! -e $src ]]; then
            info "${DIM}$name: not in the repo yet, skipped${OFF}"
            continue
        elif same_place "$src" "$dst"; then
            info "${DIM}$name: already linked to the repo${OFF}"
            continue
        fi
        [[ $dst == "$HOME"/* ]] || sudo=(sudo)
        if (( DRY )); then info "${DIM}$name: would copy to $dst${OFF}"; continue; fi

        if [[ -e $dst ]]; then
            mkdir -p "$BACKUP/$name"
            # -L keeps the real content if the old config was a link
            cp -rL "$dst" "$BACKUP/$name/" || warn "$name: backup is incomplete (broken links?)"
        fi
        "${sudo[@]}" mkdir -p "$(dirname "$dst")"
        "${sudo[@]}" rsync -rlpt "${EXCLUDES[@]}" "$src" "$dst"
        info "$name"
    done
    if [[ -d $BACKUP ]]; then info "Old configs are in $BACKUP"; fi
}

# ── Things that are not plain files ──────────────────────────
set_gnome() {
    command -v gsettings >/dev/null || return 0
    # On a text console there is no session bus yet, so start one
    local bus=()
    [[ -n ${DBUS_SESSION_BUS_ADDRESS:-} ]] || bus=(dbus-run-session --)
    try "setting $1" "${bus[@]}" gsettings set org.gnome.desktop.interface "$1" "$2"
}

install_theme() {
    step "Setting icons, cursor and dark mode"
    if [[ -d /usr/share/icons/Papirus ]]; then
        command -v papirus-folders >/dev/null && try "red folders" papirus-folders -C red --theme Papirus-Dark
        try "crimson icons" python3 "$REPO/scripts/crimson-icons.py"
    else
        warn "Papirus is not installed, so I skipped the icons"
    fi
    set_gnome icon-theme   Papirus-Dark
    set_gnome cursor-theme Bibata-Modern-Ice
    set_gnome cursor-size  22
    set_gnome gtk-theme    Adwaita-dark
    set_gnome color-scheme prefer-dark
}

install_nvim_plugins() {
    command -v nvim >/dev/null || return 0
    step "Installing Neovim plugins"
    local plug="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site/autoload/plug.vim" coc=()
    [[ -f $plug ]] || try "vim-plug download" curl -fsSLo "$plug" --create-dirs \
        https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
    (( DRY )) || [[ -f $plug ]] || return 0  # already noted as failed
    try "Neovim plugins" nvim --headless +'PlugInstall --sync' +qa
    if [[ -f $REPO/packages/coc-extensions.txt ]]; then
        mapfile -t coc < <(read_list "$REPO/packages/coc-extensions.txt")
        (( ${#coc[@]} )) && try "CoC extensions" nvim --headless +"CocInstall -sync ${coc[*]}" +qa
    fi
    echo
}

enable_services() {
    step "Turning on services"
    local service manager
    while read -r service; do
        if ! systemctl cat "$service" &>/dev/null; then
            info "${DIM}$service: not installed, skipped${OFF}"
            continue
        fi
        if [[ $service == ly@* ]]; then
            manager=$(basename "$(readlink /etc/systemd/system/display-manager.service || true)")
            if [[ -n $manager && $manager != ly@* ]]; then
                info "ly: skipped, because $manager is already your login screen"
                continue
            fi
            # ly needs that console for itself
            try "disabling getty@${service#ly@}" sudo systemctl disable "getty@${service#ly@}"
        fi
        try "$service" sudo systemctl enable "$service"
    done < <(read_list "$REPO/packages/services.txt")
}

# ── Go ───────────────────────────────────────────────────────
(( DO_PACKAGES )) && install_packages
(( DO_CONFIGS )) && install_configs
if (( DO_CONFIGS )) && [[ ${#ONLY[@]} -eq 0 ]]; then
    install_theme
    install_nvim_plugins
fi
(( DO_PACKAGES )) && enable_services

if (( ${#FAILED[@]} )); then
    step "Finished, but these did not work:"
    printf '    - %s\n' "${FAILED[@]}"
    exit 1
fi
step "Done"
if (( DO_PACKAGES && ! DRY )); then info "Restart the computer to start using it."; fi
