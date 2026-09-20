-- Roku play/pause on whichever Roku is picked in the amorey.roku bar widget.
-- SUPER + numpad plus.
o.bind("SUPER + KP_Add", "Roku play/pause", "~/.config/omarchy/plugins/amorey.roku/roku.sh key Play", { locked = true })

-- Roku remote numpad, live only while the amorey.roku popup is open: the
-- widget enters this submap when you click it open and resets on close.
-- Both keysyms are bound so it works with NumLock on or off.
local roku = "~/.config/omarchy/plugins/amorey.roku/roku.sh key "
hl.define_submap("roku", function()
  for _, k in ipairs({
    { "KP_8", "KP_Up", "Up" },
    { "KP_4", "KP_Left", "Left" },
    { "KP_6", "KP_Right", "Right" },
    { "KP_2", "KP_Down", "Down" },
    { "KP_5", "KP_Begin", "Select" },
  }) do
    o.bind(k[1], "Roku " .. k[3], roku .. k[3], { repeating = true })
    o.bind(k[2], "Roku " .. k[3], roku .. k[3], { repeating = true })
  end
  o.bind("KP_Multiply", "Roku options", roku .. "Info")
  o.bind("SUPER + KP_Add", "Roku play/pause", roku .. "Play")
  -- Escape hatch in case the shell goes away with the popup open.
  hl.bind("Escape", hl.dsp.submap("reset"))
end)
