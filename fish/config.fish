# ~/.config/fish/config.fish

# ── PATH ──────────────────────────────────────────────────────
fish_add_path --global $HOME/opt/bupc/bin
fish_add_path --global --append $HOME/.config/emacs/bin

# Everything below is for interactive shells only
status is-interactive; or return

# ── Python venv ───────────────────────────────────────────────
# Turn it on with `va`. The prompt below shows the venv name,
# so stop activate.fish adding its own
set -gx VIRTUAL_ENV_DISABLE_PROMPT 1

# ── Colors ────────────────────────────────────────────────────
set -g fish_greeting
set -g crimson DC143C # change this one value to re-tint everything

set -g fish_color_command $crimson
set -g fish_color_keyword $crimson --bold
set -g fish_color_param normal
set -g fish_color_option E8909C
set -g fish_color_quote E6B99A
set -g fish_color_redirection E8909C
set -g fish_color_operator E8909C
set -g fish_color_end E8909C
set -g fish_color_comment 7A6A6D
set -g fish_color_autosuggestion 7A6A6D
set -g fish_color_error FFB000 --underline # amber, so typos stand out from crimson
set -g fish_color_search_match --background=5C0A1A
set -g fish_color_selection --background=5C0A1A
set -g fish_pager_color_prefix $crimson --bold
set -g fish_pager_color_progress $crimson
set -g fish_pager_color_selected_background --background=5C0A1A

# ── Prompt ────────────────────────────────────────────────────
function fish_prompt
    # user@host only over SSH
    if set -q SSH_TTY
        set_color $crimson --bold
        echo -n "$USER@"(prompt_hostname)" "
        set_color normal
    end

    if set -q VIRTUAL_ENV
        set_color 7A6A6D
        echo -n "("(path basename $VIRTUAL_ENV)") "
    end

    set_color $crimson
    echo -n (prompt_pwd --dir-length=0)

    set_color brwhite
    fish_is_root_user; and echo -n ' # '; or echo -n ' % '
    set_color normal
end

# ── Vi mode ───────────────────────────────────────────────────
set -g fish_key_bindings fish_vi_key_bindings

# Cursor shape shows the mode, so hide the [I]/[N] text
function fish_mode_prompt
end
set -g fish_cursor_default block
set -g fish_cursor_insert line
set -g fish_cursor_replace_one underscore
set -g fish_cursor_visual block

# fish runs this after loading the vi bindings (key names need fish 4+)
function fish_user_key_bindings
    for mode in insert default
        bind -M $mode ctrl-left backward-word
        bind -M $mode ctrl-right forward-word
        # Delete one word, stopping at commas, dots, slashes, etc.
        bind -M $mode ctrl-backspace backward-kill-word
        bind -M $mode ctrl-delete kill-word
    end
end

# ── Listing and color ─────────────────────────────────────────
# (fish already colors plain `ls`)
alias ll 'ls -lh'
alias la 'ls -A'
alias l 'ls -CF'
alias lls 'ls -l'
alias grep 'grep --color=auto'
alias dir 'dir --color=auto'
alias vdir 'vdir --color=auto'
alias less 'less -R'

# ── Safe delete ───────────────────────────────────────────────
# Note: adding -f yourself (rm -rf) still skips the questions
alias rm 'rm -i' # asks about every file
alias rmd 'rm -rI' # deletes a folder, asks once

# ── Abbreviations ─────────────────────────────────────────────
# These expand to the full command when you press Space or Enter

# Editors
abbr -a nv nvim
abbr -a v vim
abbr -a snv 'sudo nvim'

# This config
abbr -a s 'source ~/.config/fish/config.fish'
abbr -a sf 'nvim ~/.config/fish/config.fish'

# Directories
abbr -a stc 'cd ~/.config/niri && nvim config.kdl'
abbr -a cdh 'cd ~/.config/hypr'
abbr -a cdn 'cd ~/.config/niri'
abbr -a cds 'cd ~/.config/niri/scripts'
abbr -a dc 'cd ~/Documents'
abbr -a dw 'cd ~/Downloads'
abbr -a code 'cd ~/Documents/code'

# Build and tools
abbr -a cmp 'g++ -o exec'
abbr -a cmc 'gcc -o exec'
abbr -a ff fastfetch
abbr -a serve 'python3 -m http.server'

# Packages (paru)
abbr -a sps 'paru -S'
abbr -a spu 'paru -Syu'
abbr -a spr 'paru -Rns'

# Git
abbr -a ga 'git add'
abbr -a gc 'git commit -v'
abbr -a gca 'git commit -v --amend'
abbr -a gco 'git checkout'
abbr -a gcb 'git checkout -b'
abbr -a gs 'git status -sb'
abbr -a gd 'git diff'
abbr -a gds 'git diff --staged'
abbr -a gl 'git log --oneline --decorate --all --graph'
abbr -a gp 'git push'
abbr -a gpf 'git push --force-with-lease'
abbr -a gpl 'git pull'
abbr -a gb 'git branch'

# Zellij
abbr -a zl 'zellij attach -c main'
abbr -a zlr 'zellij -l regular'
abbr -a zlc 'zellij -l coding'
abbr -a zlm 'zellij -l monitor'

# Python venv for coursework (turn off with `deactivate`)
abbr -a va 'source ~/venv/bin/activate.fish'

# ── Functions ─────────────────────────────────────────────────
function his --description 'Search history'
    history | grep $argv
end

function cpwd --description 'Copy current path to the clipboard'
    # Works on Wayland (wl-clipboard) and X11 (xclip/xsel)
    echo -n $PWD | fish_clipboard_copy
end
