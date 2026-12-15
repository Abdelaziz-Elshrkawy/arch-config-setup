hl.window_rule({
	name = "kitty",
	match = { class = "kitty" },
	opacity = "0.85",
})

hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})

hl.window_rule({
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	no_focus = true,
})

hl.window_rule({
	name = "waypaper",
	match = { class = "waypaper" },
	float = true,
	size = "500 700",
	center = true,
})

hl.window_rule({
	name = "move-hyprland-run",
	match = { class = "hyprland-run" },
	move = "20 monitor_h-120",
	float = true,
})

hl.window_rule({
	name = "blueman-manager",
	match = { class = "blueman-manager" },
	float = true,
	size = "500 700",
})

hl.window_rule({
	name = "opencode",
	match = { class = "ai.opencode.desktop" },
	opacity = 0.9,
})

hl.window_rule({
	name = "vscode",
	match = { class = "code|com.microsoft.VSCode" },
	opacity = 0.8,
})

hl.window_rule({
	name = "t-3_code",
	match = { class = "com.t3tools.T3Code" },
	opacity = 0.9,
})
