local settings = require("settings")

-- One shortcut per action; Vicinae also evaluates expressions in its search.
hl.bind(settings.mod .. " + P", hl.dsp.exec_cmd(settings.launcher), { description = "Toggle launcher" })
hl.bind(
	settings.mod .. " + V",
	hl.dsp.exec_cmd("vicinae deeplink vicinae://launch/clipboard/history"),
	{ description = "Open clipboard history" }
)
hl.bind(settings.mod .. " + ALT + L", hl.dsp.exec_cmd(settings.little_zen), { description = "Open Little Zen" })

hl.bind(settings.mod .. " + N", hl.dsp.exec_cmd("swaync-client -t -sw"), { description = "Toggle notifications" })

-- Select the active monitor explicitly to skip Flameshot's monitor picker.
local function screenshot(options)
	local monitor = hl.get_active_monitor()
	hl.exec_cmd(
		"flatpak run --env=QT_QPA_PLATFORM=wayland org.flameshot.Flameshot screen --number "
			.. (monitor and monitor.id or 0)
			.. " "
			.. options
	)
end
hl.bind("Print", function()
	screenshot("--edit")
end, { description = "Select and annotate screenshot with Flameshot" })
hl.bind("SHIFT + Print", function()
	screenshot("--clipboard")
end, {
	description = "Copy current monitor screenshot",
})

-- Application and window shortcuts.
hl.bind(settings.mod .. " + return", hl.dsp.exec_cmd(settings.terminal), { description = "Open terminal" })
hl.bind(settings.mod .. " + C", hl.dsp.window.close(), { description = "Close window" })
hl.bind(
	settings.mod .. " + CTRL + SHIFT + M",
	hl.dsp.exec_cmd("hyprshutdown"),
	{ description = "Log out (close applications)" }
)
hl.bind(settings.mod .. " + L", hl.dsp.exec_cmd(settings.lock), { description = "Lock session" })
hl.bind(settings.mod .. " + E", hl.dsp.exec_cmd(settings.file_manager), { description = "Open file manager" })
hl.bind(settings.mod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }), { description = "Toggle fullscreen" })
hl.bind(settings.mod .. " + space", hl.dsp.window.float({ action = "toggle" }), { description = "Toggle floating" })

-- Arrows focus; Shift moves; Ctrl resizes. The same directions work tiled or floating.
local directions = {
	{ key = "left", x = -1, y = 0 },
	{ key = "right", x = 1, y = 0 },
	{ key = "up", x = 0, y = -1 },
	{ key = "down", x = 0, y = 1 },
}
for _, direction in ipairs(directions) do
	hl.bind(settings.mod .. " + " .. direction.key, hl.dsp.focus({ direction = direction.key }), {
		description = "Focus " .. direction.key,
		repeating = true,
	})
	hl.bind(settings.mod .. " + SHIFT + " .. direction.key, function()
		local window = hl.get_active_window()
		if not window then return end
		if window.floating then
			hl.dispatch(hl.dsp.window.move({
				x = direction.x * settings.resize_step,
				y = direction.y * settings.resize_step,
				relative = true,
			}))
		else
			hl.dispatch(hl.dsp.window.move({ direction = direction.key }))
		end
	end, { description = "Move window " .. direction.key, repeating = true })
	hl.bind(settings.mod .. " + CTRL + " .. direction.key, hl.dsp.window.resize({
		x = direction.x * settings.resize_step,
		y = direction.y * settings.resize_step,
		relative = true,
	}), { description = "Resize window " .. direction.key, repeating = true })
end
hl.bind(settings.mod .. " + Tab", hl.dsp.window.cycle_next({ next = true }), { description = "Focus next window" })
hl.bind(settings.mod .. " + SHIFT + Tab", hl.dsp.window.cycle_next({ next = false }), { description = "Focus previous window" })

-- Switch workspaces with settings.mod + [0-9]
-- Move active window to a workspace with settings.mod + SHIFT + [0-9]
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	hl.bind(
		settings.mod .. " + " .. key,
		hl.dsp.focus({ workspace = i }),
		{ description = "Switch to workspace " .. i }
	)
	hl.bind(
		settings.mod .. " + SHIFT + " .. key,
		hl.dsp.window.move({ workspace = i, follow = false }),
		{ description = "Move window to workspace " .. i }
	)
end

-- Scroll through existing workspaces with settings.mod + scroll
hl.bind(settings.mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { description = "Next workspace" })
hl.bind(settings.mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }), { description = "Previous workspace" })

-- Move/resize windows with settings.mod + LMB/RMB and dragging
hl.bind(settings.mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Move window" })
hl.bind(settings.mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize window" })

-- Output volume OSD is displayed by volume-osd.service for keys and hardware alike.
-- Laptop multimedia keys for volume and LCD brightness
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume --limit 1.0 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true, description = "Raise volume" }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true, description = "Lower volume" }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, description = "Toggle audio mute" }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd(settings.microphone_mute),
	{ locked = true, description = "Toggle microphone mute" }
)
hl.bind(
	"XF86MonBrightnessUp",
	hl.dsp.exec_cmd("/usr/bin/python3 /home/consoli/.config/hypr/scripts/brightness-control.py up"),
	{ locked = true, repeating = true, description = "Raise brightness" }
)
hl.bind(
	"XF86MonBrightnessDown",
	hl.dsp.exec_cmd("/usr/bin/python3 /home/consoli/.config/hypr/scripts/brightness-control.py down"),
	{ locked = true, repeating = true, description = "Lower brightness" }
)

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true, description = "Next track" })
hl.bind(
	"XF86AudioPause",
	hl.dsp.exec_cmd("playerctl play-pause"),
	{ locked = true, description = "Pause or resume playback" }
)
hl.bind(
	"XF86AudioPlay",
	hl.dsp.exec_cmd("playerctl play-pause"),
	{ locked = true, description = "Pause or resume playback" }
)
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true, description = "Previous track" })

-- Both microphone buttons change mute directly before asking for an OSD.
hl.bind("F13", hl.dsp.exec_cmd(settings.microphone_mute), {
	locked = true,
	description = "Toggle microphone mute",
})
