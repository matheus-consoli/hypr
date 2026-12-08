local settings = require("settings")

hl.bind(settings.mod .. " + P", hl.dsp.exec_cmd("vicinae toggle"))
hl.bind(settings.mod .. " + SHIFT + C", hl.dsp.exec_cmd("vicinae deeplink vicinae://launch/clipboard/history"))
hl.bind(settings.mod .. " + ALT + L", hl.dsp.exec_cmd(settings.little_zen))

hl.bind(settings.mod .. " + N", hl.dsp.exec_cmd("swaync-client -t -sw"))

hl.bind(
	"Print",
	hl.dsp.exec_cmd('grim -g "$(slurp)" -t ppm - | satty --filename - --copy-command wl-copy --early-exit')
)

-- Application and window shortcuts.
hl.bind(settings.mod .. " + return", hl.dsp.exec_cmd(settings.terminal))
hl.bind(settings.mod .. " + C", hl.dsp.window.close())
hl.bind(
	settings.mod .. " + M",
	hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")
)
hl.bind(settings.mod .. " + E", hl.dsp.exec_cmd(settings.file_manager))
hl.bind(settings.mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(settings.mod .. " + J", hl.dsp.layout("togglesplit")) -- dwindle only

-- Move focus with settings.mod + arrow keys
hl.bind(settings.mod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(settings.mod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(settings.mod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(settings.mod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with settings.mod + [0-9]
-- Move active window to a workspace with settings.mod + SHIFT + [0-9]
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	hl.bind(settings.mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(settings.mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(settings.mod .. " + space", function()
	hl.dispatch(hl.dsp.window.fullscreen({ action = "toggle" }))
end)
hl.bind(settings.mod .. " + f", function()
	hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
end)

-- Scroll through existing workspaces with settings.mod + scroll
hl.bind(settings.mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(settings.mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with settings.mod + LMB/RMB and dragging
hl.bind(settings.mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(settings.mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("swayosd-client --output-volume +5 --max-volume 100"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("swayosd-client --output-volume -5"),
	{ locked = true, repeating = true }
)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"), { locked = true })
hl.bind(
	"XF86MonBrightnessUp",
	hl.dsp.exec_cmd("swayosd-client --brightness +5 --min-brightness 1"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86MonBrightnessDown",
	hl.dsp.exec_cmd("swayosd-client --brightness -5 --min-brightness 1"),
	{ locked = true, repeating = true }
)

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
