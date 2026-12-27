<p align="center">
  <img src="captura.png" alt="Captura de la terminal Kitty personalizada" width="800" />
</p>

# Kitty personalizada para Kali Linux

Configuración de la terminal [Kitty](https://sw.kovidgoyal.net/kitty/) para Kali Linux con escritorio XFCE: tema Dracula con colores reforzados, cursor rosa, imagen de fondo, copiar al seleccionar y pegar con clic derecho.

> Imagen de fondo de la terminal: `fondo-terminal.png` (incluida en el repo y copiada a `~/.config/kitty/` al instalar).

## Instalación (4 comandos)

```bash
sudo apt update -y
git clone https://github.com/sprfss/kitty-fury.git
cd kitty-fury
bash install.sh
```

> Cuando termine la instalación puedes borrar la carpeta `kitty-fury` si quieres: el instalador ya copió todo lo necesario a `~/.config/kitty/`.

Después, cierra todas las ventanas de Kitty que tuvieras abiertas y abre la nueva haciendo clic en el icono de Kitty que se acaba de anclar en la barra superior (panel de XFCE).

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

El repositorio incluye `fondo-kali.png` como imagen recomendada de fondo de escritorio junto a la terminal para que la estética sea la mejor.

<p align="center">
  <img src="fondo-kali.png" alt="Fondo recomendado Kali" width="600" />
</p>

Para ponerlo como fondo de escritorio en Kali (XFCE), con la imagen en la carpeta raíz del repo:

1. Clic derecho en el escritorio → **Configuración del escritorio**.
2. En la pestaña **Fondo**, haz clic en el selector de carpeta y elige la carpeta `kitty-fury` (la del repo).
3. Selecciona `fondo-kali.png` de la lista.

## Cambiar la imagen de fondo de la terminal

El fondo de la terminal que trae la shell es `fondo-terminal.png` (ya incluida en el repo). Si quieres usar otra imagen, cópiala a `~/.config/kitty/` (en PNG), cambia la línea `background_image` en `~/.config/kitty/kitty.conf` con la ruta de tu imagen y recarga con `Ctrl+Shift+F5`.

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
- Pestañas arriba con estilo `powerline` inclinado (barra personalizada en `tab_bar.py`) y colores del tema.
- Cada pestaña muestra una `×` para cerrarla y la barra incluye un `+` para abrir una nueva pestaña.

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
