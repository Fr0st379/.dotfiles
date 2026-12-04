# .dotfiles

Mi configuración de **zsh**: prompt discreto, plugins con antidote, búsqueda difusa con fzf y un instalador por bloques.
Pensada para **Ubuntu, Ubuntu Server, Debian y Kali** (x86_64 y aarch64). Probada en Ubuntu 24.04.

## Instalación

~~~sh
sudo apt install -y git
git clone https://github.com/TU_USUARIO/.dotfiles.git ~/.dotfiles   # o por SSH si tienes clave
~/.dotfiles/install.sh
~~~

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

~~~text
.dotfiles/
├── install.sh            # instalador por bloques
├── config/
│   └── starship.toml     # prompt
└── zsh/
    ├── .zshenv           # PATH mínimo (se carga siempre)
    ├── .zshrc            # configuración interactiva
    ├── plugins.txt       # lista de plugins de antidote (el orden importa)
    ├── aliases.zsh       # alias
    └── functions.zsh     # funciones propias
~~~

## Comandos principales

Comandos que esta configuración añade o mejora:

| Comando | Qué hace | Ejemplo |
|---|---|---|
| `fsb` | Cambia de rama de git con un selector fzf: ramas locales y remotas, las más recientes primero, con vista previa de su historial. Si eliges una rama que solo existe en el remoto, crea la local y la enlaza. | `fsb` |
| `fshow [opciones]` | Explora el historial de git con vista previa de cada commit. Enter abre el commit completo (`q` para volver) y Esc sale. Acepta las opciones de `git log`. | `fshow --all` |
| `z texto` | Salta a la carpeta más usada que coincida con el texto. zoxide aprende de tus `cd`. | `z dotfiles` |
| `zi` | Como `z`, pero eliges la carpeta con fzf. | `zi` |
| `extract fichero` | Extrae casi cualquier comprimido (zip, tar.gz, 7z, rar...) sin recordar qué herramienta usar. Hace falta tener instalada la del formato, por ejemplo `unzip`. | `extract datos.zip` |
| `ccat fichero` | Muestra un fichero con colores y números de línea (bat), sin paginador. | `ccat ~/.zshrc` |
| `cless fichero` | Igual que `ccat`, pero con paginador. | `cless /etc/fstab` |
| `man comando` | Las páginas del manual salen con colores (si están `bat` y `col`). | `man ls` |
| `clear` | Limpia la pantalla con una animación de Pac-Man (paclear). Admite `-c color` y `-s velocidad`. | `clear -c yellow` |
| `moo [texto]` | La vaca de cowsay. Sin texto, dice una frase de fortune si está instalado. | `moo hola` |
| `xmoo [texto]` | La vaca en una ventana gráfica. Solo con entorno gráfico y `xcowsay`. | `xmoo hola` |
| `mise use -g node@lts` | Instala Node (con npm) y lo deja activo para tu usuario. `mise ls` muestra lo instalado. | `mise use -g node@lts` |
| `antidote update` | Actualiza antidote y todos los plugins. | `antidote update` |

### Alias

| Alias | Equivale a |
|---|---|
| `ll` | `ls -lAh` (lista larga, con ocultos y tamaños legibles) |
| `la` | `ls -A` (con ocultos) |
| `..` / `...` | `cd ..` / `cd ../..` |
| `-` | `cd -` (vuelve a la carpeta anterior) |
| `g` | `git` |
| `gst` | `git status -sb` |
| `gd` | `git diff` |
| `gl` | `git log --oneline --graph --decorate -20` |
| `gp` | `git push` |

`ls` y `grep` salen siempre con colores. Si tienes docker, kubectl, aws o npm, sus plugins añaden además alias propios (`dps`, `dcup`, `k`, `asp`, `npmg`...).

### Atajos de teclado

| Atajo | Qué hace |
|---|---|
| Flecha arriba / abajo | Recorre solo el historial que empieza por lo que ya has escrito |
| `Ctrl+R` | Busca en el historial con fzf |
| `Ctrl+T` | Busca ficheros con fzf (con vista previa) |
| `Alt+C` | Salta a una carpeta con fzf |
| `TAB` | Completa con un menú fzf (`<` y `>` cambian de grupo) |
| `ls **` + `TAB` | Elige rutas con fzf |
| `Esc` `Esc` | Añade `sudo` al comando actual |
| `Ctrl+L` | Limpia la pantalla sin animación |

## Qué incluye

- **Plugins** (`zsh/plugins.txt`): fzf-tab, zsh-completions, zsh-autosuggestions, zsh-syntax-highlighting, zsh-history-substring-search y, de Oh My Zsh, `sudo`, `extract` y `command-not-found`. Los de `docker`, `docker-compose`, `kubectl`, `aws` y `npm` solo se cargan si el comando existe.
- **Prompt** (`config/starship.toml`): solo texto y símbolos simples, sin Nerd Fonts. Muestra la carpeta, la rama y el estado de git, el tiempo de los comandos lentos y el código de salida si falla. Solo por SSH o como root añade `usuario@equipo`.
- **Historial**: 50 000 entradas, sin duplicados y compartido entre terminales. Un comando que empieza por espacio no se guarda.

## Personalizar

- **Ajustes solo de una máquina:** créalos en `~/.zshrc.local`. Se carga al final y está en `.gitignore`.
- **Añadir un plugin:** una línea en `zsh/plugins.txt`. La caché se regenera sola en el siguiente arranque.
- **Regenerar la caché a mano:** `rm ~/.cache/zsh/plugins.zsh` y abre zsh.

## Volver atrás

Los ficheros anteriores quedaron como `~/.zshrc.bak-FECHA` y `~/.zshenv.bak-FECHA`. Para restaurarlos, borra el enlace y renombra la copia. La shell por defecto se cambia de nuevo con `chsh -s /bin/bash`.
