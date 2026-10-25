# Keep the laptop panel at 1.6 when the external monitor runs at 1.0

**File:** `~/.config/hypr/monitors.lua` · **Tweak:** `laptop-scale`

## Goal

Let the external monitor's scale be changed freely from the display panel while
the laptop's 3200x2000 panel (`eDP-2`) always comes back at 1.6 — after opening
the lid, or with the LG unplugged.

The 45" LG UltraGear 45GR75DC (5120x1440, ~118 PPI) was tried at 1.0 for the
extra room; up close, individual pixels were visible inside letters, so it went
back to 1.25. The laptop is at 1.6 and the LG at 1.25 today, so this rule is the difference
rather than a difference — it matters again the moment the LG's scale changes.

## Cause

Omarchy's `monitors.lua` ships with a single catch-all rule:

```lua
local omarchy_monitor_scale = ...
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = omarchy_monitor_scale })
```

The display panel (**Super + Ctrl + D**) applies a scale to the focused monitor
live, then persists it by rewriting `omarchy_monitor_scale`. That one value
covers *every* output. Setting the LG to 1.0 from the panel therefore meant the
laptop panel would also come back at 1.0 the next time it was enabled — far too
small on a 3200x2000 panel.

## The change

```lua
hl.monitor({ output = "eDP-2", mode = "preferred", position = "auto", scale = 1.6 })
```

A rule naming a specific output overrides the catch-all for that output, so the
LG (and any other external monitor) keeps following the panel's saved scale and
the laptop is pinned.

## Why this way

- **Pin the laptop, not the LG.** The panel only rewrites the catch-all, so it
  stays the knob for external monitors. Pinning the external instead would make
  future panel changes silently not stick.
- **`position = "auto"`** keeps Omarchy's automatic layout (laptop left, LG
  right); nothing here needed a fixed position.
- **Clamshell still works.** Omarchy's lid handling
  (`omarchy-hyprland-monitor-clamshell`) disables `eDP-2` when the lid closes
  with an external monitor attached, and on re-enable reads the scale from an
  `output = "eDP-2"` rule if one exists — so it restores 1.6 from this line.
- The catch-all `omarchy_monitor_scale` value itself is **not** part of this
  tweak: it's state owned by the display panel, so it's left for the panel to
  manage. On a fresh install, set the LG's scale once with Super + Ctrl + D.

## Verify

```bash
hyprctl reload && hyprctl configerrors     # no errors
hyprctl monitors all -j | jq -r '.[] | "\(.name) \(.scale)"'
```

`eDP-2` should report `1.6` (even while disabled with the lid closed) and the
external monitor whatever the panel set. Open the lid: the laptop panel comes
back at 1.6.

## Revert

Delete the `output = "eDP-2"` line and `hyprctl reload`. The laptop panel then
follows the catch-all scale again.

## History

Raised from 1.25 to 1.6 on 2026-10-25: the bar, menus and every app were too
small on the 3200x2000 panel. 1.6 divides the panel evenly (2000x1250 logical),
so it stays sharp; 1.5 does not (2133.33), and Hyprland would round it.
Everything scales together, so foot's font went back to 11 rather than
compounding with the larger scale. The LG (5120x1440) is unaffected: it follows
the catch-all scale and stays at 1.25.
