#!/usr/bin/env bash
#
# Apply (or check) this machine's Omarchy tweaks.
#
#   ./install.sh check     show which tweaks are applied  (default, read-only)
#   ./install.sh diff      show what apply would change    (read-only)
#   ./install.sh apply     apply every missing tweak       (backs up first)
#   ./install.sh apply <name> ...   apply only the named tweaks
#
# Every tweak is independent and idempotent: applying twice changes nothing.
# Omarchy's own default config is never edited in place -- the Lua tweaks are
# appended to the end of your ~/.config files, which is where Omarchy expects
# user additions to live.

set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
FRAG="$REPO/fragments"

# name | target (relative to ~/.config) | probe string | fragment | kind
MANIFEST=(
  "power-profile-osd|hypr/autostart.lua|power-profile-osd|autostart.power-profile-osd.lua|lua"
  "speaker-firmware|hypr/autostart.lua|Speaker Force Firmware Load|autostart.speaker-firmware.lua|lua"
  "dictation-ptt|hypr/bindings.lua|o.bind(\"Alt_R\"|bindings.dictation-ptt.lua|lua"
  "roku-remote|hypr/bindings.lua|define_submap(\"roku\"|bindings.roku-remote.lua|lua"
  "drag-to-workspace|hypr/bindings.lua|drop_to_workspace|bindings.drag-to-workspace.lua|lua"
  "laptop-scale|hypr/monitors.lua|output = \"eDP-2\"|monitors.laptop-scale.lua|lua"
  "intel-vaapi|hypr/hyprland.lua|LIBVA_DRIVER_NAME|hyprland.intel-vaapi.lua|lua"
  "active-window|hypr/looknfeel.lua|dim_inactive|looknfeel.active-window.lua|lua"
  "bar-widgets|omarchy/shell.json|amorey.hotcorner|shell.json.jq|jq"
  "workspace-widget|omarchy/shell.json|amorey.workspaces|shell.json.drag-to-workspace.jq|jq"
  "subpixel-fonts|fontconfig/conf.d/10-subpixel-rgb.conf|<const>rgb</const>|fontconfig.subpixel-rgb.conf|copy"
  "taskbar-widget|omarchy/shell.json|amorey.taskbar|shell.json.taskbar.jq|jq"
  "bar-font|omarchy/shell.toml|base-size|shell.toml|copy"
  "terminal-font|foot/foot.ini|size=14|foot.ini|copy"
)

green() { printf '\033[32m%s\033[0m' "$1"; }
red()   { printf '\033[31m%s\033[0m' "$1"; }
dim()   { printf '\033[2m%s\033[0m' "$1"; }

# Fragment with $HOME substituted for the __HOME__ placeholder.
render() { sed "s|__HOME__|$HOME|g" "$FRAG/$1"; }

is_applied() {
  local target=$1 probe=$2 kind=$3
  [[ -f "$CONFIG/$target" ]] || return 1
  if [[ $kind == lua ]]; then
    # Omarchy ships these files full of commented-out examples that would
    # otherwise match our probes, so strip Lua comments before looking.
    sed 's/--.*//' "$CONFIG/$target" | grep -qF -- "$probe"
  else
    grep -qF -- "$probe" "$CONFIG/$target"
  fi
}

backup() {
  local f=$1
  [[ -f "$f" ]] || return 0
  local b="$f.bak.$(date +%Y%m%d%H%M%S)"
  cp -p "$f" "$b"
  dim "    backed up -> $b"; echo
}

apply_one() {
  local name=$1 target=$2 fragment=$3 kind=$4
  local dest="$CONFIG/$target"
  mkdir -p "$(dirname "$dest")"
  backup "$dest"
  case $kind in
    lua)
      # Omarchy ships these files with user additions expected at the end.
      [[ -s "$dest" ]] && printf '\n' >> "$dest"
      render "$fragment" >> "$dest"
      ;;
    jq)
      local tmp; tmp=$(mktemp)
      if jq -f "$FRAG/$fragment" "$dest" > "$tmp"; then
        mv "$tmp" "$dest"
      else
        rm -f "$tmp"; red "    jq patch failed"; echo; return 1
      fi
      ;;
    copy)
      render "$fragment" > "$dest"
      ;;
  esac
  green "    applied $name"; echo
}

cmd=${1:-check}
shift || true
only=("$@")

wanted() {
  [[ ${#only[@]} -eq 0 ]] && return 0
  local n
  for n in "${only[@]}"; do [[ $n == "$1" ]] && return 0; done
  return 1
}

missing=0
for row in "${MANIFEST[@]}"; do
  IFS='|' read -r name target probe fragment kind <<<"$row"
  wanted "$name" || continue

  if is_applied "$target" "$probe" "$kind"; then
    printf '  %s %-20s %s\n' "$(green '[applied]')" "$name" "$(dim "$target")"
    continue
  fi
  missing=$((missing + 1))
  printf '  %s %-20s %s\n' "$(red '[missing]')" "$name" "$(dim "$target")"

  case $cmd in
    diff)  render "$fragment" | sed 's/^/      + /' ;;
    apply) apply_one "$name" "$target" "$fragment" "$kind" ;;
  esac
done

echo
case $cmd in
  check|diff)
    if [[ $missing -eq 0 ]]; then
      echo "All tweaks are applied."
    else
      echo "$missing tweak(s) not applied. Run './install.sh apply' to apply them."
    fi
    ;;
  apply)
    echo "Done. Reload with:"
    echo "  hyprctl reload && hyprctl configerrors   # Hyprland tweaks"
    echo "  omarchy restart shell                    # bar widgets / font"
    ;;
  *)
    echo "Usage: ./install.sh [check|diff|apply] [tweak-name ...]" >&2
    exit 2
    ;;
esac
