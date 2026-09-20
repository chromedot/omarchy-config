# Bigger shell font

**File:** `~/.config/omarchy/shell.toml` · **Tweak:** `bar-font`

## The change

```toml
[font]
base-size = 15
```

Omarchy's default is `12`. On this display that was small enough to need a
squint for the clock and bar widgets.

## Why `shell.toml` and not `shell.json`

`shell.toml` holds **machine-level** shell overrides, and these survive theme
switches. Omarchy themes can carry their own font sizing, and a value set in the
theme layer gets replaced the next time `omarchy theme set` runs. Putting the
size here means it is the display-density preference of *this machine* and is
not reconsidered on every theme change.

This is the right home for any future setting that is about this hardware rather
than about how things look — it is per-machine config, so it is also the one
file here you may not want to copy verbatim to a different screen.

## Verify

```bash
cat ~/.config/omarchy/shell.toml
omarchy restart shell
```

## Revert

Delete the file (or the `[font]` block) and `omarchy restart shell` to fall back
to the default of 12.
