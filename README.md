# Herdr Glass Catppuccin

A frosted-glass **Catppuccin** theme (Latte, Frappé, Macchiato and Mocha) for the [Herdr](https://herdr.dev) desktop app. It is a theme,
not a layout: it restyles whatever layout you already use (built for
[Herdr Power Tools](https://github.com/stefanoginella/herdr-powertools)) and changes nothing about its structure.

- **Catppuccin** colors, from the official palette (Mocha shown): `base` terminal, lavender accent, rosewater cursor,
  the standard Catppuccin ANSI set, and the agent states (working blue, blocked yellow, done green, idle
  overlay0, unknown mauve).
- **Glass.** The sidebar and bars are translucent `mantle`, and `canvas` is transparent. With the layout's
  `window_blur` on, macOS blurs the desktop behind them. Raised, hover, selected and border colors are
  Catppuccin `text` or lavender at low alpha, so they tint whatever is behind them.

## Install

```sh
./scripts/install.sh
```

Run in a terminal with no options, it asks what you want: which flavors to install and which to apply, the accent
(lavender by default, any of the 14 Catppuccin accents), how see-through the bars are, and whether to blur the desktop
and round the panes. Press Enter at every question for the defaults. Give any option below, or `--yes`, to skip the
questions; piped or scripted runs never ask.

This generates the theme files with `scripts/build.py` into `~/.config/herdr-app/themes/`, applies one, and adds
`"window_blur": true` to the root of your `herdr-powertools` layout and rounds the corners of its panes. The first change saves a copy as
`herdr-powertools.json.before-glass`. The blur flag and the pane rounding live in the layout file because Herdr allows it only on a
layout's root; a theme can't carry it.

| Option | Effect |
|---|---|
| `--yes` | Skip the questions and take the defaults |
| `--flavor NAME` | `latte`, `frappe`, `macchiato` or `mocha` (default) |
| `--all` | Install all four flavors so each appears in Settings > Look; `--flavor` picks the one applied |
| `--accent NAME` | Any Catppuccin accent, such as `mauve` or `blue` (default `lavender`) |
| `--glass LEVEL` | `clear`, `default` or `frosted`: how see-through the bars are |
| `--layout NAME` | Turn blur on in another of your own layouts |
| `--no-blur` | Leave the blur flag off |
| `--no-round` | Leave the pane corners square |
| `--uninstall` | Remove every flavor and undo the layout changes |

### What you can choose

| Choice | Values | Default |
|---|---|---|
| Flavor | `mocha`, `macchiato`, `frappe` (dark); `latte` (light) | `mocha` |
| Accent | `rosewater`, `flamingo`, `pink`, `mauve`, `red`, `maroon`, `peach`, `yellow`, `green`, `teal`, `sky`, `sapphire`, `blue`, `lavender` | `lavender` |
| Glass | `clear` (most see-through), `default`, `frosted` (most solid, best contrast) | `default` |
| Blur | on / off (`--no-blur`) | on |
| Rounded panes | on / off (`--no-round`) | on |
| Install | all four flavors (`--all`) or only the one you pick | all four, when asked |

To go back by hand: `herdr-app do app.theme '{"name":"graphite"}'`.

## Notes

- **Rounded panes.** Herdr turns off a layout's own corner cut while blur is on, so the installer sets a plain `radius`
  on the terminal/editor panes and the Files/Git panel, gives each a 1px frame (faint, or your accent when focused),
  and puts an 8px gap between them. `--no-round` skips all of it and restores the layout's original look. A few pixels
  of a mod's own square background can still show past a curve; a thicker frame (`INSET = 3` in `scripts/install.sh`)
  tucks them in, and `--no-blur` removes them entirely.

- **Blur needs macOS, Windows or a compositor that supports it.** Screenshots from `herdr-app shot` capture only
  the app, so they won't show the blur.
- **Shipped layouts are read-only,** so it only works on a layout you own. Re-running Power Tools'
  `sync-mods.py` overwrites the layout and drops the blur flag; run `./scripts/install.sh` again.
- **Git panel branch pill.** The Power Tools Git panel draws the current branch's label in the theme's
  `background`, which is see-through here. In `mods/git-panel/main.js`, change `text_color(t.background)` to
  `text_color(t.solid_foreground)` (the `p.current` line), or the label is invisible. Re-apply it after a Power Tools update.
- **Legibility.** At the default glass level, text over a pure white wallpaper falls below WCAG contrast on dark
  flavors; the blur softens real wallpapers, and `--glass frosted` passes on Mocha and Macchiato. `scripts/validate.py`
  prints the numbers.
- The files in `themes/` are generated: edit `scripts/build.py` and run `python3 scripts/build.py`, not the JSON.
  `scripts/validate.py` checks them against the official palette, and CI runs both.

See [NOTICE](NOTICE) for credits.
