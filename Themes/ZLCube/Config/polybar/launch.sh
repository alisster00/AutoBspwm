#!/usr/bin/env bash

# Terminar instancias existentes
pkill polybar 2>/dev/null
while pgrep -u $UID -x polybar >/dev/null 2>&1; do
    sleep 0.5
done

# Detectar monitores (si hay múltiples)
if type "xrandr" > /dev/null 2>&1; then
    MONITORS=$(xrandr --query | grep " connected" | cut -d" " -f1)
    for m in $MONITORS; do
        export MONITOR=$m
        
        # Barras inferiores (current.ini)
        polybar log -c ~/.config/polybar/current.ini &
        polybar secondary -c ~/.config/polybar/current.ini &
        polybar terciary -c ~/.config/polybar/current.ini &
        polybar quaternary -c ~/.config/polybar/current.ini &
        polybar quinary -c ~/.config/polybar/current.ini &
        polybar top -c ~/.config/polybar/current.ini &
        polybar primary -c ~/.config/polybar/current.ini &
        
        # Barra de workspaces (workspace.ini)
        polybar primary -c ~/.config/polybar/workspace.ini &
    done
else
    # Fallback: sin xrandr
    polybar log -c ~/.config/polybar/current.ini &
    polybar secondary -c ~/.config/polybar/current.ini &
    polybar terciary -c ~/.config/polybar/current.ini &
    polybar quaternary -c ~/.config/polybar/current.ini &
    polybar quinary -c ~/.config/polybar/current.ini &
    polybar top -c ~/.config/polybar/current.ini &
    polybar primary -c ~/.config/polybar/current.ini &
    polybar primary -c ~/.config/polybar/workspace.ini &
fi

echo "[+] Polybar iniciado"