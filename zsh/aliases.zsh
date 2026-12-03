# aliases.zsh — alias de uso diario (edítalos a tu gusto)

# ls con color y formatos cómodos
alias ls='ls --color=auto'
alias ll='ls -lAh'
alias la='ls -A'

# Navegación
alias ..='cd ..'
alias ...='cd ../..'
alias -- -='cd -'

# grep con color
alias grep='grep --color=auto'

# git (cortos; "gs" no, porque es Ghostscript)
alias g='git'
alias gst='git status -sb'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate -20'
alias gp='git push'
