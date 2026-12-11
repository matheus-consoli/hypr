-- Shared commands and defaults used by the configuration modules.
local home = os.getenv("HOME")
return {
	mod = "SUPER",
	terminal = "kitty",
	file_manager = "thunar",
	launcher = "vicinae toggle",
	lock = "loginctl lock-session",
	microphone_mute = "/usr/bin/python3 " .. home .. "/.config/hypr/scripts/microphone-mute.py",
	little_zen = "/usr/bin/python3 " .. home .. "/.config/hypr/scripts/little-zen.py",
	master_ratio = 0.50,
	resize_step = 40,
}
