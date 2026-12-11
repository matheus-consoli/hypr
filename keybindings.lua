local settings = require("settings")

hl.bind(settings.mod .. " + P", hl.dsp.exec_cmd("vicinae toggle"), { description = "Toggle Vicinae" })
hl.bind(
	settings.mod .. " + SHIFT + C",
	hl.dsp.exec_cmd("vicinae deeplink vicinae://launch/clipboard/history"),
	{ description = "Open clipboard history" }
)
-- Vicinae evaluates expressions directly in its root search field.
hl.bind(
	settings.mod .. " + SHIFT + V",
	hl.dsp.exec_cmd("vicinae deeplink vicinae://launch/clipboard/history"),
	{ description = "Open clipboard history" }
)
hl.bind(
	settings.mod .. " + SHIFT + P",
	hl.dsp.exec_cmd([[vicinae open --query ""]]),
	{ description = "Open Vicinae calculator (type an expression)" }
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
	settings.mod .. " + M",
	hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"),
	{ description = "Open logout menu" }
)
hl.bind(settings.mod .. " + E", hl.dsp.exec_cmd(settings.file_manager), { description = "Open file manager" })
hl.bind(settings.mod .. " + V", hl.dsp.window.float({ action = "toggle" }), { description = "Toggle floating" })
hl.bind(settings.mod .. " + J", hl.dsp.layout("togglesplit"), { description = "Toggle split direction" }) -- dwindle only

-- Move focus with settings.mod + arrow keys
hl.bind(settings.mod .. " + left", hl.dsp.focus({ direction = "left" }), { description = "Focus left" })
hl.bind(settings.mod .. " + right", hl.dsp.focus({ direction = "right" }), { description = "Focus right" })
hl.bind(settings.mod .. " + up", hl.dsp.focus({ direction = "up" }), { description = "Focus up" })
hl.bind(settings.mod .. " + down", hl.dsp.focus({ direction = "down" }), { description = "Focus down" })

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
		hl.dsp.window.move({ workspace = i }),
		{ description = "Move window to workspace " .. i }
	)
end

hl.bind(settings.mod .. " + space", function()
	hl.dispatch(hl.dsp.window.fullscreen({ action = "toggle" }))
end, { description = "Toggle fullscreen" })
hl.bind(settings.mod .. " + f", function()
	hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
end, { description = "Toggle floating" })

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
	hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"),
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

-- Keypad microphone button; change mute directly, independent of the OSD server.
hl.bind("F13", hl.dsp.exec_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle"), {
	description = "Toggle microphone mute",
})
