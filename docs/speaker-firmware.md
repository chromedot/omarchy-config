# Force the TAS2781 speaker amps to load their DSP tuning

**File:** `~/.config/hypr/autostart.lua` · **Tweak:** `speaker-firmware`

## Symptom

Laptop speakers sounded thin and tinny with no bass at all — as if the speakers
were being driven flat, with none of the voicing the hardware ships with.
Headphones were unaffected. It came back after every resume from suspend.

## Cause

The TAS2781 smart amps need a firmware blob (their DSP tuning profile) pushed
to them before they sound correct. The amps come up without it, and nothing in
the normal boot or resume path reloads it. Without the tuning the amps run a
flat, protective default — which is exactly the thin sound heard.

ALSA exposes a control for this: `Speaker Force Firmware Load`.

## The change

```lua
o.exec_on_start("amixer -c 0 cset iface=CARD,name='Speaker Force Firmware Load' on")
```

## Why this way

- `o.exec_on_start` rather than `launch_on_start`: this is a one-shot command
  that exits, not a daemon to supervise.
- Running it from Hyprland's autostart means it re-runs on every session start,
  which covers the resume case in practice without a separate sleep hook.
- `-c 0` targets the first card. If a dock or USB audio device ever shifts card
  numbering, confirm the index with `aplay -l` before assuming this still lands.

## Verify

```bash
amixer -c 0 controls | grep -i firmware          # the control exists
amixer -c 0 cget iface=CARD,name='Speaker Force Firmware Load'
```

Then play music on the internal speakers — bass should be present.

## Revert

Delete the line and reboot. (Setting the control `off` does not undo a load
that already happened; the amps keep the tuning until they lose power.)
