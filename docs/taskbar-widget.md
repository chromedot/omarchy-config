# Taskbar in the bar

**File:** `~/.config/omarchy/shell.json` · **Tweak:** `taskbar-widget`
**Depends on:** the `amorey.taskbar` plugin ([omarchy-taskbar](../../omarchy-taskbar), separate repo)

## Goal

On the 45" ultrawide, finding a window means remembering which workspace it is
on. Omarchy ships no dock or taskbar. The bar has workspaces, the active
window's title, and the tray, but nothing that lists running apps. The goal was
an icon for every running app plus pinned launchers, the same on every
workspace.

## The change

Adds the widget straight after the workspace switcher:

```json
"left": [ {"id":"omarchy.menu"}, {"id":"amorey.workspaces"}, {"id":"amorey.taskbar"} ]
```

The widget itself, along with why it's built the way it is, lives in the
`omarchy-taskbar` repo. This tweak only places it in the bar.

## Why this way

- **Inside the existing bar, not a separate dock.** The top bar had plenty of
  empty room on a 5120 px wide screen. A bottom dock such as `nwg-dock-hyprland`
  would cost screen height, add another daemon, and only roughly follow the
  Omarchy theme. A bar widget uses the shell's own theme and icon lookup.
- **Next to the workspace switcher**, so "where am I" and "what's open" read
  together. The jq finds the switcher whether it is `amorey.workspaces` (the
  `workspace-widget` tweak) or the stock `omarchy.workspaces`, so the order the
  tweaks are applied in doesn't matter.
- **Pairs with `workspace-widget`.** Dragging an icon onto a workspace number
  uses the `amorey.workspaces` switcher's own hit-testing and drop highlight, so
  that tweak needs to be applied too. Without it, the drag does nothing.
- **Pins are not part of this tweak.** They're per-user state that the widget
  writes with `omarchy bar set` when you pin from the right-click menu, the same way the display
  panel owns the scale in `monitors.lua`.

## Verify

```bash
jq -c '.bar.layout.left' ~/.config/omarchy/shell.json   # ... amorey.taskbar
```

Running apps appear as icons left of center. Right-click one and choose **Pin to
taskbar**. Drag an icon onto a workspace number to send its window there.

## Revert

```bash
omarchy plugin disable amorey.taskbar
```

Or delete the `{"id":"amorey.taskbar"}` entry from `shell.json`. It reloads on
save.
