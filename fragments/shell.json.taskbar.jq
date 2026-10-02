# Places the amorey.taskbar widget straight after the workspace switcher
# (amorey.workspaces or the stock omarchy.workspaces), in whichever section that
# sits; with no switcher on the bar it goes at the end of the left section.
# Idempotent: re-running changes nothing.
def has_id($id): any(.[]?; .id == $id);
def is_switcher: .id == "amorey.workspaces" or .id == "omarchy.workspaces";

if ([.bar.layout[]?[]?] | has_id("amorey.taskbar")) then .
elif ([.bar.layout[]?[]?] | any(is_switcher)) then
  .bar.layout |= with_entries(
    .value |= (
      (map(is_switcher) | index(true)) as $at
      | if $at == null then . else .[0:$at + 1] + [{"id":"amorey.taskbar"}] + .[$at + 1:] end
    )
  )
else
  .bar.layout.left = ((.bar.layout.left // []) + [{"id":"amorey.taskbar"}])
end
