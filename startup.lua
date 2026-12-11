-- systemd owns SwayNC, hypridle, SwayOSD, Hyprsunset, volume OSD and key hints.
-- Hyprland owns the applications below, including Hyprpaper and EasyEffects.
hl.on("hyprland.start", function()
	hl.exec_cmd("vicinae server")
	hl.exec_cmd("flatpak run --env=QT_QPA_PLATFORM=wayland org.flameshot.Flameshot")
	hl.exec_cmd("flatpak run com.github.wwmm.easyeffects --service-mode --hide-window")
	hl.exec_cmd("kdeconnectd")
	hl.exec_cmd("hyprpaper")
end)

hl.env("XCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "GoogleDot-Black")
hl.env("HYPRCURSOR_THEME", "GoogleDot-Black")
hl.env("HYPRCURSOR_SIZE", "24")

-- Reloading must not append the same directories repeatedly.
local path, seen = {}, {}
local candidates = (os.getenv("PATH") or "") .. ":" .. os.getenv("HOME") .. "/.cargo/bin:" .. os.getenv("HOME") .. "/.local/bin"
for directory in candidates:gmatch("[^:]+") do
	if not seen[directory] then
		seen[directory] = true
		table.insert(path, directory)
	end
end
hl.env("PATH", table.concat(path, ":"))
