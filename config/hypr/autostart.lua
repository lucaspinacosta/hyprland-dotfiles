-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
-- hl.on("hyprland.start", function ()
--   hl.exec_cmd(terminal)
--   hl.exec_cmd("nm-applet")
--   hl.exec_cmd("waybar & hyprpaper & firefox")
-- end)

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
	-- Wallpaper
	hl.exec_cmd("hyprpaper")

	-- Top bar
	hl.exec_cmd("waybar")

	-- Notifications
	hl.exec_cmd("dunst")

	-- NetworkManager tray icon
	hl.exec_cmd("nm-applet --indicator")

	-- Bluetooth controls in the Waybar tray
	hl.exec_cmd("blueman-applet")

	-- Lock after 15 minutes idle and suspend after 20 minutes.
	hl.exec_cmd("hypridle")

	-- Lower the internal panel's refresh rate and brightness on battery.
	hl.exec_cmd("__HOME__/.config/hypr/power-display-profile.sh")

	-- KDE authentication dialogs
	hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")

	-- QuickShell Desktop--
	hl.exec_cmd("quickshell -p __HOME__/.config/quickshell/ikaros")
end)
