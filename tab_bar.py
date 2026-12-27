"""Tab bar personalizada para kitty-fury (kitty >= 0.42).

- Nombre por defecto de pestaña: usuario㉿host (ej. kali㉿Kali)
- "×" en cada pestaña para cerrarla (clic izquierdo)
- "+" al final para abrir una pestaña nueva (clic izquierdo)
- Doble clic sobre una pestaña: renombrarla (nativo de kitty)
- Clic central sobre una pestaña: cerrarla (nativo de kitty)
"""

import getpass
import socket

from kitty.fast_data_types import Screen, get_options
from kitty.tab_bar import (
    DrawData,
    ExtraData,
    TabBarData,
    as_rgb,
    draw_tab_with_powerline,
)
from kitty.utils import color_as_int

opts = get_options()

_DEFAULT_NAME = f"{getpass.getuser()}㉿{socket.gethostname().split('.')[0]}"

_plus_hitbox = None   # (x0, x1) en celdas
_close_hitboxes = {}  # tab_id -> (x0, x1) en celdas


def _is_custom_title(title: str) -> bool:
    t = (title or "").strip()
    if not t:
        return False
    if "㉿" in t:
        return False
    # Títulos automáticos típicos (shell/prompt/exe)
    for marker in (": ~", ": /", "@", "~/", " - "):
        if marker in t:
            return False
    if t.lower() in {"zsh", "bash", "fish", "sh", "kitty", "tmux", "login"}:
        return False
    return True


def _tab_name(tab: TabBarData) -> str:
    t = (getattr(tab, "title", "") or "").strip()
    return t if _is_custom_title(t) else _DEFAULT_NAME


def _draw_plus(screen: Screen) -> int:
    global _plus_hitbox
    if screen.cursor.x > screen.columns - 4:
        _plus_hitbox = None
        return screen.cursor.x

    screen.cursor.fg = 0
    screen.cursor.bg = 0
    screen.draw(" ")

    x0 = screen.cursor.x
    screen.cursor.fg = as_rgb(color_as_int(opts.color2))
    screen.cursor.bg = as_rgb(color_as_int(opts.tab_bar_background or opts.background))
    screen.cursor.bold = True
    screen.draw(" + ")
    screen.cursor.bold = False
    _plus_hitbox = (x0, screen.cursor.x)

    screen.cursor.fg = 0
    screen.cursor.bg = 0
    return screen.cursor.x


def draw_tab(
    draw_data: DrawData,
    screen: Screen,
    tab: TabBarData,
    before: int,
    max_title_length: int,
    index: int,
    is_last: bool,
    extra_data: ExtraData,
) -> int:
    name = _tab_name(tab)
    new_draw_data = draw_data._replace(
        title_template=" " + name + "  × ",
        active_title_template=" " + name + "  × ",
    )

    end = draw_tab_with_powerline(
        new_draw_data,
        screen,
        tab,
        before,
        max_title_length,
        index,
        is_last,
        extra_data,
    )

    # Zona de la "×" (últimas celdas del tab, con margen generoso)
    _close_hitboxes[tab.tab_id] = (max(before, end - 4), end)

    if is_last:
        _draw_plus(screen)

    return screen.cursor.x


# --- Manejo de clics (best-effort) ---
def _install():
    try:
        from kitty.tab_bar import TabBar
        from kitty.tabs import TabManager
        from kitty.boss import get_boss
        from kitty.fast_data_types import GLFW_MOUSE_BUTTON_LEFT, GLFW_PRESS

        if not getattr(TabBar, "_fury_patched", False):
            old_tab_id_at = TabBar.tab_id_at

            def tab_id_at(self, x, y):
                # "+" como botón sintético (id < 0) => kitty abre pestaña nueva
                try:
                    if _plus_hitbox is not None and self.laid_out_once:
                        g = self.window_geometry
                        if g.left <= x < g.right and g.top <= y < g.bottom:
                            cx = (x - g.left) // self.cell_width
                            x0, x1 = _plus_hitbox
                            if x0 <= cx < x1:
                                return -1
                except Exception:
                    pass
                return old_tab_id_at(self, x, y)

            TabBar.tab_id_at = tab_id_at
            TabBar._fury_patched = True

        if not getattr(TabManager, "_fury_patched", False):
            old_handle = TabManager.handle_tab_bar_mouse

            def handle_tab_bar_mouse(self, x, y, button, modifiers, action):
                try:
                    # Cerrar al pulsar la "×" (en PRESS, respuesta inmediata)
                    if button == GLFW_MOUSE_BUTTON_LEFT and action == GLFW_PRESS:
                        tab_id = self.tab_bar.tab_id_at(int(x), int(y))
                        if tab_id > 0:
                            hb = _close_hitboxes.get(tab_id)
                            if hb is not None:
                                g = self.tab_bar.window_geometry
                                cx = (int(x) - g.left) // self.tab_bar.cell_width
                                x0, x1 = hb
                                if x0 <= cx <= x1:
                                    tab = self.tab_for_id(tab_id)
                                    if tab is not None:
                                        get_boss().close_tab(tab)
                                    return
                    # "+" se resuelve por tab_id_at() devolviendo -1 (camino nativo)
                except Exception:
                    pass
                return old_handle(self, x, y, button, modifiers, action)

            TabManager.handle_tab_bar_mouse = handle_tab_bar_mouse
            TabManager._fury_patched = True

    except Exception:
        pass


_install()
