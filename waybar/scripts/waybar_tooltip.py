"""Shared tooltip look for the waybar Python scripts in this folder.

Every tooltip is a card: a big hero value, a label under it, faint sublines,
an optional bar, then a small footer, with no rules or borders. Bars fill from the left.
The hero takes the state colour, and a live dot marks something ongoing.
Colours are read from ~/.config/waybar/theme.css (matugen), falling back to colors.css,
so they follow theme changes automatically.
"""
import html
import json
import os

BAR_CELLS = 10
FOOT_SEP = "   ·   "


def _load_theme_colors(path):
    colors = {}
    if not os.path.exists(path):
        return colors
    with open(path) as f:
        for line in f:
            line = line.strip()
            if not line.startswith("@define-color"):
                continue
            parts = line.split()
            if len(parts) >= 3:
                colors[parts[1]] = parts[2].rstrip(";")
    return colors


_THEME = _load_theme_colors(os.path.expanduser("~/.config/waybar/theme.css")) or \
         _load_theme_colors(os.path.expanduser("~/.config/waybar/colors.css"))

def _theme(name, fallback):
    return _THEME.get(name, fallback)


def _brighten(hex_color, factor=1.15):
    """Lighten a #rrggbb colour by *factor* (clamped at 255)."""
    hex_color = hex_color.lstrip("#")
    r, g, b = (int(hex_color[i:i + 2], 16) for i in (0, 2, 4))
    r = min(255, int(r * factor))
    g = min(255, int(g * factor))
    b = min(255, int(b * factor))
    return f"#{r:02x}{g:02x}{b:02x}"


# Colours from the Material palette in theme.css
OK   = _brighten(_theme("primary", "#0052dc"))      # primary: connected, up to date, charging
WARN = _brighten(_theme("on_tertiary", "#675687"))  # tertiary: attention, pending, in use
ALERT = _brighten(_theme("error", "#ba1a1a"))       # error: low battery, hot, recording


def esc(text):
    return html.escape(str(text), quote=False)


def head(text):
    return f"<span size='large' weight='bold'>{esc(text)}</span>"


def hero(value, color=None):
    tint = f" foreground='{color}' background='{color}' bgalpha='18%'" if color else ""
    return f"<span size='xx-large' weight='bold'{tint}>{esc(value)}</span>"


def sub(text):
    return f"<span alpha='75%'>{esc(text)}</span>"


def dot(color):
    return f"<span foreground='{color}'>●</span> "


def bar(filled, total=BAR_CELLS):
    filled = max(0, min(int(round(filled)), total))
    off = f"<span alpha='25%'>{'━' * (total - filled)}</span>" if filled < total else ""
    return off + "━" * filled


def footer(*items):
    parts = [esc(i) for i in items if i]
    if not parts:
        return ""
    return f"<span alpha='45%' size='small'>{FOOT_SEP.join(parts)}</span>"


def card(hero_value=None, label="", subs=(), color=None, live=None, bar_line=None, foot=None):
    lines = []
    if hero_value is not None:
        lines.append(hero(hero_value, color))
        if label:
            lines.append(sub(label))
    elif label:
        lines.append(head(label))
    for i, s in enumerate(x for x in subs if x):
        line = sub(s)
        if i == 0 and live:
            line = dot(live) + line
        lines.append(line)
    if bar_line is not None:
        lines.append(bar_line)
    if foot:
        lines.append(foot)
    return "\n".join(lines)


def emit(text, cls, tip, alt=None):
    out = {"text": text, "class": cls, "tooltip": tip}
    if alt is not None:
        out["alt"] = alt
    print(json.dumps(out))
