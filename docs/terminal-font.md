# Bigger terminal font

**File:** `~/.config/foot/foot.ini` · **Tweak:** `terminal-font`

## The change

```ini
font=JetBrainsMono Nerd Font:size=11
```

Omarchy's default for foot is `size=9`. That was too small to read comfortably
on this display, so it went to 11. (It was briefly 14, but the real problem was the
whole display scale, so that was reverted — see `laptop-scale`; the two compound.)

## Why this way

`foot.ini` is otherwise identical to Omarchy's stock file (it still `include`s
the current theme's colors), so the fragment is the whole file and the tweak
uses the `copy` kind, like `bar-font`. The font size lives in `foot.ini`, not in
the theme, so it survives `omarchy theme set`.

Only foot is changed. Alacritty, Ghostty and kitty are installed too but are not
the terminal used day to day; if you switch, set their size to match
(`alacritty.toml` `[font] size`, ghostty `font-size`, kitty `font_size`).

## Verify

```bash
grep '^font=' ~/.config/foot/foot.ini   # size=11
./install.sh check                      # terminal-font [applied]
```

Already-open terminals keep their old size; open a new one. To resize just one
window without editing the file, use `Ctrl`+`+` / `Ctrl`+`-` (`Ctrl`+`0` resets).

## Revert

Set `size=` back in `foot.ini` (stock is `9`) and open a new terminal.
