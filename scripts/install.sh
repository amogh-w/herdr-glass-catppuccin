#!/bin/sh
# Install the Herdr Glass Catppuccin theme into a Herdr home and switch to it.
#   ./scripts/install.sh                      in a terminal: ask what to install. Otherwise install Mocha, enable frosted blur on the herdr-powertools layout, apply
#   ./scripts/install.sh --flavor latte       latte, frappe, macchiato or mocha (default)
#   ./scripts/install.sh --all                install all four flavors so each shows in Settings > Look; apply --flavor
#   ./scripts/install.sh --accent mauve       any Catppuccin accent (default lavender)
#   ./scripts/install.sh --glass clear        clear, default or frosted: how see-through the bars are
#   ./scripts/install.sh --layout my-layout   turn blur on in another layout of yours instead
#   ./scripts/install.sh --no-blur            leave the blur flag off
#   ./scripts/install.sh --no-round           leave the terminal pane's corners square
#   ./scripts/install.sh --yes                skip the questions and take the defaults
#   ./scripts/install.sh --uninstall          remove every flavor and the layout changes this script added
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
ROUND=1
ALL=0
UNINSTALL=0
NARGS=$#
ASK=0
[ "$NARGS" = 0 ] && [ -t 0 ] && ASK=1

usage() { echo "Usage: $0 [--flavor NAME] [--all] [--accent NAME] [--glass LEVEL] [--layout NAME] [--no-blur] [--no-round] [--yes] [--uninstall]" >&2; exit 2; }

while [ $# -gt 0 ]; do
  case "$1" in
    --flavor) FLAVOR="${2:?--flavor needs a name}"; shift ;;
    --all) ALL=1 ;;
    --accent) ACCENT="${2:?--accent needs a name}"; shift ;;
    --glass) GLASS="${2:?--glass needs a level}"; shift ;;
    --layout) LAYOUT="${2:?--layout needs a name}"; shift ;;
    --no-blur) BLUR=0 ;;
    --no-round) ROUND=0 ;;
    --yes|-y) ASK=0 ;;
    --ask) ASK=1 ;;
    --uninstall) UNINSTALL=1 ;;
    *) usage ;;
  esac
  shift
done

# choose VAR "Question" DEFAULT option...  -- numbered menu on stderr; answer by number or name.
choose() {
  _var=$1; _title=$2; _def=$3; shift 3
  echo "$_title" >&2
  _i=1; for _o in "$@"; do
    _mark=""; [ "$_o" = "$_def" ] && _mark=" (default)"
    echo "  $_i) $_o$_mark" >&2; _i=$((_i + 1))
  done
  printf "Choice [%s]: " "$_def" >&2
  read -r _ans || _ans=""
  _val=$_ans
  if [ -z "$_ans" ]; then _val=$_def
  else case $_ans in *[!0-9]*) ;; *) _i=1; _val=""; for _o in "$@"; do [ "$_i" = "$_ans" ] && _val=$_o; _i=$((_i + 1)); done ;; esac
  fi
  _ok=0; for _o in "$@"; do [ "$_o" = "$_val" ] && _ok=1; done
  [ "$_ok" = 1 ] || { echo "Not an option: $_ans" >&2; exit 2; }
  eval "$_var=\$_val"
  echo >&2
}

# yesno VAR "Question" y|n  -- sets VAR to 1 or 0.
yesno() {
  [ "$3" = y ] && _hint="Y/n" || _hint="y/N"
  printf "%s [%s]: " "$2" "$_hint" >&2
  read -r _ans || _ans=""
  [ -n "$_ans" ] || _ans=$3
  case $_ans in y|Y|yes) eval "$1=1" ;; *) eval "$1=0" ;; esac
  echo >&2
}

if [ "$ASK" = 1 ] && [ "$UNINSTALL" = 0 ]; then
  echo "Herdr Glass Catppuccin" >&2; echo >&2
  choose _scope "Install which flavors?" all all one
  [ "$_scope" = all ] && ALL=1
  choose FLAVOR "Which flavor should be applied now?" mocha mocha macchiato frappe latte
  choose ACCENT "Accent color?" lavender lavender rosewater flamingo pink mauve red maroon peach yellow green teal sky sapphire blue
  choose GLASS "How see-through should the bars be?" default clear default frosted
  yesno BLUR "Blur the desktop behind the window?" y
  yesno ROUND "Round the corners of the panes (and space them out)?" y
fi

command -v python3 >/dev/null 2>&1 || { echo "python3 is required (macOS: xcode-select --install)." >&2; exit 1; }
[ -d "$HOME_DIR" ] || { echo "No Herdr home at $HOME_DIR. Open the Herdr app once first." >&2; exit 1; }
FILE="$HOME_DIR/layouts/$LAYOUT.json"

# Edit the layout file: the root "window_blur" flag, and a rounded terminal pane. Herdr drops the layout's own
# corner cut while blur is on, so the rounding is a plain pane radius. Layout files are plain 2-space JSON, so
# the rewrite leaves everything else byte for byte. The first change keeps a copy as <layout>.json.before-glass.
# $1 = 1 to add, 0 to remove; $2 = 1 if blur is wanted; $3 = 1 if rounding is wanted.
edit_layout() {
  [ -f "$FILE" ] || { echo "No layout $FILE: skipping the layout edit." >&2; return 0; }
  python3 - "$FILE" "$1" "$2" "$3" <<'PY'
import json, shutil, sys
path, add, blur, rnd = sys.argv[1], sys.argv[2] == "1", sys.argv[3] == "1", sys.argv[4] == "1"
RADIUS = 10
INSET = 1  # border width; 3 or more would tuck a mod's square corner inside the curve (> RADIUS * (1 - 1/sqrt(2)))
PANEL_PAD = 4
GAP = 8  # space between the panes, and between the main area and the right panel
text = open(path).read()
data = json.loads(text)

def find(node, ident):
    if isinstance(node, dict):
        if node.get("id") == ident:
            return node
        node = list(node.values())
    for child in node if isinstance(node, list) else []:
        found = find(child, ident)
        if found:
            return found

changes = []
if blur:
    if add and not data.get("window_blur"):
        data["window_blur"] = True
        changes.append("window_blur")
    elif not add and "window_blur" in data:
        del data["window_blur"]
        changes.append("window_blur")
# Rounded frames: every pane in the "main" block (terminal, editor) and the right-hand "panel" (files, git, search).
# Unfocused panes get a faint outline so their curve shows; a focused pane keeps its accent frame.
main = find(data.get("children", []), "main") or {}
pane = (main.get("content") or {}).get("pane") if rnd else None
panel = find(data.get("children", []), "panel") if rnd else None
sheet = (find(data.get("children", []), "sheet") or {}) if rnd else {}
divider = sheet.get("divider") if isinstance(sheet.get("divider"), dict) else {}
if isinstance(pane, dict) and isinstance(panel, dict):
    border = pane.get("border") or {}
    done = (pane.get("radius") == RADIUS and border.get("color") == "border"
            and border.get("width") == INSET and (pane.get("focus") or {}).get("width") == INSET
            and pane.get("gap") == GAP and sheet.get("gap") == GAP
            and panel.get("radius") == RADIUS
            and "background" not in main and divider.get("width", 0) == 0)
    if add and not done:
        pane["radius"] = RADIUS
        if border:
            border["color"] = "border"
            border["width"] = INSET
        if isinstance(pane.get("focus"), dict):
            pane["focus"]["width"] = INSET
        if panel.get("padding") == [1, 0]:
            panel["padding"] = [PANEL_PAD, PANEL_PAD]
        pane["gap"] = GAP
        sheet["gap"] = GAP
        main.pop("background", None)  # a faint "border" colour behind the pane would show as a square
        panel["radius"] = RADIUS
        panel["border"] = {"width": 1, "color": "border"}
        if divider:
            divider["width"] = 0  # the straight line between the panes would clash with the curves
        changes.append("rounded panes")
    elif not add and (pane.get("radius") == RADIUS or panel.get("radius") == RADIUS):
        pane.pop("radius", None)
        if border.get("color") == "border":
            border["color"] = "background"
        if border.get("width", 1) != 1:
            border["width"] = 1
        if isinstance(pane.get("focus"), dict):
            pane["focus"]["width"] = 1
        if panel.get("padding") == [PANEL_PAD, PANEL_PAD]:
            panel["padding"] = [1, 0]
        if pane.get("gap") == GAP:
            pane["gap"] = 1
        if sheet.get("gap") == GAP:
            del sheet["gap"]
        if "background" not in main:  # put it back where it was: right after "type"
            items = list(main.items())
            main.clear()
            for key, value in items:
                main[key] = value
                if key == "type":
                    main["background"] = "border"
        panel.pop("radius", None)
        panel.pop("border", None)
        if divider and divider.get("width") == 0:
            divider["width"] = 1
        changes.append("rounded panes")
if not changes:
    sys.exit(0)
backup = path + ".before-glass"
try:
    open(backup, "x").close()
    shutil.copyfile(path, backup)
except FileExistsError:
    pass
try:
    with open(path, "w") as f:
        f.write(json.dumps(data, indent=2, ensure_ascii=False) + "\n")
except PermissionError:
    sys.exit("%s is read-only (a shipped layout). Clone it first: herdr-app do layout.clone" % path)
print(("Set " if add else "Removed ") + " and ".join(changes) + " in " + path)
PY
}

if [ "$UNINSTALL" = 1 ]; then
  edit_layout 0 1 1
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
edit_layout 1 "$BLUR" "$ROUND"
if command -v herdr-app >/dev/null 2>&1; then
  if herdr-app do app.theme "{\"name\":\"$NAME\"}" >/dev/null 2>&1; then
    echo "Applied $NAME."
  else
    echo "Herdr isn't running: pick $NAME in its Settings."
  fi
else
  echo "herdr-app isn't on PATH: pick $NAME in Herdr's Settings."
fi
