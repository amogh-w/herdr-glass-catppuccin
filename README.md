# Herdr Glass Catppuccin

A frosted-glass **Catppuccin Mocha** theme for the [Herdr](https://herdr.dev) desktop app. It is a theme,
not a layout: it restyles whatever layout you already use (built for
[Herdr Power Tools](https://github.com/stefanoginella/herdr-powertools)) and changes nothing about its structure.

- **Catppuccin Mocha** colors, from the official palette: `base` terminal, lavender accent, rosewater cursor,
  the standard Catppuccin ANSI set, and the agent states (working blue, blocked yellow, done green, idle
  overlay0, unknown mauve).
- **Glass.** The sidebar and bars are translucent `mantle`, and `canvas` is transparent. With the layout's
  `window_blur` on, macOS blurs the desktop behind them. Raised, hover, selected and border colors are
  Catppuccin `text` or lavender at low alpha, so they tint whatever is behind them.

## Install

```sh
./scripts/install.sh
```

This copies `themes/herdr-glass-catppuccin.json` into `~/.config/herdr-app/themes/`, applies it, and adds
`"window_blur": true` to the root of your `herdr-powertools` layout. The first change saves a copy as
`herdr-powertools.json.before-glass`. The blur flag lives in the layout file because Herdr allows it only on a
layout's root; a theme can't carry it.

| Option | Effect |
|---|---|
| `--layout NAME` | Turn blur on in another of your own layouts |
| `--no-blur` | Theme only; leave the layout file alone |
| `--uninstall` | Remove the theme and the blur flag |

To go back by hand: `herdr-app do app.theme '{"name":"graphite"}'`.

## Notes

- **Blur needs macOS, Windows or a compositor that supports it.** Screenshots from `herdr-app shot` capture only
  the app, so they won't show the blur.
- **Shipped layouts are read-only,** so it only works on a layout you own. Re-running Power Tools'
  `sync-mods.py` overwrites the layout and drops the blur flag; run `./scripts/install.sh` again.
- To change how see-through it is, edit the alpha (last two hex digits) of `chrome`, `surface` and `popover` in
  the theme file. Changes apply live.
- Mocha only. Latte, Frappé and Macchiato would be the same file with their palette values.

See [NOTICE](NOTICE) for credits.
