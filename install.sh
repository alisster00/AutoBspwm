#!/bin/bash

set -e  # detener en cualquier error

if [ "$(whoami)" == "root" ]; then
    echo "No ejecutar como root" >&2
    exit 1
fi

ruta=$(pwd)
user=$(whoami)

# colores para mensajes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

# verificar directorios necesarios
for dir in Config fonts Wallpaper scripts rofi; do
    if [ ! -d "$ruta/$dir" ]; then
        echo -e "{RED}[x] Error: No se encuentra $dir en $ruta" >&2
        exit 1
    fi
done

# echo -e "{GREEN} [i] Actualizando repositorios e instalando dependencias..."
log "$GREEN" "[i] Actualizando repositorios e instalando dependencias..."
sudo apt update
sudo apt install -y \
    build-essential git vim \
    libxcb-util-dev libxcb-ewmh-dev libxcb-randr0-dev libxcb-icccm4-dev \
    libxcb-keysyms1-dev libxcb-xinerama0-dev libasound2-dev libxcb-xtest0-dev \
    libxcb-shape0-dev \
    cmake cmake-data pkg-config python3-sphinx libcairo2-dev libxcb1-dev \
    libxcb-composite0-dev python3-xcbgen xcb-proto libxcb-image0-dev \
    libxcb-ewmh-dev libxcb-icccm4-dev libxcb-xkb-dev libxcb-xrm-dev \
    libxcb-cursor-dev libpulse-dev libjsoncpp-dev libmpdclient-dev \
    libuv1-dev libnl-genl-3-dev \
    meson ninja-build \
    libxext-dev libxcb-damage0-dev libxcb-xfixes0-dev libxcb-render-util0-dev \
    libxcb-render0-dev libxcb-present-dev libxcb-xinerama0-dev libpixman-1-dev \
    libdbus-1-dev libconfig-dev libgl1-mesa-dev libpcre2-dev libevdev-dev \
    uthash-dev libev-dev libx11-xcb-dev libxcb-glx0-dev libpcre3 libpcre3-dev \
    kitty feh scrot scrub rofi xclip plocate ranger wmname acpi bspwm sxhkd \
    imagemagick cmatrix zenity fastfetch zsh-syntax-highlighting zsh-autosuggestions \
    zsh bat

# crear carpeta de repositorios
mkdir -p ~/github

log "$YELLOW" "[i] Compilando polybar desde fuente..."
cd ~/github
[ -d polybar ] || git clone --recursive https://github.com/polybar/polybar
cd polybar
mkdir -p build && cd build
cmake ..
make -j$(nproc)
sudo make install

log "$YELLOW" "[i] Compilando picom desde fuente..."
cd ~/github
[ -d picom ] || git clone https://github.com/ibhagwan/picom.git
cd picom
git submodule update --init --recursive
meson --buildtype=release . build
ninja -C build
sudo ninja -C build install

log "$GREEN" "[+] Instalando Powerlevel10k..."
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ~/.powerlevel10k
sudo git clone --depth=1 https://github.com/romkatv/powerlevel10k.git /root/.powerlevel10k

echo "${GREEN}[+] Configurando tema Nord para Rofi..."
mkdir -p ~/.config/rofi/themes
[ -f "$ruta/rofi/nord.rasi" ] && cp "$ruta/rofi/nord.rasi" ~/.config/rofi/themes/

# instalar lsd (descargando la última versión desde GitHub)
log "$GREEN" "[+] Descargando e instalando LSD (última versión)..."

LSD_VERSION=$(curl -s https://api.github.com/repos/lsd-rs/lsd/releases/latest | grep -Po '"tag_name": "\K[^"]*')
wget -q "https://github.com/lsd-rs/lsd/releases/download/$LSD_VERSION/lsd_${LSD_VERSION}_amd64.deb" -O /tmp/lsd.deb
sudo apt install -y /tmp/lsd.deb
rm -f /tmp/lsd.deb

echo "${GREEN}[+] Instalando fuentes..."
[ -d "$ruta/fonts/HNF" ] && sudo cp -v "$ruta/fonts/HNF/"* /usr/local/share/fonts/
[ -d "$ruta/Config/polybar/fonts" ] && sudo cp -v "$ruta/Config/polybar/fonts/"* /usr/share/fonts/truetype/
sudo fc-cache -fv

echo "[+] Configurando Wallpapers..."
mkdir -p ~/Wallpaper ~/ScreenShots
[ -d "$ruta/Wallpaper" ] && cp -v "$ruta/Wallpaper/"* ~/Wallpaper/

echo "[+] Copiando archivos de configuración..."
CONFIG_DIRS="bspwm polybar picom rofi bin sxhkd kitty"
for dir in $CONFIG_DIRS; do
    if [ -d "$ruta/Config/$dir" ]; then
        rm -rf ~/.config/$dir
        cp -rv "$ruta/Config/$dir" ~/.config/
    else
        echo "Advertencia: $ruta/Config/$dir no existe" >&2
    fi
done

echo "[i] Configurando ZSH..."
if [ -f "$ruta/.zshrc" ]; then
    cp -v "$ruta/.zshrc" ~/.zshrc
    sudo cp -v "$ruta/.zshrc" /root/.zshrc
fi
if [ -f "$ruta/.p10k.zsh" ]; then
    cp -v "$ruta/.p10k.zsh" ~/.p10k.zsh
    sudo cp -v "$ruta/.p10k.zsh-root" /root/.p10k.zsh 2>/dev/null || true
fi

# detectar si bat o batcat está instalado y ajustar alias en .zshrc
if command -v bat &>/dev/null; then
    BAT_CMD="bat"
elif command -v batcat &>/dev/null; then
    BAT_CMD="batcat"
else
    BAT_CMD="cat"  # fallback
fi
sed -i "s|/bin/batcat|/usr/bin/$BAT_CMD|g" ~/.zshrc
sudo sed -i "s|/bin/batcat|/usr/bin/$BAT_CMD|g" /root/.zshrc

echo "[+] Copiando scripts a /usr/local/bin/"
SCRIPT_DIR="/usr/local/bin"
for script in whichSystem.py screenshot settarget kitty_start; do
    if [ -f "$ruta/scripts/$script" ]; then
        sudo cp -v "$ruta/scripts/$script" "$SCRIPT_DIR/"
        sudo chmod +x "$SCRIPT_DIR/$script"
    fi
done

echo "[+] Instalando plugin sudo para ZSH..."
sudo mkdir -p /usr/share/zsh-sudo
sudo wget -q -O /usr/share/zsh-sudo/sudo.plugin.zsh \
    https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/plugins/sudo/sudo.plugin.zsh

# ssegurar que el plugin se cargue
if ! grep -q "zsh-sudo" ~/.zshrc; then
    echo "source /usr/share/zsh-sudo/sudo.plugin.zsh" >> ~/.zshrc
fi

echo "[i] Cambiando la shell a ZSH..."
if [ "$SHELL" != "$(which zsh)" ]; then
    sudo chsh -s "$(which zsh)" "$user"
fi

echo "[i] Asignando permisos..."
chmod +x ~/.config/bspwm/bspwmrc
[ -f ~/.config/bspwm/scripts/bspwm_resize ] && chmod +x ~/.config/bspwm/scripts/bspwm_resize
chown -R "$user:$user" ~/.config/bin 2>/dev/null || true
chmod +x ~/.config/bin/*.sh 2>/dev/null || true
[ -f ~/.config/polybar/launch.sh ] && chmod +x ~/.config/polybar/launch.sh

echo "[+] Instalación completada."
