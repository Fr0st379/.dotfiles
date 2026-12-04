# ~/.zshrc — configuración interactiva de zsh

# ── Historial ──────────────────────────────────────────────
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000                 # entradas en memoria
SAVEHIST=50000                 # entradas guardadas en el fichero
setopt EXTENDED_HISTORY        # guarda fecha y duración de cada comando
setopt HIST_IGNORE_ALL_DUPS    # borra los duplicados antiguos
setopt HIST_IGNORE_SPACE       # un comando que empieza por espacio no se guarda
setopt HIST_REDUCE_BLANKS      # quita espacios sobrantes
setopt HIST_VERIFY             # muestra lo que expande !! antes de ejecutarlo
setopt SHARE_HISTORY           # comparte el historial entre terminales abiertas

# ── Opciones de la shell ───────────────────────────────────
setopt AUTO_CD                 # escribir una carpeta = entrar en ella
setopt AUTO_PUSHD              # cada cd apila la carpeta anterior (cd -1, cd -2...)
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT
setopt INTERACTIVE_COMMENTS    # permite comentarios con # en la línea de comandos
setopt NO_BEEP                 # sin pitidos
setopt COMPLETE_IN_WORD        # completa también en mitad de una palabra
setopt ALWAYS_TO_END           # tras completar, el cursor va al final

# ── Rutas y caché ──────────────────────────────────────────
# Carpeta real de este fichero (resuelve el enlace simbólico de ~/.zshrc)
DOTFILES_ZSH="${${(%):-%x}:A:h}"
export ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
mkdir -p "$ZSH_CACHE_DIR"

# ── Completado ─────────────────────────────────────────────
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'  # ignora mayúsculas; completa tras . _ -
zstyle ':completion:*' menu no                      # el menú lo gestiona fzf-tab
(( $+commands[dircolors] )) && eval "$(dircolors -b)"
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*:descriptions' format '[%d]'   # cabeceras de grupo (las muestra fzf-tab)
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "$ZSH_CACHE_DIR/zcompcache"
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls -A --color=always $realpath'
zstyle ':fzf-tab:*' switch-group '<' '>'            # < y > cambian de grupo

# compinit con caché: regenera el volcado como mucho una vez al día;
# el resto de arranques lo reutiliza (-C) y arranca más rápido.
_dotfiles_compinit() {
  autoload -Uz compinit
  local dump="$ZSH_CACHE_DIR/zcompdump"
  if [[ -n $dump(#qN.mh+24) ]]; then
    compinit -d "$dump"
  else
    compinit -C -d "$dump"
  fi
}

# ── fzf ────────────────────────────────────────────────────
export FZF_DEFAULT_OPTS="--height=40% --layout=reverse --border --info=inline"

# Atajos (Ctrl+R, Ctrl+T, Alt+C) y completado con **. fzf >= 0.48 lo trae
# integrado (fzf --zsh); en versiones antiguas de apt se usan sus ficheros de ejemplo.
_dotfiles_fzf() {
  (( $+commands[fzf] )) || return 0
  if fzf --zsh &>/dev/null; then
    source <(fzf --zsh)
  else
    local f
    for f in /usr/share/doc/fzf/examples/{key-bindings,completion}.zsh; do
      [[ -r $f ]] && source $f
    done
  fi
}

# ── Herramientas (se cargan ANTES de los plugins) ──────────
# Completions que generan los plugins de docker y kubectl: deben estar en el
# fpath antes de compinit
fpath=("$ZSH_CACHE_DIR/completions" $fpath)

# El plugin de docker usa is-at-least
autoload -Uz is-at-least

# El plugin de aws añade el perfil activo al prompt derecho; lo desactivamos
SHOW_AWS_PROMPT=false

# mise (versiones de Node y otros lenguajes). Va antes de los plugins para que
# npm ya esté en el PATH cuando se decide si cargar el plugin de npm.
if (( $+commands[mise] )); then
  eval "$(mise activate zsh)"
fi

# Condiciones para plugins.txt (conditional:...): el plugin solo se carga si
# existe el comando
has-docker()  { (( $+commands[docker] )) }
has-kubectl() { (( $+commands[kubectl] )) }
has-aws()     { (( $+commands[aws] )) }
has-npm()     { (( $+commands[npm] )) }

# ── Plugins (antidote) ─────────────────────────────────────
# Configuración de autosuggestions (debe ir ANTES de cargar el plugin)
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=40

_plugins_txt="$DOTFILES_ZSH/plugins.txt"
_plugins_cache="$ZSH_CACHE_DIR/plugins.zsh"

# Genera la caché de plugins con este orden fijo:
#   1) completions que deben estar en el fpath ANTES de compinit
#   2) compinit
#   3) el resto de plugins (plugins.txt)
_dotfiles_build_plugins() {
  {
    antidote bundle zsh-users/zsh-completions path:src kind:fpath
    antidote bundle ohmyzsh/ohmyzsh path:plugins/extract kind:fpath
    print -r -- '_dotfiles_compinit'
    antidote bundle < "$_plugins_txt"
  } >| "$_plugins_cache.tmp" && mv -f "$_plugins_cache.tmp" "$_plugins_cache" \
    || rm -f "$_plugins_cache.tmp"
}

if [[ -r ~/.antidote/antidote.zsh ]]; then
  source ~/.antidote/antidote.zsh
  # Regenera la caché si no existe o si has editado plugins.txt o este fichero
  if [[ ! -s $_plugins_cache || $_plugins_txt -nt $_plugins_cache || $DOTFILES_ZSH/.zshrc -nt $_plugins_cache ]]; then
    _dotfiles_build_plugins
  fi
else
  print -u2 "zshrc: antidote no está instalado en ~/.antidote"
fi

if [[ -s $_plugins_cache ]]; then
  source "$_plugins_cache"
else
  _dotfiles_compinit    # sin antidote o sin red: al menos el completado básico
fi
unset _plugins_txt _plugins_cache

# fzf se carga DESPUÉS de fzf-tab: así "**" + TAB sigue funcionando y el
# TAB normal sigue siendo el de fzf-tab.
_dotfiles_fzf

# ── Teclas ─────────────────────────────────────────────────
# Flecha arriba/abajo: buscar en el historial por lo que ya has escrito
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey '^[OA' history-substring-search-up
bindkey '^[OB' history-substring-search-down

# ── Prompt (starship) ──────────────────────────────────────
# user@equipo solo por SSH o como root (lo lee starship.toml)
if [[ -n $SSH_CONNECTION || $EUID -eq 0 ]]; then
  export PROMPT_USERHOST="${USER}@${HOST%%.*}"
fi

if (( $+commands[starship] )); then
  export STARSHIP_CONFIG="${DOTFILES_ZSH:h}/config/starship.toml"
  eval "$(starship init zsh)"
else
  # Prompt de respaldo mientras starship no esté instalado
  PROMPT='%F{cyan}%~%f %(?.%F{green}.%F{red})>%f '
fi

# ── Alias y funciones ──────────────────────────────────────
source "$DOTFILES_ZSH/aliases.zsh"
source "$DOTFILES_ZSH/functions.zsh"

# Ajustes propios de esta máquina (no se suben a git; ver .gitignore)
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local

# ── Herramientas extra ─────────────────────────────────────
# bat: en Debian/Ubuntu/Kali el binario se llama "batcat"
if   (( $+commands[bat] ));    then BAT_CMD=bat
elif (( $+commands[batcat] )); then BAT_CMD=batcat
fi

if [[ -n $BAT_CMD ]]; then
  alias ccat="$BAT_CMD --paging=never"    # cat con colores
  alias cless="$BAT_CMD"                  # less con colores
  # man con colores (col viene en el paquete bsdextrautils)
  if (( $+commands[col] )); then
    export MANPAGER="sh -c 'col -bx | $BAT_CMD -l man -p'"
    export MANROFFOPT="-c"
  fi
  # Ctrl+T de fzf con vista previa coloreada
  export FZF_CTRL_T_OPTS="--preview '$BAT_CMD -n --color=always --line-range=:200 {}'"
fi
export FZF_ALT_C_OPTS="--preview 'ls -A --color=always {}'"

# zoxide: "z carpeta" salta a carpetas visitadas; "zi" elige con fzf
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

# paclear: clear con animación de Pac-Man (Ctrl+L sigue limpiando sin animación)
(( $+commands[paclear] )) && alias clear='paclear'
