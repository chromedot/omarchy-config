# On-screen display when the power profile changes

**Files:** `~/.config/hypr/autostart.lua`, `~/.local/bin/power-profile-osd`
**Tweak:** `power-profile-osd`

## Goal

This laptop has an Fn+Q key that cycles the platform power profile
(power saver → balanced → performance). The hardware changes profile silently,
so there was no way to tell which mode you had landed in without opening a menu.

## Why a custom script

The obvious approach is to watch `power-profiles-daemon` over D-Bus. In practice
that lags Fn+Q by roughly **two seconds** — long enough that the popup felt
broken and you'd press the key again, overshooting the profile you wanted.

The kernel exposes the value directly at:

```
/sys/firmware/acpi/platform_profile
```

and supports `poll()` notification on it, so the script blocks on the sysfs file
and reacts the instant the firmware changes it — no polling loop, no daemon lag.
It then shells out to Omarchy's own OSD so the popup matches the rest of the
desktop (same style as the volume and brightness OSDs).

## The change

`bin/power-profile-osd` is installed to `~/.local/bin/` and started by Hyprland:

```lua
o.launch_on_start("$HOME/.local/bin/power-profile-osd")
```

`o.launch_on_start` (not `exec_on_start`) because this one is a long-lived
process that should be supervised for the whole session.

## Verify

```bash
pgrep -af power-profile-osd      # running
cat /sys/firmware/acpi/platform_profile
```

Press Fn+Q — the OSD should appear immediately, naming the new profile.

## Revert

Remove the `launch_on_start` line, `hyprctl reload`, and
`pkill -f power-profile-osd`.
