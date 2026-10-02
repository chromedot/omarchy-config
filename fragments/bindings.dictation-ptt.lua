-- Dictation push-to-talk: hold Right Ctrl instead of F9.
-- non_consuming keeps Ctrl working normally in apps; ignore_mods lets the
-- release fire even though Ctrl itself is held as a modifier.
hl.unbind("F9")
o.bind("Control_R", "Start dictation (push-to-talk)", "voxtype record start", { non_consuming = true, ignore_mods = true })
o.bind("Control_R", "Stop dictation (push-to-talk)", "voxtype record stop", { release = true, non_consuming = true, ignore_mods = true })
-- Right Option (Alt_R) as well: the MX Keys Mac has no Right Ctrl, and with the
-- lid closed the laptop keyboard is out of reach.
o.bind("Alt_R", "Start dictation (push-to-talk)", "voxtype record start", { non_consuming = true, ignore_mods = true })
o.bind("Alt_R", "Stop dictation (push-to-talk)", "voxtype record stop", { release = true, non_consuming = true, ignore_mods = true })
