-- Long-running services managed by systemd: hypridle, hyprpaper, SwayOSD, Hyprsunset.
-- Preserve the existing session startup commands here.
hl.on("hyprland.start", function()
	hl.exec_cmd("vicinae server")
	hl.exec_cmd("flatpak run --env=QT_QPA_PLATFORM=wayland org.flameshot.Flameshot")
	hl.exec_cmd("swaync")
	hl.exec_cmd("flatpak run com.github.wwmm.easyeffects --service-mode --hide-window")
	hl.exec_cmd("kdeconnectd")
	hl.exec_cmd("hyprpaper")
end)

hl.env("XCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "GoogleDot-Black")
hl.env("HYPRCURSOR_THEME", "GoogleDot-Black")
hl.env("HYPRCURSOR_SIZE", "24")

hl.env("PATH", os.getenv("PATH") .. ":" .. os.getenv("HOME") .. "/.cargo/bin:" .. os.getenv("HOME") .. "/.local/bin")
