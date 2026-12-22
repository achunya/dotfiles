[[ $- != *i* ]] && return

autoload -U compinit && compinit
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

bindkey -v

setopt CORRECT
SPROMPT="zsh: correct '%R' to '%r' [y/N]? "

HISTSIZE=5000
SAVEHIST=10000
HISTFILE=~/.zsh_history
setopt HIST_IGNORE_DUPS       
setopt HIST_IGNORE_SPACE      

PROMPT='%F{13}%~%f %F{15}%#%f '
PROMPT2='%F{13}>%f '

bindkey '^?' backward-delete-char
bindkey '^H' backward-kill-word
bindkey '^[[3;5~' kill-word  

bindkey '^[[1;5D' backward-word
bindkey '^[[5D'   backward-word
bindkey '^[[1;5C' forward-word
bindkey '^[[5C'   forward-word

# File Listing Aliases
alias ll='ls -lh'
alias la='ls -A'
alias l='ls -CF'
alias lls='ls -l --color=auto'

# Editor Aliases
alias nv="nvim"
alias v="vim"
alias snv="sudo nvim"

# Zsh Configuration Aliases
alias s="source ~/.zshrc"
alias sz="nvim ~/.zshrc"

# Config & Directory Shortcuts
alias stc="cd ~/.config/niri && nvim config.kdl"
alias cdh="cd ~/.config/hypr"
alias cdn="cd ~/.config/niri"
alias cds="cd ~/.config/niri/scripts"
alias dc="cd ~/Documents"
alias dw="cd ~/Downloads"
alias code="cd ~/Documents/code"

# Utility & Build Aliases
alias ff="fastfetch"
alias cmp="g++ -o exec"
alias cmc="gcc -o exec"

# Package Manager (paru) Aliases
alias sps="paru -S"
alias spu="paru -Syu"
alias spr="paru -Rns"

# Safe delete: rm asks per file, rmd deletes a folder and asks once
alias rm='rm -i'
alias rmd='rm -rI'

# Git Aliases
alias ga='git add'
alias gc='git commit -v'
alias gca='git commit -v --amend'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gs='git status -sb'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline --decorate --all --graph'
alias gp='git push'
alias gpf='git push --force-with-lease'
alias gpl='git pull'
alias gb='git branch'

# Zellij Aliases
alias zl="zellij"

# History Search Alias
alias his='history | grep '
export PATH="$HOME/opt/bupc/bin:$PATH"
