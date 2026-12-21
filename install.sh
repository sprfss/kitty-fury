#!/usr/bin/env bash
# Instalador de la terminal Kitty personalizada para Kali Linux (XFCE)
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONF_DIR="$HOME/.config/kitty"
FONDO="desdentado.png"

echo "[1/4] Instalando Kitty y la fuente DejaVu Sans Mono..."
sudo apt update
sudo apt install -y kitty fonts-dejavu-core

echo "[2/4] Guardando copia de seguridad de la configuración actual (si existe)..."
mkdir -p "$CONF_DIR"
if [ -f "$CONF_DIR/kitty.conf" ]; then
    BACKUP="$CONF_DIR/kitty.conf.backup-$(date +%Y%m%d-%H%M%S)"
    cp "$CONF_DIR/kitty.conf" "$BACKUP"
    echo "      Copia guardada en: $BACKUP"
fi

echo "[3/4] Copiando configuración y fondo a $CONF_DIR..."
cp "$REPO_DIR/kitty.conf" "$CONF_DIR/kitty.conf"
cp "$REPO_DIR/$FONDO" "$CONF_DIR/$FONDO"
# Asegura que la ruta del fondo apunte a la carpeta de este usuario
if grep -q '^background_image ' "$CONF_DIR/kitty.conf"; then
    sed -i "s|^background_image .*|background_image $CONF_DIR/$FONDO|" "$CONF_DIR/kitty.conf"
else
    echo "background_image $CONF_DIR/$FONDO" >> "$CONF_DIR/kitty.conf"
fi

echo "[4/4] Poniendo Kitty como terminal por defecto del sistema..."
if update-alternatives --list x-terminal-emulator 2>/dev/null | grep -qx /usr/bin/kitty; then
    sudo update-alternatives --set x-terminal-emulator /usr/bin/kitty
else
    echo "      Kitty no está registrada en x-terminal-emulator; se omite este paso."
fi

echo
echo "Listo. Cierra todas las ventanas de Kitty y ábrela de nuevo con: kitty &"
echo "Para que XFCE también la use (Ctrl+Alt+T, icono del panel), mira el README."
