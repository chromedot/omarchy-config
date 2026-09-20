# Roku remote on the numpad

**File:** `~/.config/hypr/bindings.lua` · **Tweak:** `roku-remote`
**Depends on:** the `amorey.roku` plugin (separate repo)

## Goal

Drive the living-room Roku from the keyboard: play/pause always available, and
a full D-pad while the Roku bar widget's popup is open — without permanently
stealing the numpad from every other application.

## The change

Two parts. A global play/pause:

```lua
o.bind("SUPER + KP_Add", "Roku play/pause",
  "~/.config/omarchy/plugins/amorey.roku/roku.sh key Play", { locked = true })
```

And a **submap** holding the D-pad, which the `amorey.roku` widget enters when
its popup opens and resets when it closes:

```lua
hl.define_submap("roku", function() ... end)
```

## Design notes

- **A submap, not global binds.** The numpad stays a numpad everywhere else;
  the D-pad only exists while the popup is on screen. This is the only reason
  plain arrow-style keys can be taken over at all.
- **Both keysyms per direction** (`KP_8` *and* `KP_Up`, etc.). The numpad emits
  a different keysym depending on NumLock, so binding one alone gives a remote
  that mysteriously works only half the time.
- **`locked = true`** on play/pause so it still works with the screen locked —
  pausing the TV shouldn't require unlocking the laptop.
- **`repeating = true`** on the directions, so holding a direction scrolls
  through a list the way a real remote does.
- **`Escape` resets the submap** as an escape hatch. If the shell restarts or
  crashes while the popup is open, the submap would otherwise stay active and
  the numpad would appear stuck.

## Verify

```bash
hyprctl binds | grep -c Roku          # expect the global bind plus submap binds
~/.config/omarchy/plugins/amorey.roku/roku.sh discover
```

Press SUPER + numpad-plus to toggle playback. Open the bar widget and try the
numpad D-pad; close it and confirm the numpad types digits again.

## Revert

Delete the block and `hyprctl reload`. Note the `amorey.roku` widget expects the
`roku` submap to exist — remove the widget too, or its popup will simply have no
keyboard control.
