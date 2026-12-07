#!/usr/bin/env python3
"""Derive a dark UI palette from the current wallpaper.

Reads the wallpaper path from awww's state file (or an explicit argument),
quantises it, picks the most characteristic saturated hue as the accent, then
builds a full dark palette around that hue. Emits JSON on stdout.

Usage: palette.py [wallpaper]

Keys: base mantle surface overlay subtext text accent accent2 good warn bad
"""

import json
import os
import sys
import colorsys

try:
    from PIL import Image
except ImportError:
    json.dump({}, sys.stdout)
    sys.exit(0)

STATE = os.path.expanduser("~/.cache/hypr/wallpaper.current")

# Catppuccin Frappe as the fallback, so the UI never renders unstyled
FALLBACK = {
    "base": "#303446", "mantle": "#292c3c", "surface": "#414559",
    "overlay": "#737994", "subtext": "#a5adce", "text": "#c6d0f5",
    "accent": "#ca9ee6", "accent2": "#8caaee",
    "good": "#a6d189", "warn": "#e5c890", "bad": "#e78284",
}


def clamp(v, lo=0.0, hi=1.0):
    return max(lo, min(hi, v))


def hexc(h, l, s):
    r, g, b = colorsys.hls_to_rgb(h % 1.0, clamp(l), clamp(s))
    return "#%02x%02x%02x" % (round(r * 255), round(g * 255), round(b * 255))


def wallpaper_path(argv):
    if len(argv) > 1:
        return os.path.expanduser(argv[1])
    if os.path.exists(STATE):
        with open(STATE) as fh:
            path = fh.read().strip()
            if path:
                return os.path.expanduser(path)
    return None


def candidates(path):
    """Return (count, (r, g, b)) for the quantised colours of the image."""
    im = Image.open(path).convert("RGB")
    im.thumbnail((180, 180))
    q = im.quantize(colors=12)
    pal = q.getpalette()
    out = []
    for count, idx in q.getcolors():
        r, g, b = pal[idx * 3: idx * 3 + 3]
        out.append((count, (r, g, b)))
    return out


def pick_accent(items):
    """Most present saturated mid-tone. Prefer vivid over merely common."""
    best, best_score = None, -1.0
    total = sum(c for c, _ in items) or 1
    for count, (r, g, b) in items:
        h, l, s = colorsys.rgb_to_hls(r / 255, g / 255, b / 255)
        if l < 0.10 or l > 0.92:
            continue
        share = count / total
        score = share * (0.20 + s) * (1.0 - abs(l - 0.55))
        if score > best_score:
            best_score, best = score, (h, l, s)
    return best


def build(accent_hls):
    h, _, s = accent_hls
    s = clamp(max(s, 0.38), 0.32, 0.78)

    accent_l = 0.70
    return {
        "base":    hexc(h, 0.135, s * 0.30),
        "mantle":  hexc(h, 0.112, s * 0.28),
        "surface": hexc(h, 0.225, s * 0.24),
        "overlay": hexc(h, 0.520, s * 0.18),
        "subtext": hexc(h, 0.745, s * 0.14),
        "text":    hexc(h, 0.930, s * 0.10),
        "accent":  hexc(h, accent_l, s),
        "accent2": hexc(h + 0.13, accent_l * 0.96, s * 0.80),
        # semantics keep their meaning, but take the accent's saturation
        # so red/green/yellow do not look pasted on
        "good":    hexc(0.319, 0.735, s * 0.75),
        "warn":    hexc(0.117, 0.760, s * 0.85),
        "bad":     hexc(0.994, 0.730, s * 0.90),
    }


def main():
    path = wallpaper_path(sys.argv)
    if not path or not os.path.exists(path):
        print(json.dumps(FALLBACK))
        return
    try:
        items = candidates(path)
        accent = pick_accent(items)
        if accent is None:
            raise ValueError("no suitable colour")
        print(json.dumps(build(accent)))
    except Exception:
        print(json.dumps(FALLBACK))


if __name__ == "__main__":
    main()
