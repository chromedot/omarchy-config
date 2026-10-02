# Sharper text on the external LCD with subpixel antialiasing

**File:** `~/.config/fontconfig/conf.d/10-subpixel-rgb.conf` · **Tweak:** `subpixel-fonts`

## Symptom

Text on the 45" LG UltraGear 45GR75DC (5120x1440, ~118 PPI) looked slightly soft, even at
scale 1.0 with native Wayland apps — so neither fractional scaling nor
XWayland was the cause.

## Cause

With no user fontconfig, fonts render with **grayscale** antialiasing and slight
hinting (GNOME's `font-antialiasing` is also `grayscale`). That's fine on the
laptop's high-density 3.2K panel, but at ~118 PPI grayscale-smoothed glyph edges
read as blur. Subpixel antialiasing triples the effective horizontal resolution
of glyph edges on an RGB-stripe LCD.

## Panel check (why subpixel is safe here)

Subpixel rendering is only correct on an RGB-stripe LCD; on WOLED / QD-OLED it
causes colour fringing. The 45GR75DC is a VA LCD. Its EDID doesn't carry the
model number ("LG ULTRAGEAR" only), but its HDR block confirms it, reporting a **0.05 cd/m² minimum** and a 700
cd/m² peak *with local dimming* — an LCD (VA) profile, not OLED (which reports
near-zero black). Check yours with:

```bash
edid-decode /sys/class/drm/card*-DP-*/edid | grep -i luminance
```

## The change

A fontconfig drop-in: `antialias` on, `rgba = rgb`, `lcdfilter = lcddefault`,
`hintstyle = hintslight`.

## Why this way

- **A `conf.d` drop-in** rather than `fonts.conf`, so it stands alone and
  reverting is deleting one file.
- **`hintslight`** kept as-is: stronger hinting distorts glyph shapes; the
  sharpness gain comes from `rgba`, not from hinting.
- **Global, not per-monitor.** Fontconfig has no per-output setting. On the
  laptop's high-density LCD at 1.25 subpixel rendering is harmless.
- **Not the scale.** At 1.0 nothing is resampled, so changing scale wouldn't
  have sharpened anything.

## Verify

```bash
fc-match -v sans-serif | grep -E 'rgba|lcdfilter'   # rgba: 1 (rgb)
```

Restart apps (Chrome, terminals, `omarchy restart shell`) — fontconfig is read
at startup. Zoomed in on a screenshot, glyph edges should show faint colour
fringes; at normal distance text should look crisper.

## Revert

```bash
rm ~/.config/fontconfig/conf.d/10-subpixel-rgb.conf && fc-cache -f
```

Then restart apps.
