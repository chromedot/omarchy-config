# Make the active window obvious

**File:** `~/.config/hypr/looknfeel.lua` · **Tweak:** `active-window`

## Goal

With several tiled windows on a large screen, Omarchy's default 2px themed
border made it genuinely hard to tell which window had focus — leading to typing
into the wrong window.

## The change

```lua
hl.config({
  general = {
    border_size = 4,
    col = {
      active_border = { colors = { "rgba(ff8c00ff)", "rgba(ffd000ff)" }, angle = 45 },
    },
  },
  decoration = {
    dim_inactive = true,
    dim_strength = 0.2,
  },
})
```

Two reinforcing signals: a thicker orange→yellow gradient border on the focused
window, and everything else dimmed 20%.

## Trade-off worth knowing

**The `col` block overrides the border color of every theme.** Switching themes
with `omarchy theme set` will no longer change the active border — it stays
orange. That was a deliberate choice (consistency over theme fidelity), but it
is the one surprising consequence of this tweak.

To keep the thicker border and the dimming but let themes control the color,
delete just the `col` block and keep the rest.

`dim_strength` at `0.2` is a deliberate middle ground — high enough to read at a
glance, low enough that content in unfocused windows is still legible.

## Verify

```bash
hyprctl getoption general:border_size
hyprctl getoption decoration:dim_inactive
hyprctl configerrors
```

## Revert

Delete the `hl.config` block and `hyprctl reload`.
