# arch-config-setup

Arch Linux + Hyprland + KDE setup. `setup.sh` installs packages and copies the
configs from `config/` into `~/.config`.

```
config/   → copied to ~/.config  (hypr, wofi, waybar, kitty, swayosd)
bin/      → copied to ~/.local/bin
scripts/  → copied to ~/scripts
```

Run:

```
git clone git@github.com:Abdelaziz-Elshrkawy/arch-config-setup.git
cd arch-config-setup
sh setup.sh
```

Existing configs are backed up to `~/.config-backup-<timestamp>` first.

To update the repo when you change a config on your machine, copy it back:
`cp ~/.config/hypr/keybinds.lua config/hypr/`
