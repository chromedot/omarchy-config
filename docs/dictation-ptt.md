# Push-to-talk dictation on Right Ctrl

**File:** `~/.config/hypr/bindings.lua` · **Tweak:** `dictation-ptt`

## Goal

Omarchy binds dictation (`voxtype`) to **F9** as a toggle. Two problems: F9 is a
reach on this keyboard, and a toggle means the mic can be left recording by
accident. Right Ctrl is unused, sits under the hand, and lends itself to
hold-to-talk — the mic is open exactly as long as the key is held.

## The change

```lua
hl.unbind("F9")
o.bind("Control_R", "Start dictation (push-to-talk)", "voxtype record start",
  { non_consuming = true, ignore_mods = true })
o.bind("Control_R", "Stop dictation (push-to-talk)", "voxtype record stop",
  { release = true, non_consuming = true, ignore_mods = true })
```

## Why the two flags matter

Binding a bare modifier key is the awkward part, and both flags are load-bearing:

| Flag | Without it |
|------|-----------|
| `non_consuming` | Hyprland swallows the keypress, so Right Ctrl stops working as Ctrl — Ctrl+C, Ctrl+V etc. break in every app. |
| `ignore_mods` | The **release** binding never fires. By the time you let go, Ctrl is itself held as an active modifier, so the release event doesn't match a binding declared without modifiers — and the mic stays open. |

`hl.unbind("F9")` first, so the stock toggle doesn't linger alongside the new
binding and leave two ways to start a recording that disagree about state.

## Verify

```bash
hyprctl binds | grep -A3 Control_R
```

Hold Right Ctrl and speak — text should appear on release. Then confirm Ctrl+C
still copies normally in a terminal and a browser.

## Revert

Delete the three lines (including the `hl.unbind`) and `hyprctl reload` — F9
returns to being the stock dictation toggle.
