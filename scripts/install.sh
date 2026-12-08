#!/bin/sh
# Install the Herdr Glass Catppuccin theme into a Herdr home and switch to it.
#   ./scripts/install.sh                      install Mocha, enable frosted blur on the herdr-powertools layout, apply
#   ./scripts/install.sh --flavor latte       latte, frappe, macchiato or mocha (default)
#   ./scripts/install.sh --all                install all four flavors so each shows in Settings > Look; apply --flavor
#   ./scripts/install.sh --accent mauve       any Catppuccin accent (default lavender)
#   ./scripts/install.sh --glass clear        clear, default or frosted: how see-through the bars are
#   ./scripts/install.sh --layout my-layout   turn blur on in another layout of yours instead
#   ./scripts/install.sh --no-blur            theme only: leave the layout file alone
#   ./scripts/install.sh --uninstall          remove every flavor and the blur flag this script added
# HERDR_APP_HOME picks another Herdr home (default ~/.config/herdr-app).
set -eu
HOME_DIR="${HERDR_APP_HOME:-$HOME/.config/herdr-app}"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
BASE=herdr-glass-catppuccin
FLAVOR=mocha
ACCENT=lavender
GLASS=default
LAYOUT=herdr-powertools
BLUR=1
ALL=0
UNINSTALL=0

usage() { echo "Usage: $0 [--flavor NAME] [--all] [--accent NAME] [--glass LEVEL] [--layout NAME] [--no-blur] [--uninstall]" >&2; exit 2; }

while [ $# -gt 0 ]; do
  case "$1" in
    --flavor) FLAVOR="${2:?--flavor needs a name}"; shift ;;
    --all) ALL=1 ;;
    --accent) ACCENT="${2:?--accent needs a name}"; shift ;;
    --glass) GLASS="${2:?--glass needs a level}"; shift ;;
    --layout) LAYOUT="${2:?--layout needs a name}"; shift ;;
    --no-blur) BLUR=0 ;;
    --uninstall) UNINSTALL=1 ;;
    *) usage ;;
  esac
  shift
done

command -v python3 >/dev/null 2>&1 || { echo "python3 is required (macOS: xcode-select --install)." >&2; exit 1; }
[ -d "$HOME_DIR" ] || { echo "No Herdr home at $HOME_DIR. Open the Herdr app once first." >&2; exit 1; }
FILE="$HOME_DIR/layouts/$LAYOUT.json"

# Add or remove the root "window_blur" flag with a one-line text edit, so the rest of the layout keeps its
# formatting. The first change keeps a copy as <layout>.json.before-glass.
set_blur() {
  [ -f "$FILE" ] || { echo "No layout $FILE: skipping the blur flag." >&2; return 0; }
  python3 - "$FILE" "$1" <<'PY'
import json, re, shutil, sys
path, want = sys.argv[1], sys.argv[2] == "1"
text = open(path).read()
if bool(json.loads(text).get("window_blur")) == want:
    sys.exit(0)
if want:
    new = re.sub(r"\{(\s*)", lambda m: '{' + (m.group(1) or "\n") + '"window_blur": true,' + (m.group(1) or "\n"), text, count=1)
else:
    new = re.sub(r'[ \t]*"window_blur"\s*:\s*true\s*,?[ \t]*\n?', "", text, count=1)
json.loads(new)  # never write something that is not valid JSON
backup = path + ".before-glass"
try:
    open(backup, "x").close()
    shutil.copyfile(path, backup)
except FileExistsError:
    pass
try:
    open(path, "w").write(new)
except PermissionError:
    sys.exit("%s is read-only (a shipped layout). Clone it first: herdr-app do layout.clone" % path)
print(("Enabled" if want else "Removed") + " window_blur in " + path)
PY
}

if [ "$UNINSTALL" = 1 ]; then
  set_blur 0
  rm -f "$FILE.before-glass" "$HOME_DIR/themes/$BASE.json" "$HOME_DIR/themes/$BASE"-*.json
  if command -v herdr-app >/dev/null 2>&1; then
    herdr-app do app.theme '{"name":"graphite"}' >/dev/null 2>&1 || true
  fi
  echo "Removed $BASE and switched back to graphite."
  exit 0
fi

NAME="$BASE"
[ "$FLAVOR" = mocha ] || NAME="$BASE-$FLAVOR"
mkdir -p "$HOME_DIR/themes"
if [ "$ALL" = 1 ]; then
  python3 "$REPO/scripts/build.py" --accent "$ACCENT" --glass "$GLASS" --out "$HOME_DIR/themes" >/dev/null
  echo "Installed all four flavors in $HOME_DIR/themes ($ACCENT accent, $GLASS glass)."
else
  python3 "$REPO/scripts/build.py" --flavor "$FLAVOR" --accent "$ACCENT" --glass "$GLASS" --out "$HOME_DIR/themes" >/dev/null
  echo "Installed $HOME_DIR/themes/$NAME.json ($FLAVOR, $ACCENT accent, $GLASS glass)."
fi
[ "$BLUR" = 1 ] && set_blur 1
if command -v herdr-app >/dev/null 2>&1; then
  if herdr-app do app.theme "{\"name\":\"$NAME\"}" >/dev/null 2>&1; then
    echo "Applied $NAME."
  else
    echo "Herdr isn't running: pick $NAME in its Settings."
  fi
else
  echo "herdr-app isn't on PATH: pick $NAME in Herdr's Settings."
fi
