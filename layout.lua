local settings = require("settings")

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

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
	master = {
		orientation = "center",
		mfact = settings.master_ratio,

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

-- Master controls: J/K manage order, +/- set the ratio, Alt selects orientation.
local master_bindings = {
	{ "J",            "swapwithmaster master", "Promote window to master" },
	{ "K",            "focusmaster previous",  "Toggle focus to master" },

	{ "SHIFT + J",    "swapnext",              "Move window forward" },
	{ "SHIFT + K",    "swapprev",              "Move window backward" },

	{ "CTRL + J",     "rollnext",              "Rotate master forward" },
	{ "CTRL + K",     "rollprev",              "Rotate master backward" },

	{ "CTRL + minus", "mfact -0.05",           "Shrink master area" },
	{ "CTRL + equal", "mfact +0.05",           "Expand master area" },
	{ "CTRL + 0",     "mfact exact " .. settings.master_ratio, "Reset master area to 50%" },

	{ "ALT + left",   "orientationleft",       "Master on left" },
	{ "ALT + right",  "orientationright",      "Master on right" },
	{ "ALT + up",     "orientationtop",        "Master at top" },
	{ "ALT + down",   "orientationbottom",     "Master at bottom" },
	{ "ALT + C",      "orientationcenter",     "Master in center" },

	{ "CTRL + Page_Up",   "addmaster",          "Add master window" },
	{ "CTRL + Page_Down", "removemaster",       "Remove master window" },
}

for _, binding in ipairs(master_bindings) do
	hl.bind(
		settings.mod .. " + " .. binding[1],
		hl.dsp.layout(binding[2]),
		{ description = binding[3], repeating = binding[1] == "CTRL + minus" or binding[1] == "CTRL + equal" }
	)
end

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
