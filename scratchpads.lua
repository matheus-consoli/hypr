local settings = require("settings")

-- Each scratchpad owns its command, shortcut, matching rule and geometry.
-- Initial placement overrides preserve placement before the deferred resize runs.
local scratchpads = {
	{
		id = "meetily",
		command = "/home/consoli/.local/bin/meetily",
		key = "ALT + M",
		background_key = "F14",
		match = { class = "^meetily$" },
		rule_name = "meetily-scratchpad",
		width = 0.70,
		height = 0.85,
		x = 0.15,
		y = 0.075,
		focus_on_activate = false,
	},
	{
		id = "chatgpt",
		command = "chatgpt --ozone-platform=wayland --disable-gpu",
		key = "G",
		match = { class = "^chatgpt$" },
		rule_name = "chatgpt-scratchpad",
		width = 0.70,
		height = 0.85,
		x = 0.15,
		y = 0.075,
	},
	{
		id = "whatsapp",
		command = "/opt/google/chrome/google-chrome --profile-directory=Default --app-id=hnpfjngllnobngcgfapefoaidbinmjnm",
		key = "W",
		match = { class = "^chrome-hnpfjngllnobngcgfapefoaidbinmjnm-Default$" },
		rule_name = "whatsapp-scratchpad",
		width = 0.60,
		height = 0.80,
		x = 0.20,
		y = 0.10,
	},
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
		height = 0.45,
		no_blur = true,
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
local launching = {}
local function launch_or_toggle(pad, workspace, background)
	if #hl.get_workspace_windows(workspace) > 0 then
		hl.dispatch(hl.dsp.workspace.toggle_special(pad.id))
		return
	end
	-- Ignore repeated presses while the application is still starting.
	if launching[workspace] and os.time() - launching[workspace] < 30 then
		return
	end
	launching[workspace] = os.time()
	if not background then
		hl.dispatch(hl.dsp.workspace.toggle_special(pad.id))
	end
	hl.exec_cmd(pad.command, { workspace = workspace .. " silent" })
end
for _, pad in ipairs(scratchpads) do
	local workspace = "special:" .. pad.id
	by_workspace[workspace] = pad
	hl.workspace_rule({ workspace = workspace, border_size = 0 })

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
		workspace = workspace .. (pad.background_key and " silent" or ""),
		float = true,
		focus_on_activate = pad.focus_on_activate,
		stay_focused = pad.stay_focused,
		no_blur = pad.no_blur,
		size = { "monitor_w * " .. pad.width, "monitor_h * " .. pad.height },
		move = move,
	})
	if pad.background_key then
		hl.bind(settings.mod .. " + " .. pad.key, function()
			launch_or_toggle(pad, workspace, false)
		end, { description = "Toggle " .. pad.id .. " scratchpad" })
		hl.bind(pad.background_key, function()
			launch_or_toggle(pad, workspace, true)
		end, { description = "Start Meetily hidden, then show/hide its scratchpad" })
	else
		hl.bind(settings.mod .. " + " .. pad.key, hl.dsp.workspace.toggle_special(pad.id), {
			description = "Toggle " .. pad.id .. " scratchpad",
		})
	end
end

hl.on("workspace.created", function(ws)
	if not ws.is_empty then
		return
	end
	local pad = by_workspace[ws.name]
	if pad and not pad.background_key then
		hl.exec_cmd(pad.command, { workspace = ws.name .. " silent" })
	end
end)

hl.on("workspace.special_active", function(ws, monitor)
	if not ws or not monitor then
		return
	end
	local workspace_name = ws.name
	local pad = workspace_name and by_workspace[workspace_name]
	local monitor_id = monitor.id
	if not pad or not monitor_id then
		return
	end

	-- This event can run inside mapWindow(), before the window has a layout
	-- space. Resizing synchronously then crashes Hyprland 0.57.2. Let mapping
	-- finish, and query current objects in case the pad closed or changed output.
	hl.timer(function()
		local current_monitor = hl.get_monitor(monitor_id)
		local active_workspace = current_monitor and current_monitor.active_special_workspace
		if not active_workspace or active_workspace.name ~= workspace_name then
			return
		end

		local width = current_monitor.size.width / current_monitor.scale
		local height = current_monitor.size.height / current_monitor.scale
		for _, window in ipairs(hl.get_workspace_windows(workspace_name)) do
			if window.mapped and window.floating then
				hl.dispatch(hl.dsp.window.resize({
					window = window,
					x = math.floor(width * pad.width),
					y = math.floor(height * pad.height),
					relative = false,
				}))
				hl.dispatch(hl.dsp.window.move({
					window = window,
					x = math.floor(current_monitor.position.x + width * pad.x),
					y = math.floor(current_monitor.position.y + height * pad.y),
					relative = false,
				}))
			end
		end
	end, { timeout = 1, type = "oneshot" })
end)

-- Special-workspace backdrop blur is global; suppress it while the terminal
-- scratchpad is visible, including grain, then restore both for other scratchpads.
local special_blur_enabled
local function update_special_blur()
	local enabled = true
	for _, monitor in ipairs(hl.get_monitors()) do
		local workspace = monitor.active_special_workspace
		if workspace and workspace.name == "special:terminal" then
			enabled = false
			break
		end
	end
	if enabled ~= special_blur_enabled then
		special_blur_enabled = enabled
		hl.config({ decoration = { blur = { special = enabled, noise = enabled and 0.035 or 0 } } })
	end
end
hl.on("workspace.special_active", update_special_blur)
update_special_blur()
