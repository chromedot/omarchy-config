# Swaps the stock workspace switcher for amorey.workspaces, which is the same
# switcher plus the ability to have a window dropped onto it. Done wherever the
# widget happens to sit, so a moved or vertical bar is handled too.
# Idempotent: re-running changes nothing.
def dedupe: reduce .[] as $w ([]; if any(.[]?; .id == $w.id) then . else . + [$w] end);

.bar.layout |= with_entries(
  .value |= (map(if .id == "omarchy.workspaces" then .id = "amorey.workspaces" else . end) | dedupe)
)
