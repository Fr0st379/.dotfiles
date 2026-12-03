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

# ── Plugins (antidote) ─────────────────────────────────────
# Carpeta real de este fichero (resuelve el enlace simbólico de ~/.zshrc)
DOTFILES_ZSH="${${(%):-%x}:A:h}"

# Configuración de autosuggestions (debe ir ANTES de cargar el plugin)
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=40

# Caché de zsh
export ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
mkdir -p "$ZSH_CACHE_DIR"

if [[ -r ~/.antidote/antidote.zsh ]]; then
  source ~/.antidote/antidote.zsh
  zstyle ':antidote:bundle' file "$DOTFILES_ZSH/plugins.txt"
  zstyle ':antidote:static' file "$ZSH_CACHE_DIR/plugins.zsh"
  antidote load
else
  print -u2 "zshrc: antidote no está instalado en ~/.antidote"
fi

# ── Teclas ─────────────────────────────────────────────────
# Flecha arriba/abajo: buscar en el historial por lo que ya has escrito
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey '^[OA' history-substring-search-up
bindkey '^[OB' history-substring-search-down
