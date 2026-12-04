# .dotfiles

Mi configuración de **zsh**: prompt discreto, plugins con antidote, búsqueda difusa con fzf y un instalador por bloques.
Pensada para **Ubuntu, Ubuntu Server, Debian y Kali** (x86_64 y aarch64). Probada en Ubuntu 24.04.

## Instalación

```sh
sudo apt install -y git
git clone https://github.com/TU_USUARIO/.dotfiles.git ~/.dotfiles   # o por SSH si tienes clave
~/.dotfiles/install.sh
```

El instalador pregunta antes de cada bloque y va contando lo que hace. Se puede ejecutar varias veces: lo que ya está hecho se omite. Si ya tenías un `~/.zshrc` o `~/.zshenv`, se guardan como `.bak-FECHA` en lugar de borrarse.

| Bloque | Qué hace |
|---|---|
| 1 | Instala `zsh`, `git` y `curl` |
| 2 | Instala `fzf`, `bat`, `zoxide`, `command-not-found` y `bsdextrautils` |
| 3 | Descarga `starship`, `mise` y `paclear` a `~/.local/bin` (sin sudo) |
| 4 | Instala `cowsay` y `fortune-mod` (y `xcowsay` si hay entorno gráfico) |
| 5 | Clona `antidote` en `~/.antidote` |
| 6 | Enlaza `~/.zshenv` y `~/.zshrc` con este repo y descarga los plugins |
| 7 | Cambia la shell por defecto a zsh |

Al terminar, abre una terminal nueva o ejecuta `exec zsh`. El primer arranque descarga los plugins y necesita internet.

## Estructura
.dotfiles/
├── install.sh # instalador por bloques
├── config/
│ └── starship.toml # prompt
└── zsh/
├── .zshenv # PATH mínimo (se carga siempre)
├── .zshrc # configuración interactiva
├── plugins.txt # lista de plugins de antidote (el orden importa)
├── aliases.zsh # alias
└── functions.zsh # funciones propias

## Qué incluye

**Plugins** (`zsh/plugins.txt`): fzf-tab, zsh-completions, zsh-autosuggestions, zsh-syntax-highlighting, zsh-history-substring-search y, de Oh My Zsh, `sudo`, `extract` y `command-not-found`. Los plugins de `docker`, `docker-compose`, `kubectl`, `aws` y `npm` solo se cargan si el comando existe.

**Atajos y herramientas**

| Qué | Cómo |
|---|---|
| Historial por lo que ya has escrito | Flecha arriba / abajo |
| Búsqueda difusa en el historial | `Ctrl+R` |
| Buscar ficheros / saltar a una carpeta | `Ctrl+T` / `Alt+C` |
| Completar con fzf | `TAB` (y `ls **` + `TAB` para rutas) |
| Añadir `sudo` al comando anterior | `Esc` `Esc` |
| Saltar a una carpeta visitada / elegir una | `z carpeta` / `zi` |
| Extraer cualquier comprimido | `extract fichero` |
| Cambiar de rama de git con fzf | `fsb` |
| Explorar el historial de git (Enter abre el commit) | `fshow` |
| `cat` / `less` con colores | `ccat` / `cless` (y `man` con colores) |
| Limpiar con animación de Pac-Man | `clear` (`Ctrl+L` limpia sin animación) |
| La vaca | `moo` (y `xmoo` en ventana gráfica) |

**Alias** (`zsh/aliases.zsh`): `ll`, `la`, `..`, `...`, `-`, `g`, `gst`, `gd`, `gl`, `gp`.

**Prompt** (`config/starship.toml`): solo texto y símbolos simples, sin Nerd Fonts. Muestra la carpeta, la rama y el estado de git, el tiempo de comandos lentos y el código de salida si falla. Solo por SSH o como root añade `usuario@equipo`.

**Historial**: 50 000 entradas, sin duplicados, compartido entre terminales; un comando que empieza por espacio no se guarda.

## Personalizar

- **Ajustes solo de una máquina:** créalos en `~/.zshrc.local`; se carga al final y está en `.gitignore`.
- **Añadir un plugin:** una línea en `zsh/plugins.txt`. La caché se regenera sola en el siguiente arranque.
- **Actualizar los plugins:** `antidote update`.
- **Regenerar la caché a mano:** `rm ~/.cache/zsh/plugins.zsh` y abre zsh.
- **Node con mise:** `mise use -g node@lts`.

## Volver atrás

Los ficheros anteriores quedaron como `~/.zshrc.bak-FECHA` y `~/.zshenv.bak-FECHA`. Para restaurarlos, borra el enlace y renombra la copia. La shell por defecto se cambia con `chsh -s /bin/bash`.
