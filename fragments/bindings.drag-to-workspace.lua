-- Throw a window onto a workspace: hold SUPER, drag the window over a pill in
-- the bar's workspace widget, let go, and it lands there. Needs the
-- amorey.workspaces bar widget, which is what knows where the pills are.
--
-- The `drag` and `click` flags are release-time binds and both are inert while
-- binds.drag_threshold is 0, which is Hyprland's default, so it has to be set
-- for any of this to fire. 8px is past the shake of an ordinary click without
-- being far enough to feel laggy.
hl.config({ binds = { drag_threshold = 8 } })

local drop_to_workspace = "~/.config/omarchy/plugins/amorey.workspaces/drag-to-workspace"

-- All three are non-consuming so Omarchy's own SUPER + left-mouse binding
-- still receives the event and keeps doing the actual window dragging.
o.bind("SUPER + mouse:272", "Show workspace drop targets", drop_to_workspace .. " start", { non_consuming = true })
o.bind("SUPER + mouse:272", "Drop window on a workspace", drop_to_workspace .. " drop", { drag = true, non_consuming = true })
o.bind("SUPER + mouse:272", "Clear workspace drop targets", drop_to_workspace .. " cancel", { click = true, non_consuming = true })
