#!/usr/bin/env bash
# install.sh — instala esta configuración de zsh en Ubuntu, Debian o Kali.
#
# Pregunta antes de cada bloque y va informando de lo que instala o configura.
# Se puede ejecutar varias veces: lo que ya está hecho se omite.
#
# Uso:
#   git clone git@github.com:TU_USUARIO/.dotfiles.git ~/.dotfiles
#   ~/.dotfiles/install.sh

# Si lo lanzan con "sh install.sh", se relanza con bash
[ -n "${BASH_VERSION:-}" ] || exec bash "$0" "$@"

set -uo pipefail

DOTFILES="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
BIN_DIR="$HOME/.local/bin"
ANTIDOTE_DIR="$HOME/.antidote"
STAMP="$(date +%Y%m%d-%H%M%S)"

SUDO=''
NO_ROOT=0
APT_UPDATED=0
ARCH_STARSHIP=''; ARCH_PACLEAR=''; ARCH_MISE=''
DONE=(); SKIPPED=(); FAILED=()

# ── Mensajes ──────────────────────────────────────────────────
if [[ -t 1 ]]; then
  BOLD=$'\e[1m'; RED=$'\e[31m'; GREEN=$'\e[32m'; YELLOW=$'\e[33m'; CYAN=$'\e[36m'; RESET=$'\e[0m'
else
  BOLD=''; RED=''; GREEN=''; YELLOW=''; CYAN=''; RESET=''
fi

title() { printf '\n%s==> %s%s\n' "$BOLD$CYAN" "$1" "$RESET"; }
info()  { printf '    %s\n' "$1"; }
ok()    { printf '    %s[ok]%s %s\n' "$GREEN" "$RESET" "$1"; DONE+=("$1"); }
skip()  { printf '    %s[omitido]%s %s\n' "$YELLOW" "$RESET" "$1"; SKIPPED+=("$1"); }
warn()  { printf '    %s[aviso]%s %s\n' "$YELLOW" "$RESET" "$1"; }
fail()  { printf '    %s[error]%s %s\n' "$RED" "$RESET" "$1"; FAILED+=("$1"); }

# ── Preguntas (se leen del teclado aunque el script llegue por una tubería) ──
if { : </dev/tty; } 2>/dev/null; then INPUT=/dev/tty; else INPUT=/dev/stdin; fi

ask() {   # ask "pregunta"  → 0 si responde sí (por defecto), 1 si no
  local ans
  while true; do
    printf '    %s%s%s [S/n] ' "$BOLD" "$1" "$RESET" >&2
    if ! IFS= read -r ans <"$INPUT"; then
      printf '\n' >&2
      warn "No hay entrada de teclado disponible; se omite este bloque."
      return 1
    fi
    case "${ans,,}" in
      ""|s|si|sí|y|yes) return 0 ;;
      n|no)             return 1 ;;
      *) printf '    Responde s o n.\n' >&2 ;;
    esac
  done
}

# ── Utilidades ────────────────────────────────────────────────
have() { command -v "$1" >/dev/null 2>&1 || [[ -x $BIN_DIR/$1 ]]; }

all_installed() {   # all_installed paquete...  → 0 si todos están instalados con apt
  local p
  for p in "$@"; do dpkg -s "$p" >/dev/null 2>&1 || return 1; done
}

apt_install() {   # apt_install paquete...  → instala los que existan y falten
  if [[ $NO_ROOT -eq 1 ]]; then fail "Hace falta ser root o tener sudo para instalar paquetes."; return 1; fi
  if [[ $APT_UPDATED -eq 0 ]]; then
    info "Actualizando la lista de paquetes (apt update)..."
    $SUDO apt-get update -qq || warn "apt update devolvió un error; sigo igualmente."
    APT_UPDATED=1
  fi
  local p todo=() ausentes=()
  for p in "$@"; do
    if dpkg -s "$p" >/dev/null 2>&1; then info "$p: ya estaba instalado"
    elif apt-cache show "$p" >/dev/null 2>&1; then todo+=("$p")
    else ausentes+=("$p")
    fi
  done
  if ((${#ausentes[@]})); then warn "No están en tus repositorios y se omiten: ${ausentes[*]}"; fi
  if ((${#todo[@]})); then
    info "Instalando con apt: ${todo[*]}"
    if $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "${todo[@]}" >/dev/null; then
      ok "Paquetes instalados: ${todo[*]}"
    else
      fail "apt no pudo instalar: ${todo[*]}"; return 1
    fi
  fi
  return 0
}

install_release() {   # install_release nombre url   (un .tar.gz que contiene el binario "nombre")
  local name="$1" url="$2"
  if ! have curl; then fail "$name: hace falta curl (bloque 1)."; return 1; fi
  mkdir -p "$BIN_DIR"
  info "Descargando $name desde GitHub..."
  if curl -fsSL "$url" | tar xz -C "$BIN_DIR" "$name" && [[ -x $BIN_DIR/$name ]]; then
    ok "$name instalado en $BIN_DIR"
  else
    fail "$name: la descarga falló ($url)"; return 1
  fi
}

install_mise() {
  local tag url tmp
  if ! have curl; then fail "mise: hace falta curl (bloque 1)."; return 1; fi
  tag="$(curl -fsSL -o /dev/null -w '%{url_effective}' https://github.com/jdx/mise/releases/latest 2>/dev/null)"
  tag="${tag##*/}"
  if [[ $tag != v* ]]; then fail "mise: no pude averiguar la última versión."; return 1; fi
  url="https://github.com/jdx/mise/releases/download/$tag/mise-$tag-linux-$ARCH_MISE.tar.gz"
  mkdir -p "$BIN_DIR"
  tmp="$(mktemp -d)"
  info "Descargando mise $tag desde GitHub..."
  if curl -fsSL "$url" | tar xz -C "$tmp" && install -m 0755 "$tmp/mise/bin/mise" "$BIN_DIR/mise"; then
    ok "mise $tag instalado en $BIN_DIR"
  else
    fail "mise: la descarga falló ($url)"
  fi
  rm -rf "$tmp"
}

is_linked() {   # is_linked origen destino  → 0 si destino ya es un enlace a origen
  [[ -L $2 && "$(readlink -f -- "$2")" == "$(readlink -f -- "$1")" ]]
}

link() {   # link origen destino  → enlace simbólico, con copia de seguridad si ya existía algo
  local src="$1" dst="$2"
  if [[ -L $dst && "$(readlink -f -- "$dst")" == "$(readlink -f -- "$src")" ]]; then
    info "$dst ya apunta a $src"
    return 0
  fi
  if [[ -e $dst || -L $dst ]]; then
    mv -- "$dst" "$dst.bak-$STAMP" && info "Copia de seguridad: $dst -> $dst.bak-$STAMP"
  fi
  if ln -s -- "$src" "$dst"; then ok "Enlace creado: $dst -> $src"; else fail "No pude crear el enlace $dst"; fi
}

# ── Comprobaciones previas ────────────────────────────────────
check_system() {
  title "Comprobando el sistema"
  if [[ ! -r /etc/os-release ]]; then fail "No encuentro /etc/os-release."; exit 1; fi
  # shellcheck disable=SC1091
  . /etc/os-release
  case " ${ID:-} ${ID_LIKE:-} " in
    *" debian "*|*" ubuntu "*|*" kali "*) info "Sistema: ${PRETTY_NAME:-$ID}" ;;
    *) fail "Sistema no soportado (${PRETTY_NAME:-desconocido}): el script es para Debian, Ubuntu y Kali."; exit 1 ;;
  esac

  case "$(uname -m)" in
    x86_64|amd64)  ARCH_STARSHIP=x86_64;  ARCH_PACLEAR=x86_64; ARCH_MISE=x64 ;;
    aarch64|arm64) ARCH_STARSHIP=aarch64; ARCH_PACLEAR=arm64;  ARCH_MISE=arm64 ;;
    *) warn "Arquitectura $(uname -m): no hay binarios precompilados, se omitirán starship, mise y paclear." ;;
  esac
  info "Arquitectura: $(uname -m)"

  if [[ $EUID -eq 0 ]]; then
    info "Ejecutando como root (no hace falta sudo)."
  elif command -v sudo >/dev/null 2>&1; then
    SUDO='sudo'
    info "Los paquetes de apt se instalarán con sudo (te pedirá la contraseña)."
  else
    NO_ROOT=1
    warn "No eres root y no hay sudo: los bloques con apt no podrán ejecutarse."
  fi

  if [[ ! -f $DOTFILES/zsh/.zshrc ]]; then
    fail "No encuentro $DOTFILES/zsh/.zshrc: ejecuta el script desde dentro del repositorio."
    exit 1
  fi
  info "Repositorio: $DOTFILES"
}

# ── Bloques ───────────────────────────────────────────────────
block_base() {
  title "Bloque 1/7 · Paquetes base: zsh, git y curl"
  info "zsh es la shell, git descarga plugins y curl descarga las herramientas."
  if have zsh && have git && have curl; then info "Ya están instalados los tres."; return; fi
  ask "¿Instalar zsh, git y curl con apt?" || { skip "Paquetes base (zsh, git, curl)"; return; }
  apt_install zsh git curl ca-certificates
}

block_tools() {
  title "Bloque 2/7 · Herramientas de terminal (apt)"
  info "fzf (búsqueda difusa), bat (cat con colores), zoxide (saltar entre carpetas),"
  info "command-not-found (sugiere el paquete de un comando que no existe)"
  info "y bsdextrautils (trae col, necesario para man con colores)."
  local pkgs=(fzf bat zoxide command-not-found bsdextrautils)
  if all_installed "${pkgs[@]}"; then info "Ya están instaladas."; return; fi
  ask "¿Instalar ${pkgs[*]}?" || { skip "Herramientas de terminal (apt)"; return; }
  apt_install "${pkgs[@]}"
}

block_binaries() {
  title "Bloque 3/7 · Starship, mise y paclear (binarios en $BIN_DIR)"
  info "starship: el prompt. mise: versiones de Node y otros lenguajes."
  info "paclear: 'clear' con animación de Pac-Man. Se descargan de GitHub, sin sudo."
  if [[ -z $ARCH_STARSHIP ]]; then skip "Starship, mise y paclear (arquitectura sin binarios)"; return; fi

  if have starship; then info "starship ya está instalado."
  elif ask "¿Instalar starship?"; then
    install_release starship "https://github.com/starship/starship/releases/latest/download/starship-$ARCH_STARSHIP-unknown-linux-musl.tar.gz"
  else skip "starship"; fi

  if have mise; then info "mise ya está instalado."
  elif ask "¿Instalar mise?"; then install_mise
  else skip "mise"; fi

  if have paclear; then info "paclear ya está instalado."
  elif ask "¿Instalar paclear?"; then
    install_release paclear "https://github.com/orangekame3/paclear/releases/latest/download/paclear_Linux_$ARCH_PACLEAR.tar.gz"
  else skip "paclear"; fi
}

block_fun() {
  title "Bloque 4/7 · Diversión: cowsay y fortune"
  info "cowsay dibuja la vaca (función moo) y fortune-mod le da frases."
  if all_installed cowsay fortune-mod; then
    info "Ya están instalados."
  elif ask "¿Instalar cowsay y fortune-mod?"; then
    apt_install cowsay fortune-mod
  else
    skip "cowsay y fortune-mod"
  fi
  if [[ -n ${DISPLAY:-}${WAYLAND_DISPLAY:-} ]]; then
    if all_installed xcowsay; then info "xcowsay ya está instalado."
    elif ask "Hay entorno gráfico: ¿instalar también xcowsay (la vaca en una ventana)?"; then apt_install xcowsay
    else skip "xcowsay"; fi
  else
    info "Sin entorno gráfico: no se ofrece xcowsay."
  fi
}

block_antidote() {
  title "Bloque 5/7 · antidote (gestor de plugins de zsh)"
  info "Es un repositorio git que se clona en $ANTIDOTE_DIR."
  info "Los plugins los descarga él mismo la primera vez que abras zsh."
  if [[ -r $ANTIDOTE_DIR/antidote.zsh ]]; then info "antidote ya está en $ANTIDOTE_DIR."; return; fi
  if ! have git; then skip "antidote (falta git: bloque 1)"; return; fi
  ask "¿Clonar antidote en $ANTIDOTE_DIR?" || { skip "antidote"; return; }
  if git clone --depth=1 -q https://github.com/mattmc3/antidote.git "$ANTIDOTE_DIR"; then
    ok "antidote clonado en $ANTIDOTE_DIR"
  else
    fail "No pude clonar antidote."
  fi
}

block_links() {
  title "Bloque 6/7 · Enlazar la configuración"
  info "Se crean ~/.zshenv y ~/.zshrc como enlaces a los ficheros de este repositorio."
  info "Si ya existen, se renombran como copia de seguridad (.bak-$STAMP), no se borran."
  if is_linked "$DOTFILES/zsh/.zshenv" "$HOME/.zshenv" && is_linked "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"; then
    info "~/.zshenv y ~/.zshrc ya apuntan a este repositorio."
  elif ask "¿Enlazar ~/.zshenv y ~/.zshrc?"; then
    link "$DOTFILES/zsh/.zshenv" "$HOME/.zshenv"
    link "$DOTFILES/zsh/.zshrc"  "$HOME/.zshrc"
  else
    skip "Enlaces de configuración"; return
  fi

  if ! is_linked "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"; then return; fi
  if have zsh && [[ -r $ANTIDOTE_DIR/antidote.zsh ]]; then
    if [[ -s ${XDG_CACHE_HOME:-$HOME/.cache}/zsh/plugins.zsh ]]; then
      info "Los plugins de zsh ya están descargados."
    else
      info "La primera vez que se abre zsh descarga los plugins (necesita internet)."
      if ask "¿Abrir zsh una vez ahora para descargarlos?"; then
        if PATH="$BIN_DIR:$PATH" zsh -ic exit <"$INPUT"; then
          ok "Plugins de zsh descargados"
        else
          warn "zsh devolvió un error; se terminará de descargar al abrirlo."
        fi
      else
        skip "Descarga previa de plugins (se hará al abrir zsh)"
      fi
    fi
  fi
}

block_shell() {
  title "Bloque 7/7 · zsh como shell por defecto"
  if ! have zsh; then skip "Shell por defecto (zsh no está instalado)"; return; fi
  local zsh_path current
  zsh_path="$(command -v zsh)"
  current="$(getent passwd "$(id -un)" | cut -d: -f7)"
  if [[ "$(readlink -f -- "$current")" == "$(readlink -f -- "$zsh_path")" ]]; then
    info "zsh ya es tu shell por defecto."
    return
  fi
  info "Tu shell actual es $current; se cambiará a $zsh_path con chsh (puede pedir tu contraseña)."
  ask "¿Cambiar la shell por defecto a zsh?" || { skip "Shell por defecto"; return; }
  if chsh -s "$zsh_path"; then
    ok "Shell por defecto cambiada a zsh (cierra sesión y vuelve a entrar para notarlo)"
  else
    fail "chsh no pudo cambiar la shell."
  fi
}

summary() {
  title "Resumen"
  local x
  if ((${#DONE[@]}));    then info "Hecho:";          for x in "${DONE[@]}";    do info "  - $x"; done; fi
  if ((${#SKIPPED[@]})); then info "Omitido:";        for x in "${SKIPPED[@]}"; do info "  - $x"; done; fi
  if ((${#FAILED[@]}));  then info "Con errores:";    for x in "${FAILED[@]}";  do info "  - $x"; done; fi
  if ((! ${#DONE[@]} && ! ${#SKIPPED[@]} && ! ${#FAILED[@]})); then info "No había nada que hacer: todo estaba ya instalado."; fi
  printf '\n    Para estrenar la configuración abre una terminal nueva o ejecuta:  exec zsh\n\n'
}

# ── Principal ─────────────────────────────────────────────────
case "${1:-}" in
  -h|--help) sed -n '2,10p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
esac

check_system
block_base
block_tools
block_binaries
block_fun
block_antidote
block_links
block_shell
summary
((${#FAILED[@]} == 0))
