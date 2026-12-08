hl.window_rule({
	-- Ignore maximize requests from all apps. You'll probably like this.
	name = "suppress-maximize-events",
	match = { class = ".*" },

	suppress_event = "maximize",
})

hl.window_rule({
	name = "auto-float-pip",
	match = {
		title = "Picture-in-Picture",
		class = "zen",
	},
	float = true,
	size = {
		"monitor_w * 0.20",
		"monitor_h * 0.28",
	},
	move = {
		"monitor_w - (monitor_w * 0.20) - 9",
		"40",
	},
})

hl.window_rule({
	-- Fix some dragging issues with XWayland
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},

	no_focus = true,
})

hl.layer_rule({
	match = { namespace = "vicinae" },
	name = "vicinae-blur",
	blur = true,
	ignore_alpha = 0,
})

hl.layer_rule({
	match = { namespace = "swaync-control-center" },
	blur = true,
	ignore_alpha = 0.5,
})
hl.layer_rule({
	match = { namespace = "swaync-notification-window" },
	blur = true,
	ignore_alpha = 0.5,
})

-- Hyprland-run windowrule
hl.window_rule({
	name = "move-hyprland-run",
	match = { class = "hyprland-run" },

	move = "20 monitor_h-120",
	float = true,
})

-- Keep TONE3000 floating to avoid its fullscreen and tiled sizing issues.
hl.window_rule({
	name = "tone3000-float",
	match = { class = "^TONE3000$" },
	float = true,
})
