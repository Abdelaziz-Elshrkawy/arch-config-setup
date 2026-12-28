# Waybar configuration

[`config.jsonc`](config.jsonc) holds only global bar settings, the
`modules-left`/`modules-center`/`modules-right` layout, and an `include`
list. Each module is defined in its own file under [`modules/`](modules/)
(one file per module, `pulseaudio.jsonc` covering speaker + microphone and
`system.jsonc` covering `cpu`/`custom/memory`/`temperature`/`group/system`);
change a module in its file, change layout or globals in the main file.
[`style.css`](style.css) sets their colors. The pre-split single file is
kept as `config.jsonc.bak.20261228_170551`.

Both widgets receive the `.sink-muted` and `.source-muted` classes. The
stylesheet matches the speaker's `.sink-muted` and the microphone's
`.source-muted` by instance, so hiding or reordering another widget does not
change which mute state turns each widget red.

`custom/battery` (script: `~/.local/bin/battery-waybar`) replaces the built-in
battery module so the prefixes render inside the same label/card, left to
right: a leaf prefix (Nerd Font U+F06C) while the kernel `charge_types` mode
is `Long_Life` (conservation), an amber spark prefix (U+F0E7, fa-flash bolt)
while the charger is plugged (any mains supply `online=1`, or status
Charging/Full — status alone misses plugged-but-`Not charging`), a blue
flash prefix (U+F0241, md-flash) while the mode is `Fast` (rapid charge),
then the battery icon and capacity. The battery icon alone is green
(`#9ece6a`) when capacity is over 20% and the mode is not `Long_Life`; in
that case the warning class is suppressed. The tooltip shows the charge
mode. The script mirrors the old built-in formats (charging bolt, `full`,
capacity icons, warning/critical classes).

Clicking the battery runs `~/scripts/power.sh`, which pops up a wofi menu
(`Conservation (Long_Life)` / `Fast charge` / `Standard (both off)`, each
marked ON/off from the bracketed token in `charge_types`) and writes the
chosen mode to `/sys/class/power_supply/BAT*/charge_types` via `pkexec`.
The ideapad-laptop driver treats the modes as mutually exclusive: writing
`Fast` turns conservation off (and vice versa), `Standard` turns both off,
so toggling the active mode off returns to `Standard`. Picking the entry
for the already-active mode toggles it off; Esc/cancel writes nothing. The
prefixes refresh within 2s.
