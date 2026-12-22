#!/usr/bin/env bash
# Copy the current setup from this computer into the repo, then commit and push.
#
#   ./update.sh             copy, show what changed, ask before commit and push
#   ./update.sh --no-git    only copy
#   ./update.sh --dry-run   only show what would be copied

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/scripts/common.sh"

DRY=0 GIT=1
for arg in "$@"; do
    case $arg in
        --dry-run|-n) DRY=1 ;;
        --no-git)     GIT=0 ;;
        --help|-h)    sed -n '2,6s/^# \{0,1\}//p' "$0"; exit 0 ;;
        *)            die "Unknown option: $arg (try --help)" ;;
    esac
done

command -v rsync >/dev/null || die "rsync is missing. Install it with: sudo pacman -S rsync"
cd "$REPO"
(( GIT )) && [[ ! -d .git ]] && { warn "Not a git repo, so I will only copy."; GIT=0; }

if (( GIT && ! DRY )) && [[ -n $(git status --porcelain) ]]; then
    warn "The repo has changes that are not committed yet:"
    git status --short | head -20
    ask "Copying may overwrite them. Continue?" || exit 1
fi

# ── Configs ──────────────────────────────────────────────────
step "Copying configs"
load_configs
for i in "${!NAMES[@]}"; do
    name=${NAMES[i]} src=${ON_DISK[i]} dst=${IN_REPO[i]}

    if [[ ! -e $src ]]; then
        info "${DIM}$name: not on this computer, repo copy kept${OFF}"
        continue
    elif same_place "$src" "$dst"; then
        info "${DIM}$name: already linked to the repo${OFF}"
        continue
    elif [[ $src == */ && -z $(ls -A "$src") ]]; then
        warn "$name: $src is empty, repo copy kept"
        continue
    elif [[ ! -r $src ]]; then
        warn "$name: no permission to read $src, skipped"
        continue
    fi

    # -L stores the real files instead of links. --delete drops files you removed.
    options=(-rLpt --itemize-changes "${EXCLUDES[@]}")
    [[ $src == */ ]] && options+=(--delete)
    if (( DRY )); then options+=(--dry-run); else mkdir -p "$(dirname "$dst")"; fi

    if ! changes=$(rsync "${options[@]}" "$src" "$dst"); then
        warn "$name: some files could not be copied (broken links?), so nothing was removed from the repo copy"
    fi
    # Ignore lines where only a timestamp or permission differs
    changed=$(grep -cE '^(>f(\+|c|.s)|\*deleting)' <<< "$changes" || true)
    if (( changed )); then info "$name: $changed changed"; else info "${DIM}$name: no changes${OFF}"; fi
done

# ── Neovim CoC extensions ────────────────────────────────────
coc=$HOME/.config/coc/extensions/package.json
if (( ! DRY )) && [[ -f $coc ]] && command -v jq >/dev/null; then
    jq -r '.dependencies // {} | keys[]' "$coc" > packages/coc-extensions.txt
    info "CoC extensions: $(wc -l < packages/coc-extensions.txt) saved"
fi

# ── Packages you installed that are in no list ───────────────
if (( ! DRY )) && command -v pacman >/dev/null; then
    step "Checking packages"
    listed=$(for f in packages/{core,desktop,dev,apps,heavy,hardware-intel,hardware-amd}.txt; do read_list "$f"; done | sort -u)
    {
        echo "# Installed on this computer, but in no list. install.sh ignores this file."
        echo "# Move a name to core, desktop, dev, apps or heavy.txt to have it installed."
        comm -23 <(pacman -Qqe | sort -u) <(echo "$listed")
    } > packages/unlisted.txt
    info "$(read_list packages/unlisted.txt | wc -l) packages are in no list. See packages/unlisted.txt"
fi

(( DRY )) && { step "Dry run: nothing was copied"; exit 0; }
(( GIT )) || { step "Copied. Nothing was committed."; exit 0; }

# ── Git ──────────────────────────────────────────────────────
git add -A
if git diff --cached --quiet; then
    step "Everything is already up to date"
    exit 0
fi
step "Changes"
git --no-pager diff --cached --stat

# Look for things that must not end up on GitHub
secret='(api[_-]?key|secret|passw(or)?d|auth[_-]?token|access[_-]?token)["'\'']?[[:space:]]*[:= ][[:space:]]*["'\'']?[^[:space:]"'\'']{8,}|gh[pousr]_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9_-]{20,}|AKIA[A-Z0-9]{16}|PRIVATE KEY'
if found=$(git diff --cached -U0 --no-color | grep -E '^\+[^+]' | grep -iE "$secret"); then
    warn "These new lines look like passwords or keys:"
    cut -c1-60 <<< "$found" | head -10 | sed 's/^/      /'
    warn "Do not commit them unless you are sure they are harmless."
fi

if ! ask "Commit these changes?"; then
    git reset -q
    info "Not committed. The copied files are still in the repo folder."
    exit 0
fi
read -r -p "    Message [Update configs]: " message || true
git commit -q -m "${message:-Update configs}"
info "Committed"

if [[ -z $(git remote) ]]; then
    info "No remote set, so there is nothing to push to."
elif ask "Push to GitHub?"; then
    git push
fi
