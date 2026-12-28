-- local mainMod = "SUPER"

hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(
	mainMod .. " + M",
	hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch exit")
)
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))

hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

hl.bind("ALT + SPACE", hl.dsp.exec_cmd("sh -c 'pkill wofi || wofi --show drun'"))
hl.bind("CTRL + ALT + SPACE", hl.dsp.exec_cmd("sh -c 'pkill wofi || wofi --show run'"))
hl.bind("SUPER + V", hl.dsp.exec_cmd("sh -c 'pkill wofi || cliphist list | wofi --dmenu | cliphist decode | wl-copy'"))

for i = 1, 10 do
	local key = i % 10
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("sh -c 'grim -g \"$(slurp)\" - | wl-copy -t image/png'"))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd("sh -c 'grim -g \"$(slurp)\" - | tesseract stdin stdout | wl-copy'"))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("hyprpicker -a"))
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd("~/.local/bin/theme-toggle"))

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

local media_keys = {
	{ key = mainMod .. " + XF86AudioRaiseVolume", cmd = "swayosd-client --input-volume=+5" },
	{ key = mainMod .. " + XF86AudioLowerVolume", cmd = "swayosd-client --input-volume=-5" },
	{ key = "XF86AudioMicMute", cmd = "~/scripts/mic_mute_toggle.sh" },
	{ key = "XF86AudioRaiseVolume", cmd = "swayosd-client --output-volume=+5" },
	{ key = "XF86AudioLowerVolume", cmd = "swayosd-client --output-volume=-5" },
	{ key = "XF86AudioMute", cmd = "swayosd-client --output-volume=mute-toggle" },
	{ key = "XF86MonBrightnessUp", cmd = "swayosd-client --brightness=+5" },
	{ key = "XF86MonBrightnessDown", cmd = "swayosd-client --brightness=-5" },
}

for _, m in ipairs(media_keys) do
	hl.bind(m.key, hl.dsp.exec_cmd(m.cmd), { locked = true, repeating = true })
end

-- hl.bind(
-- 	mainMod .. " + XF86AudioRaiseVolume",
-- 	hl.dsp.exec_cmd("swayosd-client --input-volume=+5"),
-- 	{ locked = true, repeating = true }
-- )
-- hl.bind(
-- 	mainMod .. " + XF86AudioLowerVolume",
-- 	hl.dsp.exec_cmd("swayosd-client --input-volume=-5"),
-- 	{ locked = true, repeating = true }
-- )
--
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86Favorites", hl.dsp.exec_cmd("hyprlock"))
-- hl.bind("F9", hl.dsp.exec_cmd("hyprlock"))
hl.bind(
	mainMod .. " + A",
	hl.dsp.exec_cmd("kitty --execute sudo chkservice", { float = true, size = "1700 900", center = true })
)
