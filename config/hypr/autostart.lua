hl.on("hyprland.start", function()
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	hl.exec_cmd("waybar")
	hl.exec_cmd("waypaper --restore")
	hl.exec_cmd("swayosd-server")
	hl.exec_cmd("swaync")
	hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")

	-- cursor
	hl.exec_cmd("hyprctl setcursor oreo-black-cursors 24")
	hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme 'oreo-black-cursors'")
	hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size 24")
end)
