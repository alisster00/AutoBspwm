#!/bin/bash
set -e  # detener en cualquier error

ruta=$(pwd)

# colores para mensajes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# verificar que los scripts existen
if [ ! -f "$ruta/install.sh" ]; then
    echo -e "${RED}[x] Error: No se encuentra install.sh en $ruta${NC}"
    exit 1
fi

if [ ! -f "$ruta/theme.sh" ]; then
    echo -e "${RED}[x] Error: No se encuentra theme.sh en $ruta${NC}"
    exit 1
fi

# dar permisos de ejecución
chmod +x "$ruta/install.sh"
chmod +x "$ruta/theme.sh"

# menú principal + logo
menu() {
    clear
    echo -e "${GREEN}#-------------------------------------------------------------#${NC}"
    echo -e "${GREEN}#                        31/07/2026                           #${NC}"
    echo -e "${GREEN}#-------------------------------------------------------------#${NC}"
    echo -e "${GREEN}#   By: ZLCube, xsJacksx, S4vitar, MrPr1ngles, Elisaelias02   #${NC}"
    echo -e "${GREEN}#-------------------------------------------------------------#${NC}"
    echo -e "${GREEN}#    ___        _       ______                                #${NC}"
    echo -e "${GREEN}#   / _ \      | |      | ___ \                               #${NC}"
    echo -e "${GREEN}#  / /_\ \_   _| |_ ___ | |_/ / ___ _ ____      ___ __ ___    #${NC}"
    echo -e "${GREEN}#  |  _  | | | | __/ _ \| ___ \/ __| '_ \ \ /\ / / '_ ' _ \   #${NC}"
    echo -e "${GREEN}#  | | | | |_| | || (_) | |_/ /\__ \ |_) \ V  V /| | | | | |  #${NC}"
    echo -e "${GREEN}#  \_| |_/\__,_|\__\___/\____/ |___/ .__/ \_/\_/ |_| |_| |_|  #${NC}"
    echo -e "${GREEN}#                                  | |                        #${NC}"
    echo -e "${GREEN}#                                  |_|                        #${NC}"
    echo -e "${GREEN}#                                                             #${NC}"
    echo -e "${GREEN}#-------------------------------------------------------------#${NC}"
    echo -e "${GREEN}# SELECCIONE SU SISTEMA OPERATIVO:                            #${NC}"
    echo -e "${GREEN}#-------------------------------------------------------------#${NC}"
    echo -e "${GREEN}# (1) Kali Linux                                              #${NC}"
    echo -e "${GREEN}# (2) Parrot OS                                               #${NC}"
    echo -e "${GREEN}# (3) Salir                                                   #${NC}"
    echo -e "${GREEN}#-------------------------------------------------------------#${NC}"
}

# actualizar el sistema según la distro (kali o parrot)
update_system() {
    local distro=$1
    
    case $distro in
        1)
            echo -e "${BLUE}[i] Actualizando Kali Linux...${NC}"
            sudo apt update
            sudo apt upgrade -y
            ;;
        2)
            echo -e "${BLUE}[i] Actualizando Parrot OS...${NC}"
            sudo apt update
            if command -v parrot-upgrade &>/dev/null; then
                sudo parrot-upgrade -y
            else
                sudo apt upgrade -y
            fi
            ;;
    esac
}

# función principal de instalación
# 	- actualiza el sistema
#	- ejecuta install para los paquetes y dependencias
#	- ejecutará theme.sh al final para escoger un tema
exec_install() {
    local distro=$1
    
    update_system "$distro"
    
    echo -e "${BLUE}[+] Ejecutando instalación principal...${NC}"
    ./install.sh
    
    echo -e "${BLUE}[*] Selecciona tu tema...${NC}"
    ./theme.sh
    
    echo -e "${GREEN}[i] Instalación completada.${NC}"
    echo -e "${YELLOW}[!]  La sesión se cerrará para aplicar los cambios.${NC}"
    echo -e "${YELLOW}[!]  Al volver a entrar, tu nuevo entorno BSPWM estará listo.${NC}"
}

# bucle principal
while true; do
    menu
    read -p "> " opcion
    
    case $opcion in
        1|2)
            exec_install "$opcion"
            break
            ;;
        3)
            echo -e "${YELLOW}[i] Saliendo...${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}[x] Opción inválida. Selecciona 1, 2 o 3${NC}"
            sleep 2
            ;;
    esac
done