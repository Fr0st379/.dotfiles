# ~/.zshenv — se carga en TODA invocación de zsh (también scripts). Mínimo y sin salida.

# Evita que /etc/zsh/zshrc (Ubuntu/Debian) lance su propio compinit:
# más adelante lo haremos nosotros, con caché.
skip_global_compinit=1

# PATH sin duplicados y con ~/.local/bin primero (ahí irán starship, mise, etc.)
typeset -U path PATH
path=("$HOME/.local/bin" $path)

# cowsay y fortune se instalan en /usr/games, que no siempre está en el PATH
[[ -d /usr/games ]] && path+=(/usr/games)
