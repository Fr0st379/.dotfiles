# functions.zsh — funciones propias

# ── fzf ───────────────────────────────────────────────────────
# Vistas previas para el completado con ** (ls **<TAB>, cd **<TAB>...).
# Si hay bat (variable BAT_CMD) se usa para colorear; si no, head.
_fzf_comprun() {
  local command=$1
  shift
  local file_preview='head -n 200 {}'
  [[ -n $BAT_CMD ]] && file_preview="$BAT_CMD -n --color=always --line-range=:200 {}"
  case "$command" in
    cd|pushd)     fzf --preview 'ls -A --color=always {}' "$@" ;;
    export|unset) fzf --preview "eval 'echo \$'{}" "$@" ;;
    *)            fzf --preview "$file_preview 2>/dev/null || ls -A --color=always {}" "$@" ;;
  esac
}

# ── git + fzf ─────────────────────────────────────────────────
# fsb — cambiar de rama con fzf (locales y remotas, las más recientes primero)
fsb() {
  git rev-parse --is-inside-work-tree &>/dev/null || {
    print -u2 "fsb: no estás dentro de un repositorio git"; return 1
  }
  local branch
  branch=$(
    git for-each-ref --sort=-committerdate --format='%(refname:lstrip=2)' refs/heads refs/remotes |
      grep -v '/HEAD$' |
      fzf --prompt='rama> ' --preview 'git log --oneline --graph --color=always -15 {}'
  ) || return
  [[ -n $branch ]] || return
  if git show-ref --verify --quiet "refs/heads/$branch"; then
    git switch "$branch"
  else
    git switch "${branch#*/}"     # rama remota: crea la local y la enlaza con la remota
  fi
}

# fshow — explorar el historial de git con fzf; Enter abre el commit completo
fshow() {
  git rev-parse --is-inside-work-tree &>/dev/null || {
    print -u2 "fshow: no estás dentro de un repositorio git"; return 1
  }
  local show="echo {} | grep -o '[a-f0-9]\\{7,\\}' | head -1 | xargs -I% git show --color=always %"
  git log --graph --color=always --format='%C(auto)%h%d %s %C(dim)%cr' "$@" |
    fzf --ansi --no-sort --reverse --tiebreak=index \
        --preview "$show" \
        --bind "enter:execute[$show | less -R]"
}

# ── Diversión ─────────────────────────────────────────────────
# moo — la vaca de cowsay (usa fortune si está instalado)
moo() {
  (( $+commands[cowsay] )) || { print -u2 "moo: necesita cowsay (sudo apt install cowsay)"; return 1 }
  if   (( $# ));                  then cowsay -- "$*"
  elif (( $+commands[fortune] )); then fortune -s | cowsay
  else                                 cowsay "moo"
  fi
}

# xmoo — la vaca en una ventana gráfica (xcowsay); solo con entorno gráfico
xmoo() {
  (( $+commands[xcowsay] )) || { print -u2 "xmoo: necesita xcowsay (sudo apt install xcowsay)"; return 1 }
  [[ -n $DISPLAY ]]         || { print -u2 "xmoo: no hay entorno gráfico (DISPLAY vacío)"; return 1 }
  xcowsay "${*:-moo}"
}
