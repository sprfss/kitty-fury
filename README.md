<p align="center">
  <img src="captura.png" alt="Captura de la terminal Kitty personalizada" width="800" />
</p>

# Kitty personalizada para Kali Linux

Configuración de la terminal [Kitty](https://sw.kovidgoyal.net/kitty/) para Kali Linux con escritorio XFCE: tema Dracula con colores reforzados, cursor rosa, imagen de fondo, copiar al seleccionar y pegar con clic derecho.

> El fondo recomendado para la terminal ya viene en el repo: `fondo-kali.png` (se copia a `~/.config/kitty/` al instalar).

## Instalación (4 comandos)

```bash
sudo apt install -y git
git clone https://github.com/TU_USUARIO/kitty-fury.git
cd kitty-fury
bash install.sh
```

Después cierra todas las ventanas de Kitty y ábrela de nuevo (`kitty &`).

El script:

1. Instala `kitty` y la fuente `fonts-firacode` desde los repositorios de Kali.
2. Hace una copia de seguridad de tu `~/.config/kitty/kitty.conf` si ya existía.
3. Copia `kitty.conf` y la imagen de fondo a `~/.config/kitty/`.
4. Pone Kitty como terminal por defecto del sistema (`x-terminal-emulator`).
5. Ancla Kitty en el panel de arriba, justo al lado de la terminal de Kali, con un icono propio de la shell (`kitty-fury.png`, el dragón).

> Funciona tanto con `bash install.sh` (pide la contraseña cuando la necesita) como con `sudo bash install.sh`. En ambos casos la configuración se instala para tu usuario y Kitty se ancla en el panel de arriba, junto a la terminal. Si por lo que sea el icono no apareciera, puedes repetir solo ese paso con `bash install.sh --solo-panel`.

### Paso opcional: que Ctrl+Alt+T abra Kitty

Configuración → Aplicaciones favoritas → Utilidades → Emulador de terminal → Kitty.

### Aviso "Failed to enable transparency"

Es normal en máquinas virtuales sin aceleración 3D: Kitty avisa de que no hay compositor para la transparencia, pero funciona igual con la imagen de fondo.

## Fondo de escritorio incluido

El repositorio trae un fondo de escritorio diseñado para combinar con esta terminal: `Kali-Dracula-4K.png` (3840×2160), con un degradado oscuro en tonos Dracula, resplandores morado y verde y el dragón de Kali como marca de agua muy sutil.

<p align="center">
  <img src="Kali-Dracula-4K.png" alt="Fondo de escritorio Kali Dracula" width="600" />
</p>

Para ponerlo como fondo de escritorio en Kali (XFCE), desde la carpeta del repositorio:

```bash
mkdir -p ~/Imágenes && cp Kali-Dracula-4K.png ~/Imágenes/
for p in $(xfconf-query -c xfce4-desktop -l | grep last-image); do xfconf-query -c xfce4-desktop -p "$p" -s ~/Imágenes/Kali-Dracula-4K.png; done
```

También puedes hacerlo con el ratón: clic derecho en el escritorio → Configuración del escritorio → elige la imagen.

## Cambiar la imagen de fondo de la terminal

Guarda la nueva imagen en `~/.config/kitty/`. Kitty necesita la imagen en PNG; si tu imagen es `.jpg` o `.webp`, conviértela así (requiere `sudo apt install -y imagemagick`):

```bash
convert ~/Downloads/mi-imagen.jpg ~/.config/kitty/mi-fondo.png
```

Luego cambia esta línea de `~/.config/kitty/kitty.conf` con el nombre de tu imagen:

```
background_image /home/TU_USUARIO/.config/kitty/mi-fondo.png
```

Y pulsa `Ctrl+Shift+F5` dentro de Kitty para recargar.

Si la imagen distrae al leer:

- Sube `background_tint` (por ejemplo a `0.8`): el color del tema tapa más la imagen.
- O conviértela desenfocada y oscurecida:
  ```bash
  convert ~/Downloads/mi-imagen.jpg -blur 0x8 -brightness-contrast -30x0 ~/.config/kitty/mi-fondo.png
  ```

## Atajos útiles

| Atajo | Acción |
| --- | --- |
| Seleccionar con el ratón | Copia al portapapeles |
| Clic derecho | Pega |
| `Ctrl+Shift+C` / `Ctrl+Shift+V` | Copiar / pegar |
| `Ctrl+Shift+T` | Nueva pestaña |
| `Ctrl+Shift+=` / `Ctrl+Shift+-` | Agrandar / reducir la letra (temporal) |
| `Ctrl+Shift+F5` | Recargar la configuración |

## Cómo se hizo esta terminal

Todo está en un único archivo, `~/.config/kitty/kitty.conf`. Estas son las decisiones que se tomaron:

**Tipografía**
- `font_family Fira Code` y `font_size 13`. Fuente con ligaduras, legible y nítida para terminal.

**Cursor rosa de bloque**
- `cursor #ff79c6` (el rosa de Dracula) y `cursor_text_color #282a36`.
- `cursor_shape block`, `cursor_blink_interval 0` y `shell_integration no-cursor`: bloque fijo (sin parpadeo) y sin que la integración de zsh lo cambie a barra al escribir en el prompt.

**Copiar y pegar**
- `copy_on_select clipboard`: lo que seleccionas se copia solo.
- `mouse_map right press ungrabbed paste_from_clipboard`: pega con clic derecho.

**Fondo con imagen en lugar de transparencia**
- La idea inicial era transparencia real con `background_opacity 0.9`, pero eso necesita un compositor con aceleración gráfica. En Kali dentro de VMware sin aceleración 3D, el compositor de XFCE no funciona (aviso `Unsupported GL renderer (llvmpipe)`) y Kitty muestra *"Failed to enable transparency"*.
- Como alternativa se usa una imagen de fondo: `background_image`, `background_image_layout cscaled` (cubre la ventana sin deformarla) y `background_tint 0.7` (oscurece la imagen con el color del tema para que el texto se lea).
- No se usa picom. Si tu equipo sí tiene compositor, `background_opacity 0.9` dará transparencia real además del fondo.

**Contraste del texto**
- `text_composition_strategy 1.2 45`: letras algo más gruesas.
- Colores Dracula reforzados (`color1`–`color14`): versiones más vivas del rojo, verde, amarillo, lila, rosa y cian, para que la salida de `ls`, `ip a` y el prompt destaquen sobre la imagen.
- `color8 #a5b6e9`: el gris azulado de Dracula (`#6272a4`, que usan por ejemplo los archivos `.bak` en `ls`), aclarado para que se lea.

**Ventana**
- `window_padding_width 4 12`: margen de 4 px arriba y abajo y 12 px a los lados.
- `confirm_os_window_close 0`: cierra sin pedir confirmación.
- Pestañas arriba con estilo `powerline` inclinado y colores del tema.

**Rendimiento**
- `input_delay 0`: procesa las teclas al momento (sin micro-espera de agrupado).
- `repaint_delay 6`: redibuja antes que el valor por defecto, para una sensación más fluida.
- `sync_to_monitor yes`: evita tearing manteniendo sincronía con el monitor.
- `cursor_blink_interval 0`: cursor fijo (sin parpadeo), lo que evita redibujos periódicos.

## Desinstalar

```bash
sudo apt remove -y kitty
rm -r ~/.config/kitty
```

