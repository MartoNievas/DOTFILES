# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

#Preferencias
alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias neofetch='fastfetch'
alias vim="nvim"
alias lss="ls | sort"

#Config rofi
alias crofi='vim "${XDG_CONFIG_HOME:-$HOME/.config}/rofi/config.rasi"'
alias trofi='vim "${XDG_CONFIG_HOME:-$HOME/.config}/rofi/theme.rasi"'
alias colrofi='vim "${XDG_CONFIG_HOME:-$HOME/.config}/rofi/colors.rasi"'

# Bash config
# Definición de Colores (ANSI)
FG_ORANGE='\[\033[38;5;208m\]' # Naranja similar a tu barra
FG_BLUE='\[\033[38;5;74m\]'    # Azul suave para carpetas
FG_PINK='\[\033[38;5;205m\]'   # Rosa/Magenta para Git
FG_WHITE='\[\033[38;5;15m\]'   # Blanco brillante
C_RESET='\[\033[0m\]'

# Función de Git mejorada (solo texto)
parse_git_branch() {
  git branch 2>/dev/null | sed -e '/^[^*]/d' -e 's/* \(.*\)/ \1/'
}

# Valgrind debug flags
export DEBUGINFOD_URLS="https://debuginfod.archlinux.org"

# Prompt estilo "Minimal-Warm"
export PS1="${FG_ORANGE}\u${FG_WHITE} ${FG_WHITE}\h ${FG_BLUE}\w${FG_PINK}\$(parse_git_branch)${FG_WHITE} ❯ ${C_RESET}"

alias clean='echo "--- Limpiando caché de paquetes ---" && sudo paccache -rk 2 && echo "--- Eliminando huérfanos ---" && (sudo pacman -Rs $(pacman -Qdtq) || echo "No hay huérfanos que eliminar") && echo "--- Limpiando logs antiguos ---" && sudo journalctl --vacuum-time=2weeks && echo "--- Limpiando caché de usuario ---" && rm -rf ~/.cache/* && echo "Sistema limpio!"'

up() {
  local levels=${1:-1}
  local dir=""

  for ((i=0; i<levels; i++)); do
      dir="../$dir"
  done

  cd "$dir"
}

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

[[ -f "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"
[[ -f "$HOME/.local/bin/env" ]] && . "$HOME/.local/bin/env"

. "$HOME/.local/share/../bin/env"
