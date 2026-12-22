# shellcheck shell=bash disable=SC2034
# Shared by install.sh and update.sh. Not meant to be run on its own.

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ -t 1 ]]; then
    RED=$'\e[38;2;232;71;95m' AMBER=$'\e[38;2;255;176;0m' DIM=$'\e[2m' BOLD=$'\e[1m' OFF=$'\e[0m'
else
    RED='' AMBER='' DIM='' BOLD='' OFF=''
fi

step() { printf '\n%s==>%s %s%s%s\n' "$RED" "$OFF" "$BOLD" "$*" "$OFF"; }
info() { printf '    %s\n' "$*"; }
warn() { printf '%s  ! %s%s\n' "$AMBER" "$*" "$OFF" >&2; }
die()  { warn "$*"; exit 1; }

# ask "Question?" -> true only for y/yes. No keyboard attached counts as no.
ask() {
    local answer=''
    read -r -p "    $1 [y/N] " answer || { echo; return 1; }
    [[ $answer =~ ^[Yy]([Ee][Ss])?$ ]]
}

# Files that never belong in the repo (or that only make sense on one machine)
EXCLUDES=(
    --exclude=.git --exclude='*.bak' --exclude='*.bak.*' --exclude='*.swp' --exclude='*~'
    --exclude=fish_variables --exclude=.netrwhist --exclude=node_modules
)

# Fills NAMES, IN_REPO and ON_DISK from configs.txt
load_configs() {
    NAMES=() IN_REPO=() ON_DISK=()
    local name repo_path disk_path
    while read -r name repo_path disk_path; do
        [[ -z $name || $name == \#* ]] && continue
        [[ -n $repo_path && -n $disk_path ]] || die "configs.txt: incomplete line for '$name'"
        NAMES+=("$name")
        IN_REPO+=("$REPO/$repo_path")
        ON_DISK+=("${disk_path/#\~/$HOME}")
    done < "$REPO/configs.txt"
}

# Package or service names from a list file, without comments
read_list() { sed 's/#.*//' "$1" | awk 'NF { print $1 }'; }

# True if both paths are really the same place (for example a symlink into the repo)
same_place() { [[ -e $1 && -e $2 && $(realpath "$1") == "$(realpath "$2")" ]]; }
