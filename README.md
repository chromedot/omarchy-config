# omarchy-config

My [Omarchy](https://omarchy.org/) desktop tweaks — every change I've made to
Hyprland and the Omarchy shell on this machine, with a written record of **why**
each one exists.

Omarchy is opinionated and its defaults are good, so this is deliberately small:
eight tweaks across six config files. Most of them are not preferences — they're
fixes for specific hardware problems (thin-sounding speakers, stuttering video
on a hybrid-GPU laptop) that took real digging to track down. The point of this
repo is that the digging is written down, so the next person hitting the same
symptom doesn't repeat it.

> **Scope:** this repo is for tweaks to Omarchy's *own* config files.
> Self-contained things — my custom bar plugins — live in their own repos.
> See [Related repos](#related-repos).

## The tweaks

| Tweak | File | What it does |
|-------|------|--------------|
| [`laptop-scale`](docs/laptop-scale.md) | `hypr/monitors.lua` | Pin the laptop panel at 1.6 so changing the external monitor's scale never shrinks it |
| [`intel-vaapi`](docs/intel-vaapi.md) | `hypr/hyprland.lua` | Decode video on the Intel GPU — fixes YouTube flicker/stutter and stops the NVIDIA GPU idling awake |
| [`speaker-firmware`](docs/speaker-firmware.md) | `hypr/autostart.lua` | Force the TAS2781 amps to load their DSP tuning — fixes thin, bass-less speakers |
| [`power-profile-osd`](docs/power-profile-osd.md) | `hypr/autostart.lua` + `bin/` | On-screen display when Fn+Q changes the power profile, driven off sysfs so it's instant |
| [`dictation-ptt`](docs/dictation-ptt.md) | `hypr/bindings.lua` | Hold Right Ctrl or Right Option to dictate, instead of the F9 toggle |
| [`roku-remote`](docs/roku-remote.md) | `hypr/bindings.lua` | Numpad Roku remote, live only while the Roku widget's popup is open |
| [`drag-to-workspace`](docs/drag-to-workspace.md) | `hypr/bindings.lua` + `omarchy/shell.json` | Drag a window onto a workspace pill in the bar and drop it there |
| [`taskbar-widget`](docs/taskbar-widget.md) | `omarchy/shell.json` | Places the taskbar (running apps + pinned launchers) after the workspace switcher |
| [`active-window`](docs/active-window.md) | `hypr/looknfeel.lua` | Thicker gradient border + dimmed inactive windows |
| [`bar-widgets`](docs/bar-widgets.md) | `omarchy/shell.json` | Registers my custom bar widgets and the hot corner |
| [`subpixel-fonts`](docs/subpixel-fonts.md) | `fontconfig/conf.d/` | RGB subpixel font smoothing — sharper text on the ~118 PPI external LCD |
| [`bar-font`](docs/bar-font.md) | `omarchy/shell.toml` | Bar font 12 → 15 |
| [`terminal-font`](docs/terminal-font.md) | `foot/foot.ini` | foot font 9 → 11 |

Each doc follows the same shape: the symptom or goal, what changed, **why it was
done that way** (including the approaches that didn't work), how to verify it,
and how to revert it.

## Requirements

- Omarchy 4.x (developed against **4.0.4**)
- `jq` — used to patch `shell.json`

The hardware-specific tweaks (`intel-vaapi`, `speaker-firmware`,
`power-profile-osd`) assume a hybrid Intel+NVIDIA laptop with TAS2781 speakers
and an ACPI platform-profile key. On other hardware they are harmless but
pointless — apply only the tweaks you want (see below).

## Usage

```bash
git clone https://github.com/chromedot/omarchy-config.git
cd omarchy-config

./install.sh check     # which tweaks are applied?  (read-only, default)
./install.sh diff      # exactly what would be added (read-only)
./install.sh apply     # apply everything missing
```

Start with `check` — it's read-only and tells you where you stand in a second:

```
  [applied] intel-vaapi          hypr/hyprland.lua
  [missing] bar-font             omarchy/shell.toml
```

Apply a subset by name:

```bash
./install.sh apply active-window bar-font
```

Then reload:

```bash
hyprctl reload && hyprctl configerrors   # Hyprland tweaks
omarchy restart shell                    # bar widgets / font
```

### How it applies changes

- **Every tweak is independent and idempotent.** Applying twice changes nothing.
- **Omarchy's defaults are never edited in place.** The Lua tweaks are *appended*
  to the end of your `~/.config` files, which is where Omarchy expects user
  additions. `shell.json` is patched with `jq` rather than overwritten, so an
  `omarchy` update that adds new default keys won't be clobbered.
- **Existing files are backed up** to `<file>.bak.<timestamp>` before any change.
- **Detection ignores comments.** Omarchy ships these files full of
  commented-out examples; the installer strips Lua comments before checking
  whether a tweak is present, so a commented example never reads as "applied".

Nothing here contains machine-specific secrets. The one absolute path
(`power-profile-osd`) is stored as a `__HOME__` placeholder and filled in at
install time.

## Adding a tweak

This repo is the home for *all* future Omarchy config changes, so new ones go
through the same three steps:

1. Put the addition in `fragments/<file>.<tweak-name>.lua` (or `.jq` / a plain
   file for non-Lua targets).
2. Add a row to `MANIFEST` in `install.sh`:
   `name|target|probe|fragment|kind`. The **probe** is a distinctive string
   that appears in the applied result — pick one from *code*, never from a
   comment. `kind` is `lua` (append), `jq` (patch), or `copy` (write whole file).
3. Write `docs/<tweak-name>.md` covering symptom/goal, change, why, verify,
   revert — and add it to the table above.

Then confirm it round-trips against stock defaults:

```bash
# apply into a throwaway config dir seeded from Omarchy's defaults
SB=$(mktemp -d); cp -r /usr/share/omarchy/config/hypr "$SB/"
mkdir -p "$SB/omarchy" && cp /usr/share/omarchy/config/omarchy/shell.json "$SB/omarchy/"
XDG_CONFIG_HOME="$SB" ./install.sh apply
diff -r -x '*.bak.*' "$SB/hypr" ~/.config/hypr   # should report no differences
```

## Related repos

Standalone Omarchy plugins, each in its own repo because they're independently
useful to anyone, not just on this machine:

- **omarchy-roku** — bar remote for Rokus on your network (local ECP API)
- **omarchy-thermostat** — bar control for Radio Thermostat Wi-Fi thermostats
- **omarchy-hotcorner** — Mac-style hot corner that opens the Omarchy menu
- **omarchy-drag-to-workspace** — workspace switcher you can drop a dragged window onto
- **omarchy-taskbar** — taskbar in the bar: an icon per running app, plus pinned launchers

`bar-widgets`, `roku-remote`, `drag-to-workspace`, `workspace-widget` and
`taskbar-widget` in this repo are the glue that wires those plugins into the shell; the plugins
themselves are not vendored here.

## License

MIT — see [LICENSE](LICENSE).
