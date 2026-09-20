-- TAS2781 speaker amps skip loading their DSP tuning (thin/tinny sound, no bass).
-- Forcing a firmware load on each wake restores full sound.
o.exec_on_start("amixer -c 0 cset iface=CARD,name='Speaker Force Firmware Load' on")
