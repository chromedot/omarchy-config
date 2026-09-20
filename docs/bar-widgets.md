# Custom bar widgets and the hot corner

**File:** `~/.config/omarchy/shell.json` · **Tweak:** `bar-widgets`
**Depends on:** the `amorey.roku`, `amorey.thermostat`, `amorey.hotcorner`
plugins (separate repos)

## The change

Registers three custom plugins with the Omarchy shell — two visible bar widgets
and one background service:

```json
"bar": { "layout": { "right": [ ..., {"id":"amorey.roku"}, {"id":"amorey.thermostat"}, {"id":"omarchy.agents"}, ... ] } },
"plugins": [ {"id":"amorey.hotcorner"} ]
```

| Plugin | Where | What |
|--------|-------|------|
| `amorey.roku` | bar, right | Roku remote for TVs on the LAN |
| `amorey.thermostat` | bar, right | Radio Thermostat control + weekly schedule |
| `amorey.hotcorner` | `plugins` | Mac-style top-left hot corner opens the menu |

## Why the placement

- The two widgets go **immediately before `omarchy.agents`**, which puts them to
  the left of the system status cluster (bluetooth/network/audio/battery). Those
  system icons are muscle-memory targets at the far right; pushing them around
  would be more disruptive than the widgets are worth.
- `amorey.hotcorner` goes in the top-level **`plugins`** array, not in a bar
  section, because it draws nothing in the bar — it only watches pointer
  position. Bar sections are for things that render.

## How this is applied

Unlike the Lua tweaks (which append to the end of a file), `shell.json` needs a
structural edit in the middle of an array. `install.sh` applies it with a `jq`
program, `fragments/shell.json.jq`, which inserts the entries only if absent —
so it survives `omarchy refresh shell` and re-running the installer.

## Verify

```bash
jq '.bar.layout.right[].id, .plugins[].id' ~/.config/omarchy/shell.json
omarchy restart shell
```

## Revert

Remove the three entries and `omarchy restart shell`, or reset the whole file
with `omarchy refresh shell`.
