#!/bin/bash
set -e

# colores para mensajes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

ruta=$(pwd)
user=$(whoami)

# función para mostrar mensajes con formato
log() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

# función genérica para aplicar un tema
apply_theme() {
    local theme="$1"
    local theme_path="$ruta/Themes/$theme"
    
    if [ ! -d "$theme_path" ]; then
        log "$RED" "[x] Error: No se encuentra el tema '$theme' en $theme_path"
        return 1
    fi

    log "$BLUE" "[+] Aplicando tema: $theme"

    # eliminar configuraciones viejas (silenciosamente)
    rm -rf ~/.p10k.zsh 2>/dev/null
    rm -rf ~/.config/bspwm 2>/dev/null
    rm -rf ~/.config/bin 2>/dev/null
    rm -rf ~/.config/picom 2>/dev/null
    rm -rf ~/.config/polybar 2>/dev/null
    rm -rf ~/.config/rofi 2>/dev/null
    rm -rf ~/.config/Wallpaper 2>/dev/null
    rm -rf ~/.config/kitty 2>/dev/null

    # copiar nuevos archivos (silenciosamente)
    cp -v "$theme_path/.p10k.zsh" ~/.p10k.zsh 2>/dev/null
    sudo cp -v "$theme_path/.p10k.zsh-root" /root/.p10k.zsh 2>/dev/null

    # determinar directorio de configuración
    if [ -d "$theme_path/Config" ]; then
        config_dir="$theme_path/Config"
    elif [ -d "$theme_path/config" ]; then
        config_dir="$theme_path/config"
    else
        log "$YELLOW" "[!] No se encontró Config/ ni config/ en $theme_path"
        config_dir=""
    fi

    if [ -n "$config_dir" ]; then
        # copiar subdirectorios relevantes (silenciosamente)
        for sub in bspwm bin picom polybar rofi kitty Wallpaper; do
            if [ -d "$config_dir/$sub" ]; then
                cp -rv "$config_dir/$sub" ~/.config/ 2>/dev/null
            fi
        done
    fi

    # cambiar propietario y permisos (silenciosamente)
    if [ -d ~/.config/bin ]; then
        chown -R "$user:$user" ~/.config/bin 2>/dev/null
        chmod +x ~/.config/bin/*.sh 2>/dev/null || true
    fi
    chmod +x ~/.config/bspwm/bspwmrc 2>/dev/null || true
    [ -f ~/.config/bspwm/scripts/bspwm_resize ] && chmod +x ~/.config/bspwm/scripts/bspwm_resize 2>/dev/null
    [ -f ~/.config/polybar/launch.sh ] && chmod +x ~/.config/polybar/launch.sh 2>/dev/null

    log "$GREEN" "[+] Tema $theme aplicado correctamente."
}

# verificar que zenity está instalado
if ! command -v zenity &>/dev/null; then
    log "$YELLOW" "[!] zenity no está instalado. Instalando..."
    sudo apt install -y zenity > /dev/null 2>&1
fi

# seleccionar tema BSPWM
log "$BLUE" "[+] Selecciona tu tema para BSPWM:"
selected_theme=$(zenity --list \
    --title="Selector de temas BSPWM" \
    --column="Temas disponibles" \
    "Pacman" "Parrot" "S4vi" "Cinnamoroll" "Pink" "ZLCube" "Legion" "Kazerg" "Zeneapp" \
    --width=400 --height=400 2>/dev/null)

if [ -z "$selected_theme" ]; then
    log "$RED" "[x] No se seleccionó ningún tema. Saliendo..."
    exit 0
fi

# aplicar el tema seleccionado
apply_theme "$selected_theme"

# seleccionar tema de Rofi
log "$BLUE" "[+] Selecciona tu tema para Rofi:"

# ejecutar rofi-theme-selector silenciosamente
rofi-theme-selector 2>/dev/null >/dev/null || true

# mensaje final
log "$GREEN" "[+] Temas aplicados correctamente."
log "$YELLOW" "[!] La sesión se cerrará en 5 segundos..."
sleep 5

# cerrar sesión para aplicar cambios
log "$GREEN" "[+] Cerrando sesión..."
pkill -KILL -u "$user"