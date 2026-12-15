# Waybar

`config.jsonc` defines the layout, the PipeWire CAVA visualizer, and the audio
controls. `style.css` makes the speaker red when the output is muted and the
microphone red when the input is muted. Each rule matches its widget by name,
so hiding another module does not change the mute colors.

The prayer, memory, and caffeine widgets use `go-pray`, `waybar-memory`, and
`caffeine`. The installer does not provide those commands. Install the
commands separately or remove their modules from `config.jsonc`.
