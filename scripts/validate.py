#!/usr/bin/env python3
"""Validate every theme in themes/: schema, official palette values and contrast on glass.

    python3 scripts/validate.py
"""
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build import PALETTE  # noqa: E402

THEMES = Path(__file__).resolve().parent.parent / "themes"
HEX6, HEX8 = re.compile(r"^#[0-9a-f]{6}$"), re.compile(r"^#[0-9a-f]{6}([0-9a-f]{2})?$")
ROLES = {"background", "canvas", "chrome", "surface", "popover", "raised", "hover", "selected", "border",
         "input", "foreground", "muted", "dim", "selection", "accent", "accent_foreground", "solid",
         "solid_foreground", "working", "blocked", "done", "idle", "unknown"}


def luminance(h):
    def lin(v):
        v /= 255
        return v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4
    r, g, b = (int(h[i:i + 2], 16) for i in (1, 3, 5))
    return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)


def blend(fg, bg, alpha):
    ch = [round(int(fg[i:i + 2], 16) * alpha + int(bg[i:i + 2], 16) * (1 - alpha)) for i in (1, 3, 5)]
    return "#%02x%02x%02x" % tuple(ch)


def contrast(a, b):
    la, lb = sorted((luminance(a), luminance(b)), reverse=True)
    return (la + 0.05) / (lb + 0.05)


def main():
    errors, notes = [], []
    for path in sorted(THEMES.glob("*.json")):
        t = json.loads(path.read_text())
        flavor = path.stem.removeprefix("herdr-glass-catppuccin").lstrip("-") or "mocha"
        pal = {k: "#" + v for k, v in PALETTE[flavor].items()}
        err = lambda m: errors.append(f"{path.name}: {m}")  # noqa: E731

        for key in ("background", "foreground", "selection", "cursor"):
            if not HEX6.match(t.get(key, "")):
                err(f"{key} must be #rrggbb")
        if len(t.get("ansi", [])) != 16 or not all(HEX6.match(x) for x in t["ansi"]):
            err("ansi must be 16 #rrggbb colors")
        colors = t.get("colors", {})
        if set(colors) != ROLES:
            err(f"colors keys differ: missing {sorted(ROLES - set(colors))}, extra {sorted(set(colors) - ROLES)}")
        for k, v in colors.items():
            if not HEX8.match(v):
                err(f"colors.{k} is not a hex color: {v}")
        # Every opaque value has to be a real palette color, never an invented one.
        for k, v in list(colors.items()) + [(k, t[k]) for k in ("background", "foreground", "selection", "cursor")] \
                + [(f"ansi[{i}]", v) for i, v in enumerate(t["ansi"])]:
            if v[:7] not in pal.values():
                err(f"{k} {v} is not in the Catppuccin {flavor} palette")

        # The Git panel's branch pill draws text in `background` unless patched to `solid_foreground` (see README),
        # so below 25% opaque that text is unreadable. Above it, the glass still shows through.
        if int(colors["background"][7:] or "ff", 16) < 0x40:
            err(f"{path.name}: colors.background is too transparent for text drawn in it (alpha < 40)")

        # Worst case for text on glass: the translucent bar over pure white and pure black backdrops.
        # These are extremes only reported as notes; the blur softens a real wallpaper.
        chrome, alpha = colors["chrome"][:7], int(colors["chrome"][7:], 16) / 255
        for text_role, floor in (("foreground", 4.5), ("muted", 4.5), ("dim", 3.0)):
            for backdrop in ("#ffffff", "#000000"):
                ratio = contrast(colors[text_role][:7], blend(chrome, backdrop, alpha))
                if ratio < floor:
                    notes.append(f"{path.name}: {text_role} on chrome over {backdrop} is {ratio:.1f}:1 (< {floor})")
    for n in notes:
        print("note:", n)
    for e in errors:
        print("error:", e, file=sys.stderr)
    if errors:
        sys.exit(1)
    print(f"{len(list(THEMES.glob('*.json')))} themes OK")


if __name__ == "__main__":
    main()
