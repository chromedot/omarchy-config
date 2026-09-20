# Adds the custom bar widgets and background plugin to shell.json.
# Idempotent: re-running changes nothing. The widgets are inserted just before
# omarchy.agents in the right section so they sit left of the system icons.
def has_id($id): any(.[]?; .id == $id);

.bar.layout.right |= (
  if has_id("amorey.roku") then .
  else
    (map(.id == "omarchy.agents") | index(true)) as $at
    | if $at == null then . + [{"id":"amorey.roku"},{"id":"amorey.thermostat"}]
      else .[0:$at] + [{"id":"amorey.roku"},{"id":"amorey.thermostat"}] + .[$at:]
      end
  end
)
| .plugins = ((.plugins // []) | if has_id("amorey.hotcorner") then . else . + [{"id":"amorey.hotcorner"}] end)
