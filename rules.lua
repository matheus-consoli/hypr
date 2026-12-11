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

-- Match the initial title so navigation does not stop identifying Little Zen.
hl.window_rule({
	name = "little-zen-floating-centered",
	match = { class = "^zen$", initial_title = "^Little Zen$" },
	float = true,
	center = true,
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

-- Open the macropad editor at its requested desktop size.
hl.window_rule({
	name = "sdcx-macropad-floating",
	match = { class = "^Sdcxmacropad$" },
	float = true,
	center = true,
})

-- Flameshot's capture overlay must float without compositor effects.
hl.window_rule({
	name = "flameshot-overlay",
	match = { class = "^(flameshot|org.flameshot.Flameshot)$" },
	float = true,
	pin = true,
	decorate = false,
	no_anim = true,
	no_blur = true,
	no_shadow = true,
	border_size = 0,
	rounding = 0,
})

-- Portal dialogs otherwise tile beneath floating scratchpad windows.
hl.window_rule({
	name = "portal-file-chooser-floating",
	match = { class = "^xdg-desktop-portal-gtk$" },
	float = true,
	center = true,
	size = { "monitor_w * 0.60", "monitor_h * 0.70" },
	focus_on_activate = true,
})
