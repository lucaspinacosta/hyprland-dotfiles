------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

-- External monito:wiki 1
--- hl.monitor({
--- output = "DP-13",
--- mode = "1920x1080@100",
--- position = "auto",
--- scale = 1,
--- transform = 0,
--- })

-- External monitor 2
--- hl.monitor({
--- output = "DP-12",
--- mode = "1920x1080@100",
--- position = "auto",
--- scale = 1,
--- transform = 0,
--- })

-- Fallback for any other display
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = 1,
	transform = 0,
})
