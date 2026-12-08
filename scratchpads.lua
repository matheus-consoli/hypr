local settings = require("settings")

-- Each scratchpad owns its command, shortcut, matching rule and geometry.
-- Initial placement overrides preserve placement before the resize handler runs.
local scratchpads = {
	{
		id = "telegram",
		command = "telegram-desktop",
		key = "T",
		match = { class = "^(telegram-desktop_telegram-desktop)$" },
		rule_name = "telegram-scratchpad",
		width = 0.25,
		height = 0.80,
		x = 0.02,
		y = 0.10,
		initial_move = { "window_w * 0.02", "window_h * 0.13" },
		focus_on_activate = false,
		stay_focused = false,
	},
	{
		id = "spotify",
		command = "/opt/google/chrome/google-chrome --profile-directory=Default --app-id=pjibgclleladliembfgfagdaldikeohf",
		key = "S",
		match = { initial_title = "Spotify" },
		width = 0.60,
		height = 0.68,
		x = 0.20,
		y = 0.16,
		skip_initial_move = true,
	},
	{
		id = "terminal",
		command = settings.terminal .. " --class kitty-dropterm",
		key = "SHIFT + return",
		match = { class = "^kitty-dropterm$" },
		rule_name = "terminal-scratchpad",
		width = 0.55,
		height = 0.30,
		x = 0.225,
		y = 0.04,
		initial_move = { "monitor_w * 0.225", "48" },
	},
	{
		id = "emacs",
		command = [[emacsclient -c -n -a "" -F '((name . "emacs-scratchpad") (title . "emacs-scratchpad"))']],
		key = "SHIFT + E",
		match = { initial_title = "^emacs-scratchpad$" },
		rule_name = "emacs-scratchpad",
		width = 0.80,
		height = 0.80,
		x = 0.10,
		y = 0.10,
	},
}

local by_workspace = {}
for _, pad in ipairs(scratchpads) do
	local workspace = "special:" .. pad.id
	by_workspace[workspace] = pad

	local move
	if not pad.skip_initial_move then
		move = pad.initial_move or {
			"monitor_w * " .. pad.x,
			"monitor_h * " .. pad.y,
		}
	end
	hl.window_rule({
		name = pad.rule_name,
		match = pad.match,
		workspace = workspace,
		float = true,
		focus_on_activate = pad.focus_on_activate,
		stay_focused = pad.stay_focused,
		size = { "monitor_w * " .. pad.width, "monitor_h * " .. pad.height },
		move = move,
	})
	hl.bind(settings.mod .. " + " .. pad.key, hl.dsp.workspace.toggle_special(pad.id))
end

hl.on("workspace.created", function(ws)
	if not ws.is_empty then
		return
	end
	local pad = by_workspace[ws.name]
	if pad then
		hl.exec_cmd(pad.command, { workspace = ws.name .. " silent" })
	end
end)

hl.on("workspace.special_active", function(ws, monitor)
	if not ws or not monitor then
		return
	end
	local pad = by_workspace[ws.name]
	if not pad then
		return
	end

	local width = monitor.size.width / monitor.scale
	local height = monitor.size.height / monitor.scale
	for _, window in ipairs(hl.get_workspace_windows(ws.name)) do
		if window.floating then
			hl.dispatch(hl.dsp.window.resize({
				window = window,
				x = math.floor(width * pad.width),
				y = math.floor(height * pad.height),
				relative = false,
			}))
			hl.dispatch(hl.dsp.window.move({
				window = window,
				x = math.floor(monitor.position.x + width * pad.x),
				y = math.floor(monitor.position.y + height * pad.y),
				relative = false,
			}))
		end
	end
end)
