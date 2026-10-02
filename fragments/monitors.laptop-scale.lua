-- Pin the laptop panel to 1.25 so the scale picked for the external monitor
-- (saved into the catch-all rule above) doesn't shrink the 3200x2000 panel when
-- the lid opens.
hl.monitor({ output = "eDP-2", mode = "preferred", position = "auto", scale = 1.25 })
