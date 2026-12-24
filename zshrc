# ==============================================================================
# 0. GUARDIA DE SHELL NO INTERACTIVA
# ==============================================================================
# Si la shell no es interactiva (ej. al correr scripts externos), sale de inmediato
# para no perder tiempo evaluando el resto del archivo.
[[ $- != *i* ]] && return

# ==============================================================================
# 1. OPCIONES DE LA SHELL & COMPORTAMIENTO
# ==============================================================================
# Permite cambiar de directorio escribiendo solo la ruta sin necesidad de 'cd'.
setopt AUTO_CD

# Solo una ocurrencia del mismo comando
setopt HIST_IGNORE_DUPS


# ==============================================================================
# 2. HISTORIAL DE COMANDOS
# ==============================================================================
# Archivo de persistencia y límites de historial (en memoria y guardado en disco).
HISTFILE=~/.zsh_history
HISTSIZE=5000
SAVEHIST=5000

# APPEND_HISTORY: Agrega comandos al final del archivo en lugar de sobreescribirlo.
# SHARE_HISTORY: Comparte el historial entre terminales abiertas en tiempo real.
# INC_APPEND_HISTORY: Escribe cada comando al archivo apenas se ejecuta.
setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt INC_APPEND_HISTORY

# ==============================================================================
# 3. AUTOCOMPLETADO (Optimizado + Tema Tokyo Night)
# ==============================================================================
autoload -Uz compinit
# Carga rápida con caché (-C) salvo que el dump de autocompletado tenga más de 24 hs.
if [[ -n ~/.zcompdump(#qN.mh+24) ]]; then
  compinit
else
  compinit -C
fi

# Navegación con menú y matching insensible a mayúsculas/minúsculas.
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Z_a-z}'

# Colores de autocompletado ajustados a la paleta Tokyo Night.
zstyle ':completion:*' list-colors \
    "di=38;2;122;162;247" \
    "fi=38;2;169;177;214" \
    "ex=38;2;158;206;106" \
    "ln=38;2;187;154;247" \
    "*.zip=38;2;255;121;198" \
    "*.tar=38;2;255;121;198" \
    "*.gz=38;2;255;121;198"

# Formato visual de mensajes y avisos del autocompletador.
zstyle ':completion:*:descriptions' format '%F{#7aa2f7}[%d]%f'
zstyle ':completion:*:warnings' format '%F{#f7768e}no matches%f'
zstyle ':completion:*:messages' format '%F{#e0af68}%d%f'
zstyle ':completion:*' group-name ''

# ==============================================================================
# 4. PROMPT (Tokyo Night)
# ==============================================================================
# Extrae metadata del repositorio git activo para mostrar la rama actual.
autoload -Uz vcs_info
precmd() { vcs_info }
zstyle ':vcs_info:git:*' formats '%F{#ff79c6}(%b)%f '
setopt PROMPT_SUBST

# Prompt con usuario, host, directorio actual (~), rama git y símbolo ❯.
PROMPT='%F{208}%n%F{15} %F{15}%m %F{74}%~ %F{205}${vcs_info_msg_0_}%F{15}❯ %f'

# ==============================================================================
# 5. ATAJOS DE TECLADO (Keybindings)
# ==============================================================================
bindkey -e
bindkey "^?" backward-delete-char
bindkey "^H" backward-delete-char

# Ctrl+X Ctrl+E: Abre el comando que estés escribiendo en el buffer dentro de Neovim.
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# ==============================================================================
# 6. FUNCIONES
# ==============================================================================
# Sube N niveles en el árbol de directorios (por defecto 1).
up() {
  local levels=${1:-1}
  local dir=""
  for ((i=0; i<levels; i++)); do
      dir="../$dir"
  done
  cd "$dir"
}

# Realiza un git add, commit y push secuencial en una sola ejecución.
git-update() {
  local commit="$*"
  if [[ -z "$commit" ]]; then
    echo "Empty commit message, please write an informative message"
    return 1
  fi
  git add . && git commit -m "$commit" && git push
}

# Descarga archivos de Moodle autenticando con la cookie de sesión configurada.
mget() {
  if [ -z "$MOODLE_SESSION" ]; then
    echo "Error: Primero define tu cookie con: export MOODLE_SESSION=\"tu_cookie\""
    return 1
  fi
  wget --header="Cookie: MoodleSession=$MOODLE_SESSION" --content-disposition "$@"
}

#copia el path completo al portapeles del sistema (Wayland)
cpyclip() {
  if [[ -z "$1" ]]; then
    echo "Empty path" >&2
    return 1
  fi

  realpath "$@" | wl-copy -n
}

# ==============================================================================
# 7. ALIASES
# ==============================================================================
# Comandos generales del sistema
alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias neofetch='fastfetch'
alias vim="nvim"
alias lss="ls | sort"
alias dot='cd -- "${DOTFILES_DIR:-$HOME/dotfiles}"'

# Rutas de usuario mediante XDG
_martin_escritorio() {
    local dir="${XDG_DESKTOP_DIR:-}" linea archivo
    archivo="${XDG_CONFIG_HOME:-$HOME/.config}/user-dirs.dirs"
    if [[ -z "$dir" ]] && command -v xdg-user-dir >/dev/null 2>&1; then
        dir=$(xdg-user-dir DESKTOP 2>/dev/null) || dir=''
    fi
    if [[ -z "$dir" && -r "$archivo" ]]; then
        while IFS= read -r linea; do
            case "$linea" in
                XDG_DESKTOP_DIR=\"*\")
                    dir=${linea#*\"}
                    dir=${dir%\"}
                    case "$dir" in
                        '$HOME/'*) dir="$HOME/${dir#*/}" ;;
                    esac
                    break ;;
            esac
        done < "$archivo"
    fi
    if [[ "$dir" != /* || ! -d "$dir" ]]; then
        printf '%s\n' 'Configurá XDG_DESKTOP_DIR con la ruta del escritorio.' >&2
        return 1
    fi
    printf '%s\n' "$dir"
}

_martin_ir_escritorio() {
    local base
    base=$(_martin_escritorio) || return 1
    builtin cd -- "$base/$1"
}

_martin_smalltalk() {
    local base carpeta programa
    base=$(_martin_escritorio) || return 1
    carpeta="$base/$1"
    programa=$2
    if [[ "$1" == cuis && ! -x "$carpeta/$programa" && -x "$base/linux64/run.sh" ]]; then
        carpeta="$base/linux64"
        programa=run.sh
    fi
    if [[ ! -x "$carpeta/$programa" ]]; then
        printf 'Falta el lanzador %s/%s\n' "$carpeta" "$programa" >&2
        return 1
    fi
    builtin cd -- "$carpeta" || return 1
    (nohup "./$programa" </dev/null >/dev/null 2>&1 &) && exit
}

alias cursada='_martin_ir_escritorio cursada-2026'
alias cuis='_martin_smalltalk cuis RunCuisUniversityOnLinux.sh'
# Fin de rutas de usuario

# Scripts y utilidades locales
alias cad='"${SUCKLESS_SCRIPTS_DIR:-$HOME/dev/suckless-btw/scripts}/audio-device-selector-handler.sh"'
alias shortcuts='"${SUCKLESS_SCRIPTS_DIR:-$HOME/dev/suckless-btw/scripts}/shortcuts.sh"'

# Git y submódulos
alias git-up="git pull --recurse-submodules && git submodule update --remote --recursive --rebase"

# Accesos rápidos a dotfiles de Rofi
alias crofi='vim "${XDG_CONFIG_HOME:-$HOME/.config}/rofi/config.rasi"'
alias trofi='vim "${XDG_CONFIG_HOME:-$HOME/.config}/rofi/theme.rasi"'
alias colrofi='vim "${XDG_CONFIG_HOME:-$HOME/.config}/rofi/colors.rasi"'

# Mantenimiento de Arch Linux (caché de pacman, huérfanos y logs de systemd)
alias clean='echo "--- Limpiando caché de paquetes ---" && sudo paccache -rk 2 && echo "--- Eliminando huérfanos ---" && (sudo pacman -Rs $(pacman -Qdtq) || echo "No hay huérfanos") && echo "--- Limpiando logs ---" && sudo journalctl --vacuum-time=2weeks && echo "Sistema limpio!"'


# ==============================================================================
# 8. PLUGINS & INTEGRACIONES
# ==============================================================================
# Carga plugins instalados desde los repositorios de Arch
[[ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
[[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Agrega la llave SSH ed25519 al agente si aún no está registrada
if [[ -S "$SSH_AUTH_SOCK" && -f ~/.ssh/id_ed25519 ]] && ! ssh-add -l > /dev/null 2>&1; then
    ssh-add ~/.ssh/id_ed25519 2>/dev/null
fi

# Carga variables o scripts de entorno local si existen
[[ -f "$HOME/.local/bin/env" ]] && . "$HOME/.local/bin/env"
export PATH=~/.npm-global/bin:$PATH
