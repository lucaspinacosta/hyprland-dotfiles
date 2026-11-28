---------------
---- INPUT ----
---------------

hl.config({
	input = {
		-- External keyboards default to US English, regardless of Bluetooth or
		-- 2.4 GHz receiver transport.
		kb_layout = "us",
		kb_variant = "",
		kb_model = "",
		kb_options = "",
		kb_rules = "",

		follow_mouse = 1,

		sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

		touchpad = {
			natural_scroll = false,
		},
	},
})

-- Keep the integrated laptop keyboard on its physical Portuguese layout.
hl.device({
	name = "ite-tech.-inc.-ite-device(8910)",
	kb_layout = "pt",
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})
