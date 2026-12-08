#!/bin/sh
# Install the Herdr Glass Catppuccin theme into a Herdr home and switch to it.
#   ./scripts/install.sh                     install, enable frosted blur on the herdr-powertools layout, apply
#   ./scripts/install.sh --layout my-layout  turn blur on in another layout of yours instead
#   ./scripts/install.sh --no-blur           theme only: leave the layout file alone
#   ./scripts/install.sh --uninstall         remove the theme and the blur flag this script added
# HERDR_APP_HOME picks another Herdr home (default ~/.config/herdr-app).
set -eu
HOME_DIR="${HERDR_APP_HOME:-$HOME/.config/herdr-app}"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
NAME=herdr-glass-catppuccin
LAYOUT=herdr-powertools
BLUR=1
UNINSTALL=0

while [ $# -gt 0 ]; do
  case "$1" in
    --layout) LAYOUT="${2:?--layout needs a name}"; shift ;;
    --no-blur) BLUR=0 ;;
    --uninstall) UNINSTALL=1 ;;
    *) echo "Usage: $0 [--layout NAME] [--no-blur] [--uninstall]" >&2; exit 2 ;;
  esac
  shift
done

[ -d "$HOME_DIR" ] || { echo "No Herdr home at $HOME_DIR. Open the Herdr app once first." >&2; exit 1; }
FILE="$HOME_DIR/layouts/$LAYOUT.json"

# Set or remove the root "window_blur" flag. The first change keeps a copy as <layout>.json.before-glass.
set_blur() {
  [ -f "$FILE" ] || { echo "No layout $FILE: skipping the blur flag." >&2; return 0; }
  python3 - "$FILE" "$1" <<'PY'
import json, shutil, sys
path, want = sys.argv[1], sys.argv[2] == "1"
with open(path) as f:
    data = json.load(f)
if bool(data.get("window_blur")) == want:
    sys.exit(0)
backup = path + ".before-glass"
try:
    open(backup, "x").close()
    shutil.copyfile(path, backup)
except FileExistsError:
    pass
if want:
    data["window_blur"] = True
else:
    data.pop("window_blur", None)
with open(path, "w") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
    f.write("\n")
print(("Enabled" if want else "Removed") + " window_blur in " + path)
PY
}

if [ "$UNINSTALL" = 1 ]; then
  set_blur 0
  rm -f "$HOME_DIR/themes/$NAME.json"
  echo "Removed $NAME. Pick another theme in Herdr's Settings, or: herdr-app do app.theme '{\"name\":\"graphite\"}'"
  exit 0
fi

mkdir -p "$HOME_DIR/themes"
cp "$REPO/themes/$NAME.json" "$HOME_DIR/themes/$NAME.json"
[ "$BLUR" = 1 ] && set_blur 1
if command -v herdr-app >/dev/null 2>&1; then
  herdr-app do app.theme "{\"name\":\"$NAME\"}" >/dev/null && echo "Applied $NAME."
else
  echo "Installed. herdr-app isn't on PATH: pick $NAME in Herdr's Settings."
fi
