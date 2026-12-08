# Changelog

## 1.1.0
- Added Latte, Frappé and Macchiato next to Mocha, all generated from the official palette by `scripts/build.py`.
- Added `--flavor`, `--accent` and `--glass` to the installer.
- Glass tints follow `text`, so they work on the light Latte flavor too; `selection` uses `overlay2` at 20%.
- Installer edits the layout with a one-line change instead of reformatting it, checks for `python3`, and
  `--uninstall` leaves the layout byte-identical and switches back to graphite.
- Added `scripts/validate.py` (schema, palette and contrast checks) and a GitHub Action that runs it.
- Added the MIT license.

## 1.0.0
- Mocha frosted-glass theme and installer.
