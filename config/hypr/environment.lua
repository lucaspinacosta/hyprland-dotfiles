---------------------------
---- CURSOR ---------------
---------------------------

hl.env("XCURSOR_THEME", "Oxygen_White")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

---------------------------
---- QT / KDE -------------
---------------------------

hl.env("QT_QPA_PLATFORMTHEME", "kde")

---------------------------
---- MULTI GPU ------------
---------------------------

-- hl.env("AQ_DRM_DEVICES", "/dev/dri/card1:/dev/dri/card2")
-- Required for the built-in display. Keep this enabled.
-- hl.env("AQ_NO_ATOMIC", "1")
-- hl.env("AQ_FORCE_LINEAR_BLIT", "0")
-- hl.env("AQ_MGPU_NO_EXPLICIT", "1")
