#!/usr/bin/env bash
# Instalador de la terminal Kitty personalizada para Kali Linux (XFCE)
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT="$REPO_DIR/$(basename "${BASH_SOURCE[0]}")"
FONDO="fondo-terminal.png"
ICON="kitty-fury.png"   # icono propio de la shell para el lanzador del panel

# Si se ejecuta con sudo, instalar para el usuario real (no para root)
if [ "$(id -u)" -eq 0 ] && [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
    TARGET_USER="$SUDO_USER"
    TARGET_HOME="$(getent passwd "$SUDO_USER" | cut -d: -f6)"
else
    TARGET_USER="$(id -un)"
    TARGET_HOME="$HOME"
fi
CONF_DIR="$TARGET_HOME/.config/kitty"
echo "Instalando para el usuario: $TARGET_USER ($CONF_DIR)"

# Añade un lanzador de Kitty al panel de XFCE, justo después del de la terminal
anclar_en_panel() {
    if ! command -v xfconf-query >/dev/null 2>&1 || ! pgrep -u "$(id -u)" -x xfce4-panel >/dev/null 2>&1; then
        echo "      No se detecta el panel de XFCE en esta sesión; se omite este paso."
        return 0
    fi
    local PANEL_DIR="$HOME/.config/xfce4/panel"
    local DESKTOP=/usr/share/applications/kitty.desktop
    [ -f "$DESKTOP" ] || { echo "      No se encuentra $DESKTOP; se omite."; return 0; }

    # Si ya hay un lanzador de Kitty, no hacer nada
    if grep -qsl '^Exec=kitty' "$PANEL_DIR"/launcher-*/*.desktop 2>/dev/null; then
        echo "      Kitty ya está anclada en el panel."
        return 0
    fi

    # Nuevo id de plugin = el mayor existente + 1
    local MAX NEW
    MAX=$(xfconf-query -c xfce4-panel -l | sed -n 's|^/plugins/plugin-\([0-9]\+\)$|\1|p' | sort -n | tail -1)
    NEW=$(( ${MAX:-0} + 1 ))

    # Buscar el lanzador de la terminal actual (QTerminal / terminal por defecto)
    local TERM_ID="" f id
    for f in "$PANEL_DIR"/launcher-*/*.desktop; do
        [ -f "$f" ] || continue
        if grep -qiE '^Exec=.*(qterminal|x-terminal-emulator|TerminalEmulator|xfce4-terminal|gnome-terminal|konsole)' "$f"; then
            id=$(basename "$(dirname "$f")"); TERM_ID=${id#launcher-}; break
        fi
    done

    # Elegir el panel que contiene esa terminal (o el primero)
    local PANEL="" p ids
    for p in $(xfconf-query -c xfce4-panel -l | sed -n 's|^\(/panels/panel-[0-9]\+\)/plugin-ids$|\1|p'); do
        [ -z "$PANEL" ] && PANEL=$p
        ids=$(xfconf-query -c xfce4-panel -p "$p/plugin-ids" | grep -E '^[0-9]+$')
        if [ -n "$TERM_ID" ] && echo "$ids" | grep -qx "$TERM_ID"; then PANEL=$p; break; fi
    done
    [ -n "$PANEL" ] || { echo "      No se encontró ningún panel; se omite."; return 0; }

    # Crear el lanzador
    mkdir -p "$PANEL_DIR/launcher-$NEW"
    cp "$DESKTOP" "$PANEL_DIR/launcher-$NEW/kitty.desktop"
    # Usar el icono propio de la shell si está disponible
    [ -f "$CONF_DIR/$ICON" ] || { [ -f "$REPO_DIR/$ICON" ] && mkdir -p "$CONF_DIR" && cp "$REPO_DIR/$ICON" "$CONF_DIR/$ICON"; }
    if [ -f "$CONF_DIR/$ICON" ]; then
        if grep -q '^Icon=' "$PANEL_DIR/launcher-$NEW/kitty.desktop"; then
            sed -i "s|^Icon=.*|Icon=$CONF_DIR/$ICON|" "$PANEL_DIR/launcher-$NEW/kitty.desktop"
        else
            echo "Icon=$CONF_DIR/$ICON" >> "$PANEL_DIR/launcher-$NEW/kitty.desktop"
        fi
    fi
    xfconf-query -c xfce4-panel -p "/plugins/plugin-$NEW" -n -t string -s launcher
    xfconf-query -c xfce4-panel -p "/plugins/plugin-$NEW/items" -n -a -t string -s kitty.desktop

    # Insertarlo en el panel después de la terminal (o en la 2ª posición)
    local args=() pos=0 inserted=0 i
    ids=$(xfconf-query -c xfce4-panel -p "$PANEL/plugin-ids" | grep -E '^[0-9]+$')
    for i in $ids; do
        args+=(-t int -s "$i"); pos=$((pos + 1))
        if [ "$inserted" -eq 0 ] && { [ "$i" = "$TERM_ID" ] || { [ -z "$TERM_ID" ] && [ "$pos" -eq 1 ]; }; }; then
            args+=(-t int -s "$NEW"); inserted=1
        fi
    done
    [ "$inserted" -eq 1 ] || args+=(-t int -s "$NEW")
    xfconf-query -c xfce4-panel -p "$PANEL/plugin-ids" "${args[@]}"

    xfce4-panel -r >/dev/null 2>&1 &
    echo "      Kitty anclada en el panel."
}

# Permite repetir solo este paso: bash install.sh --solo-panel
if [ "${1:-}" = "--solo-panel" ]; then
    anclar_en_panel || echo "      No se pudo anclar Kitty en el panel."
    exit 0
fi

echo "[1/5] Instalando Kitty y la fuente Fira Code..."
sudo apt update
sudo apt install -y kitty fonts-firacode

echo "[2/5] Guardando copia de seguridad de la configuración actual (si existe)..."
mkdir -p "$CONF_DIR"
if [ -f "$CONF_DIR/kitty.conf" ]; then
    BACKUP="$CONF_DIR/kitty.conf.backup-$(date +%Y%m%d-%H%M%S)"
    cp "$CONF_DIR/kitty.conf" "$BACKUP"
    echo "      Copia guardada en: $BACKUP"
fi

echo "[3/5] Copiando configuración y fondo a $CONF_DIR..."
cp "$REPO_DIR/kitty.conf" "$CONF_DIR/kitty.conf"
[ -f "$REPO_DIR/tab_bar.py" ] && cp "$REPO_DIR/tab_bar.py" "$CONF_DIR/tab_bar.py"
cp "$REPO_DIR/$FONDO" "$CONF_DIR/$FONDO"
[ -f "$REPO_DIR/$ICON" ] && cp "$REPO_DIR/$ICON" "$CONF_DIR/$ICON"
# Asegura que la ruta del fondo apunte a la carpeta de este usuario
if grep -q '^background_image ' "$CONF_DIR/kitty.conf"; then
    sed -i "s|^background_image .*|background_image $CONF_DIR/$FONDO|" "$CONF_DIR/kitty.conf"
else
    echo "background_image $CONF_DIR/$FONDO" >> "$CONF_DIR/kitty.conf"
fi
# Si se ejecutó con sudo, devolver los archivos al usuario
if [ "$(id -u)" -eq 0 ] && [ "$TARGET_USER" != "root" ]; then
    chown "$TARGET_USER:$TARGET_USER" "$TARGET_HOME/.config"
    chown -R "$TARGET_USER:$TARGET_USER" "$TARGET_HOME/.config/kitty"
fi

echo "[4/5] Poniendo Kitty como terminal por defecto del sistema..."
if update-alternatives --list x-terminal-emulator 2>/dev/null | grep -qx /usr/bin/kitty; then
    sudo update-alternatives --set x-terminal-emulator /usr/bin/kitty
else
    echo "      Kitty no está registrada en x-terminal-emulator; se omite este paso."
fi

echo "[5/5] Anclando Kitty en el panel de arriba..."
if [ "$(id -u)" -eq 0 ] && [ "$TARGET_USER" != "root" ]; then
    # Ejecutado con sudo: repetir este paso como el usuario real, en su sesión gráfica
    TARGET_UID="$(id -u "$TARGET_USER")"
    sudo -u "$TARGET_USER" env \
        HOME="$TARGET_HOME" \
        DISPLAY="${DISPLAY:-:0}" \
        XDG_RUNTIME_DIR="/run/user/$TARGET_UID" \
        DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$TARGET_UID/bus" \
        bash "$SCRIPT" --solo-panel \
        || echo "      No se pudo anclar Kitty; añádela a mano (mira el README)."
else
    anclar_en_panel || echo "      No se pudo anclar Kitty; añádela a mano (mira el README)."
fi

echo
echo "Listo. Abre Kitty desde el icono del panel (o con: kitty &)."
echo "Para que Ctrl+Alt+T también abra Kitty, mira el README."
