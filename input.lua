hl.config({
	input = {
		kb_layout = "br",
		kb_variant = "abnt2",

		follow_mouse = 1,

		sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

		touchpad = {
			natural_scroll = false,
			disable_while_typing = true,
			tap_to_click = true,
			drag_lock = true,
			tap_and_drag = true,
			scroll_factor = 1.0,
		},
	},
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})

-- Per-device input settings.
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
	name = "logitech-ergo-m575",
	accel_profile = "adaptative",
	sensitivity = 0.99,
})
