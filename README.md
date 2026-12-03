# dotfiles

Mi configuración de **zsh** para Ubuntu, Ubuntu Server, Debian y Kali.
Rápida, sin iconos y con solo la información justa en el prompt.

> Estado: plantilla de la shell en desarrollo.

## Qué incluye

| Qué | Con qué |
|---|---|
| Gestor de plugins | [antidote](https://github.com/mattmc3/antidote) |
| Prompt | [starship](https://starship.rs) (config en `config/starship.toml`) |
| Completado | zsh-completions + fzf-tab |
| Experiencia tipo fish | autosuggestions, syntax-highlighting, history-substring-search |
| Navegación | zoxide (`z`, `zi`) |
| Búsqueda difusa | fzf, con las funciones `fsb` (cambiar de rama) y `fshow` (log de git) |
| Visor | bat (también como `MANPAGER`) |
| Extras de Oh My Zsh | `sudo`, `extract`, `command-not-found` |
| Herramientas (solo si están instaladas) | docker, docker-compose, kubectl, aws, npm |
| Versiones de Node | mise |
| Diversión | paclear (`clear` con Pac-Man), cowsay (`moo`) y xcowsay (`xmoo`, solo con entorno gráfico) |

## Estructura

```
dotfiles/
├── zsh/
│   ├── .zshenv          # mínimo: XDG, PATH
│   ├── .zshrc           # opciones, historial, plugins, prompt
│   ├── plugins.txt      # lista de plugins (antidote)
│   ├── aliases.zsh
│   └── functions.zsh    # fsb, fshow, _fzf_comprun, utilidades
├── config/
│   └── starship.toml
└── .gitignore
```

## Instalación manual (hasta que exista install.sh)

```sh
sudo apt install -y zsh git curl fzf bat zoxide
git clone https://github.com/TU_USUARIO/dotfiles.git ~/.dotfiles

ln -sf ~/.dotfiles/zsh/.zshenv ~/.zshenv
ln -sf ~/.dotfiles/zsh/.zshrc  ~/.zshrc
chsh -s "$(command -v zsh)"
exec zsh        # la primera vez clona antidote y los plugins
```

Si algo no está instalado (fzf, starship, zoxide...), la configuración
sigue funcionando: simplemente no activa esa parte.

## Uso diario

- **Añadir/quitar plugins:** edita `zsh/plugins.txt` y abre una shell nueva.
- **Alias de git:** `g`, `gst`, `gd`, `gl`, `gp` (edítalos en `zsh/aliases.zsh`).
- **Actualizar plugins:** `zsh-plugins-update`
- **Medir el arranque:** `zsh-startup-time`
- **Ajustes de una sola máquina:** `~/.zshrc.local` (no se sube al repo).
- **Secretos y tokens:** nunca en este repo; usa `~/.zshrc.local` o un gestor de secretos.
