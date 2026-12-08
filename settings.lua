-- Shared commands and modifier used by the configuration modules.
return {
	mod = "SUPER",
	terminal = "kitty",
	file_manager = "thunar",
	menu = "hyprlauncher",
	little_zen = "/usr/bin/python3 " .. os.getenv("HOME") .. "/.config/hypr/scripts/little-zen.py",
}
