# arch-config-setup

Arch Linux desktop setup for Hyprland and KDE. `setup.sh` installs packages
(including the JetBrains Mono Nerd Font and Oreo cursors the configs use),
enables services, and copies desktop configs and helper scripts into your
home directory.

```
config/   → copied to ~/.config  (hypr, wofi, waybar, kitty, swayosd)
bin/      → copied to ~/.local/bin
scripts/  → copied to ~/scripts
```

On Arch Linux, run the installer with Bash:

```sh
git clone https://github.com/Abdelaziz-Elshrkawy/arch-config-setup.git
cd arch-config-setup
bash setup.sh
```

The installer backs up existing configs to `~/.config-backup-<timestamp>`
before copying files. Review the NVIDIA packages in `setup.sh` and the monitor
layout in [`config/hypr/monitors.lua`](config/hypr/monitors.lua) for your hardware.

The desktop configs are documented in [Hyprland](config/hypr/README.md),
[Kitty](config/kitty/README.md), and [Waybar](config/waybar/README.md).

To sync a local change back to the repo, copy the specific file you changed.
For example, `cp ~/.config/hypr/keybinds.lua config/hypr/`.
