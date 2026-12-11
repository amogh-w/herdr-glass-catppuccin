# Changelog

## 1.2.0
- `colors.background` is 40% opaque (`66`) and the default glass is clearer (chrome `4d`, surface `99`, popover `bf`), so the panes are glassy again. The 1.1.1 value (95%) hid the blur.
  The one mod that drew text in `background` (the Git panel's current-branch pill, `mods/git-panel/main.js`) now uses
  `solid_foreground`, which stays opaque: change `text_color(t.background)` to `text_color(t.solid_foreground)`.
  `validate.py` now rejects `background` below 25% opaque.

## 1.1.1
- Fixed invisible labels: `colors.background` was fully transparent, but mods draw text in it on solid fills (the Git
  panel's current-branch pill showed as an empty blue block). It is now 95% opaque, and `validate.py` rejects anything below that.

## 1.1.0
- The installer asks what to install when run in a terminal with no options (flavors, accent, glass level, blur, rounded
  panes); lavender stays the default. `--yes` or any option skips the questions.
- The installer rounds every pane (terminal, editor, Files, Git, Search) with a pane `radius`, a 1px frame, panel padding and an 8px gap between windows, since Herdr
  disables the layout's own corner cut under blur. `--no-round` skips it; `--uninstall` restores the layout exactly.
- Added Latte, Frappé and Macchiato next to Mocha, all generated from the official palette by `scripts/build.py`.
- Added `--flavor`, `--all`, `--accent` and `--glass` to the installer; `--all` lists every flavor in Settings > Look.
- Glass tints follow `text`, so they work on the light Latte flavor too; `selection` uses `overlay2` at 20%.
- Installer edits the layout with a one-line change instead of reformatting it, checks for `python3`, and
  `--uninstall` leaves the layout byte-identical and switches back to graphite.
- Added `scripts/validate.py` (schema, palette and contrast checks) and a GitHub Action that runs it.
- Added the MIT license.

## 1.0.0
- Mocha frosted-glass theme and installer.
