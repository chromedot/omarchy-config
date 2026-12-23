# Drag a window onto a workspace pill

**Files:** `~/.config/hypr/bindings.lua`, `~/.config/omarchy/shell.json` ·
**Tweaks:** `drag-to-workspace`, `workspace-widget`

## Goal

Moving a window to another workspace meant
<kbd>Super</kbd>+<kbd>Shift</kbd>+<kbd>number</kbd> — fine, but keyboard-only,
and easy to fumble when the mouse is already on the window. The workspace pills
are sitting right there in the bar. Dragging a window onto one and letting go is
the obvious gesture, so make it work.

## The change

Two halves. The bindings live here; the widget and the script live in
[omarchy-drag-to-workspace](https://github.com/chromedot/omarchy-drag-to-workspace)
because they stand on their own.

```lua
hl.config({ binds = { drag_threshold = 8 } })

local drop_to_workspace = "~/.config/omarchy/plugins/amorey.workspaces/drag-to-workspace"

o.bind("SUPER + mouse:272", "Show workspace drop targets", drop_to_workspace .. " start", { non_consuming = true })
o.bind("SUPER + mouse:272", "Drop window on a workspace", drop_to_workspace .. " drop", { drag = true, non_consuming = true })
o.bind("SUPER + mouse:272", "Clear workspace drop targets", drop_to_workspace .. " cancel", { click = true, non_consuming = true })
```

Plus a `shell.json` swap of `omarchy.workspaces` for `amorey.workspaces`.

## Why it was done this way

**The bar cannot detect its own drop.** The first instinct is a `DropArea`, or
a `MouseArea` with `hoverEnabled`, on the workspace widget. Neither can work.
While Hyprland is moving a window it holds the pointer grab, so no layer-shell
surface — the bar included — receives a single pointer event for the whole
drag. Wayland also gives a client no way to ask where the pointer is. The bar is
structurally blind for exactly the period that matters, so the pointer half had
to live outside it and come back in over IPC.

**Hyprland has no feature for this.** Checked `hyprctl descriptions` for
anything drag-related: there are options for resizing on borders, dragging into
groups, and `always_follow_on_dnd`, but nothing about dropping a window on a
workspace indicator.

**The Lua event API cannot see the release either.** `hl.on` covers keyboard,
window, workspace and monitor events — `input.keyboard.key` is the only input
event, and there is nothing for mouse buttons or for a drag ending. So an event
subscription was out, and it had to be a keybind.

**The `drag` and `click` bind flags are the hook.** These are Hyprland's `g` and
`c` flags, exposed in the Lua bind options. `drag` fires on release *after* the
pointer has moved; `click` fires on release when it hasn't. That maps exactly
onto "was this a drag or just a click?" without polling anything or reading
`/dev/input`.

**`drag_threshold` has to be set or none of it fires.** It defaults to `0`,
which disables the `c` and `g` flags entirely — the binds are accepted and
simply never trigger, which is a confusing way to fail. 8px is past the shake of
an ordinary click without feeling laggy. This is the single most likely reason
for the whole thing to look broken.

**`non_consuming` on all three**, so Omarchy's own
`SUPER + mouse:272 → hl.dsp.window.drag()` still receives the event and keeps
doing the actual dragging. Without it the new binds would be competing with the
thing they are supposed to augment. Related: `binds:pass_mouse_when_bound` is
`false` by default and governs whether a bound mouse button still reaches the
drag — if dragging ever stops working after a Hyprland update, set it to `true`
before looking anywhere else.

**The dispatch must be Lua.** Omarchy configures Hyprland through the Lua
parser, so the legacy string form is a hard parse error rather than a fallback:

```
$ hyprctl dispatch movetoworkspacesilent 4,address:0x562c486bde40
error: [string "return hl.dispatch(movetoworkspacesilent 4,ad..."]:1: ')' expected near '4'
```

The working form, which also takes an explicit window so it does not depend on
what happens to be focused:

```bash
hyprctl dispatch 'hl.dsp.window.move({ workspace = "4", follow = false, window = "address:0x…" })'
```

For the same reason `hyprctl keyword` no longer works here at all — it answers
`keyword can't work with non-legacy parsers. Use eval.`

**The dragged window is captured at press, not read at release.** `hyprctl
activewindow` returned `{}` during testing while a perfectly ordinary window was
mapped and visible, so trusting focus at release would sometimes move the wrong
window, or nothing. The window under the pointer at press is unambiguous.

## Verify

```bash
hyprctl getoption binds:drag_threshold          # must not be 0
hyprctl binds -j | jq -r '.[] | select(.key=="mouse:272") | .description'
```

Then hold <kbd>Super</kbd>, drag any window over a workspace pill, and release.
The pills light up during the drag and the window lands on the one you dropped
it on. To trace it:

```bash
tail -f /tmp/drag.log &
DRAG_TO_WORKSPACE_DEBUG=/tmp/drag.log \
  ~/.config/omarchy/plugins/amorey.workspaces/drag-to-workspace drop 134 16
```

Passing explicit coordinates aims the drop without the pointer, which separates
a broken binding from a broken hit-test.

## Revert

Delete the block from `~/.config/hypr/bindings.lua` and `hyprctl reload`. Put
the stock widget back with:

```bash
jq '.bar.layout.left |= map(if .id == "amorey.workspaces"
                            then .id = "omarchy.workspaces" else . end)' \
  ~/.config/omarchy/shell.json > /tmp/s.json && mv /tmp/s.json ~/.config/omarchy/shell.json
```

Leaving `drag_threshold` at 8 is harmless on its own; set it back to 0 for stock
behaviour.
