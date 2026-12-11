hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]", gaps_out = 0, gaps_in = 0 })
hl.window_rule({
	name = "no-gaps-wtv1",
	match = { float = false, workspace = "w[tv1]" },
	border_size = 0,
	rounding = 0,
})
hl.window_rule({
	name = "no-gaps-f1",
	match = { float = false, workspace = "f[1]" },
	border_size = 0,
	rounding = 0,
})

hl.config({
	general = {
		layout = "master",
	}
})

-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
	dwindle = {
		smart_resizing = true,
	},
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
	master = {
		orientation = "center",
		mfact = 0.50,

		-- Preserve the primary window.
		new_status = "slave",
		new_on_top = false,
		new_on_active = "after",

		-- Center the master when there are at least 3 windows.
		slave_count_for_center_master = 2,
		center_master_fallback = "left",
		always_keep_position = false,

		-- Window management.
		smart_resizing = true,
		allow_small_split = false,
		drop_at_cursor = true,
		focus_master_on_close = true,
	},
})

-- Master layout controls
local master_bindings = {
	{ "J",            "swapwithmaster master", "Promote window to master" },
	{ "K",            "focusmaster previous",  "Toggle focus to master" },

	{ "SHIFT + J",    "swapnext",              "Move window forward" },
	{ "SHIFT + K",    "swapprev",              "Move window backward" },

	{ "CTRL + J",     "rollnext",              "Rotate master forward" },
	{ "CTRL + K",     "rollprev",              "Rotate master backward" },

	{ "CTRL + left",  "mfact -0.05",           "Shrink master" },
	{ "CTRL + right", "mfact +0.05",           "Expand master" },
	{ "CTRL + equal", "mfact exact 0.55",      "Reset master size" },

	{ "ALT + left",   "orientationleft",       "Master on left" },
	{ "ALT + right",  "orientationright",      "Master on right" },
	{ "ALT + up",     "orientationcenter",     "Master in center" },
	{ "ALT + down",   "orientationbottom",     "Master at bottom" },

	{ "CTRL + up",    "addmaster",             "Add master window" },
	{ "CTRL + down",  "removemaster",          "Remove master window" },
}

local settings = require('settings')
for _, binding in ipairs(master_bindings) do
	hl.bind(
		settings.mod .. " + " .. binding[1],
		hl.dsp.layout(binding[2]),
		{ description = binding[3] }
	)
end

-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
hl.config({
	scrolling = {
		fullscreen_on_one_column = true,
	},
})

----------------
----  MISC  ----
----------------

hl.config({
	misc = {
		disable_hyprland_logo = true,
		vrr = 3, -- fullscreen with video or game content type
		focus_on_activate = true,
	},
})
