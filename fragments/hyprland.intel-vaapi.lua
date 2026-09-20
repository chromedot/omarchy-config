-- Hybrid Intel + NVIDIA laptop: the screen is driven by the Intel GPU, so decode
-- video there too. Decoding on NVIDIA (Omarchy's default) made YouTube in Chrome
-- flicker/stutter and kept the NVIDIA GPU awake.
hl.env("LIBVA_DRIVER_NAME", "iHD")
