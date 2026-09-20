# Decode video on the Intel GPU, not the NVIDIA one

**File:** `~/.config/hypr/hyprland.lua` · **Tweak:** `intel-vaapi`

## Symptom

YouTube in Chrome flickered and stuttered, and the NVIDIA GPU never dropped to
its idle power state — fans stayed audible and battery life suffered on a
machine that should have been sitting near idle for video playback.

## Cause

This is a hybrid-graphics laptop: Intel iGPU + NVIDIA dGPU. The display is
driven by the **Intel** GPU. Omarchy's default environment points VA-API at the
NVIDIA card, so every decoded video frame was decoded on the dGPU and then
copied across to the Intel GPU for display. That cross-GPU copy is what showed
up as flicker and stutter, and it kept the dGPU awake the whole time.

## The change

```lua
hl.env("LIBVA_DRIVER_NAME", "iHD")
```

`iHD` is the modern Intel media driver (`intel-media-driver`). Setting it via
`hl.env` puts it in Hyprland's environment, so every app launched from the
session inherits it.

## Why this way

- `hl.env` rather than `~/.profile` or a systemd drop-in, because Hyprland
  starts the session — anything set later doesn't reach already-launched apps.
- `iHD` rather than the older `i965`: `i965` is unmaintained and doesn't cover
  the codecs current browsers negotiate.

## Verify

```bash
vainfo | head -5                 # should report the iHD driver
```

Then play a 1080p+ YouTube video and check `nvidia-smi` — the dGPU should stay
idle with no Chrome process attached. `chrome://media-internals` confirms
hardware decode is active.

## Revert

Delete the `hl.env` line and `hyprctl reload`, then restart Chrome.
