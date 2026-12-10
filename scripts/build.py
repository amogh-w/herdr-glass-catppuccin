#!/usr/bin/env python3
"""Generate the Herdr Glass Catppuccin theme files from the official palette (v1.8.0).

    python3 scripts/build.py                 write all four flavors into themes/
    python3 scripts/build.py --check         exit 1 if themes/ differs from what this would write
    python3 scripts/build.py --flavor latte --accent mauve --glass clear --out DIR

Mocha keeps the original file name (herdr-glass-catppuccin.json); the others get a -<flavor> suffix.
"""
import argparse
import json
import sys
from pathlib import Path

PALETTE = {
    "latte": dict(rosewater="dc8a78", flamingo="dd7878", pink="ea76cb", mauve="8839ef", red="d20f39",
                  maroon="e64553", peach="fe640b", yellow="df8e1d", green="40a02b", teal="179299",
                  sky="04a5e5", sapphire="209fb5", blue="1e66f5", lavender="7287fd", text="4c4f69",
                  subtext1="5c5f77", subtext0="6c6f85", overlay2="7c7f93", overlay1="8c8fa1",
                  overlay0="9ca0b0", surface2="acb0be", surface1="bcc0cc", surface0="ccd0da",
                  base="eff1f5", mantle="e6e9ef", crust="dce0e8"),
    "frappe": dict(rosewater="f2d5cf", flamingo="eebebe", pink="f4b8e4", mauve="ca9ee6", red="e78284",
                   maroon="ea999c", peach="ef9f76", yellow="e5c890", green="a6d189", teal="81c8be",
                   sky="99d1db", sapphire="85c1dc", blue="8caaee", lavender="babbf1", text="c6d0f5",
                   subtext1="b5bfe2", subtext0="a5adce", overlay2="949cbb", overlay1="838ba7",
                   overlay0="737994", surface2="626880", surface1="51576d", surface0="414559",
                   base="303446", mantle="292c3c", crust="232634"),
    "macchiato": dict(rosewater="f4dbd6", flamingo="f0c6c6", pink="f5bde6", mauve="c6a0f6", red="ed8796",
                      maroon="ee99a0", peach="f5a97f", yellow="eed49f", green="a6da95", teal="8bd5ca",
                      sky="91d7e3", sapphire="7dc4e4", blue="8aadf4", lavender="b7bdf8", text="cad3f5",
                      subtext1="b8c0e0", subtext0="a5adcb", overlay2="939ab7", overlay1="8087a2",
                      overlay0="6e738d", surface2="5b6078", surface1="494d64", surface0="363a4f",
                      base="24273a", mantle="1e2030", crust="181926"),
    "mocha": dict(rosewater="f5e0dc", flamingo="f2cdcd", pink="f5c2e7", mauve="cba6f7", red="f38ba8",
                  maroon="eba0ac", peach="fab387", yellow="f9e2af", green="a6e3a1", teal="94e2d5",
                  sky="89dceb", sapphire="74c7ec", blue="89b4fa", lavender="b4befe", text="cdd6f4",
                  subtext1="bac2de", subtext0="a6adc8", overlay2="9399b2", overlay1="7f849c",
                  overlay0="6c7086", surface2="585b70", surface1="45475a", surface0="313244",
                  base="1e1e2e", mantle="181825", crust="11111b"),
}
ACCENTS = ["rosewater", "flamingo", "pink", "mauve", "red", "maroon", "peach", "yellow", "green", "teal",
           "sky", "sapphire", "blue", "lavender"]

# Alpha of the three translucent layers: sidebars and bars (chrome), cards (surface), popovers.
BACKGROUND_ALPHA = "f2"
GLASS = {
    "clear": ("66", "e0", "d6"),
    "default": ("80", "f2", "eb"),
    "frosted": ("f0", "fa", "f5"),
}


def build(flavor, accent="lavender", glass="default"):
    p = PALETTE[flavor]
    light = flavor == "latte"
    chrome_a, surface_a, popover_a = GLASS[glass]

    def c(name, alpha=""):
        return "#" + p[name] + alpha

    # Official terminal mapping: dark flavors use surface1/2 and subtext1/0 for the dull ANSI slots;
    # Latte uses subtext1/0 and surface2/1, so black and white stay readable on a light background.
    dull_black, bright_black, dull_white, bright_white = (
        ("subtext1", "subtext0", "surface2", "surface1") if light
        else ("surface1", "surface2", "subtext1", "subtext0"))
    ansi = [dull_black, "red", "green", "yellow", "blue", "pink", "teal", dull_white,
            bright_black, "red", "green", "yellow", "blue", "pink", "teal", bright_white]

    # Glass tints come from `text`: light on dark flavors, dark on Latte, so they read on either.
    return {
        "background": c("base"),
        "foreground": c("text"),
        "selection": c("surface1" if not light else "surface2"),
        "cursor": c("rosewater"),
        "ansi": [c(n) for n in ansi],
        "colors": {
            # Not transparent: mods draw label text in this color on solid fills (the Git panel's current-branch
            # pill), so alpha 00 made that text invisible. The blur still shows through the bars (`chrome`).
            "background": c("base", BACKGROUND_ALPHA),
            "canvas": c("base", "00"),
            "chrome": c("mantle", chrome_a),
            "surface": c("base", surface_a),
            "popover": c("mantle", popover_a),
            "raised": c("text", "1c"),
            "hover": c("text", "1a"),
            "selected": c(accent, "33"),
            "border": c("text", "26"),
            "input": c("text", "33"),
            "foreground": c("text"),
            "muted": c("subtext0"),
            "dim": c("overlay1"),
            "selection": c("overlay2", "33"),
            "accent": c(accent),
            "accent_foreground": c("base"),
            "solid": c(accent),
            "solid_foreground": c("base"),
            "working": c("blue"),
            "blocked": c("yellow"),
            "done": c("green"),
            "idle": c("overlay0"),
            "unknown": c("mauve"),
        },
    }


def render(theme):
    return json.dumps(theme, indent=2) + "\n"


def filename(flavor):
    return "herdr-glass-catppuccin.json" if flavor == "mocha" else f"herdr-glass-catppuccin-{flavor}.json"


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--flavor", choices=list(PALETTE), help="build one flavor instead of all four")
    ap.add_argument("--accent", choices=ACCENTS, default="lavender")
    ap.add_argument("--glass", choices=list(GLASS), default="default")
    ap.add_argument("--out", type=Path, default=Path(__file__).resolve().parent.parent / "themes")
    ap.add_argument("--check", action="store_true", help="verify the files on disk are up to date")
    args = ap.parse_args()

    stale = []
    for flavor in [args.flavor] if args.flavor else PALETTE:
        path = args.out / filename(flavor)
        text = render(build(flavor, args.accent, args.glass))
        if args.check:
            if not path.exists() or path.read_text() != text:
                stale.append(path.name)
        else:
            args.out.mkdir(parents=True, exist_ok=True)
            path.write_text(text)
            print("Wrote", path)
    if stale:
        print("Out of date (run scripts/build.py): " + ", ".join(stale), file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
