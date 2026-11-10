hl.config({
	general = {
		gaps_in = 2,
		gaps_out = 5,
		border_size = 1,
		col = {
			-- Gradients must be defined as a table structure in Lua
			active_border = {
				colors = { "rgba(888888ff)", "rgba(444444ff)" },
				angle = 45,
			},
			inactive_border = "rgba(595959aa)",
		},
		resize_on_border = false,
		allow_tearing = false,
		layout = "dwindle",
	},

	decoration = {
		rounding = 5,
		rounding_power = 5.0,
		shadow = {
			enabled = true,
			range = 4,
			render_power = 3,
			color = "rgba(1a1a1aee)",
		},
		blur = {
			enabled = true,
			size = 3,
			passes = 1,
			vibrancy = 0.1696,
		},
		wobble = {
			enabled = true,
		},
	},

	animations = {
		enabled = true,
	},

	dwindle = {
		preserve_split = true,
	},

	master = {
		new_status = "master",
	},

	scrolling = {
		fullscreen_on_one_column = true,
	},

	misc = {
		force_default_wallpaper = -1,
		disable_hyprland_logo = false,
	},

	input = {
		kb_layout = "us,eg",
		kb_options = "grp:win_space_toggle",
		follow_mouse = 1,
		sensitivity = 0.8,
		touchpad = {
			natural_scroll = true,
		},
	},
})
