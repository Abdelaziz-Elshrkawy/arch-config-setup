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

`setup.sh` first asks what to do — install Arch, or run the desktop setup
on the system you are already in (`--install` / `--desktop` flags skip the
prompt; `--dry-run` only prints the long or destructive commands):

- **Desktop setup** (default) first checks the parts it needs (Arch system,
  `Hyprland`/`waybar`/`wofi`/`kitty` binaries, Hyprland + Waybar configs).
  If any are missing it lists them, tells you to install first, and offers
  to jump straight into the installer. When everything is present it runs
  the full desktop setup as before.
- **Full installation** pacstraps a target you partition, format and mount
  yourself (the script never partitions or formats disks). Mount the root
  filesystem at the install directory (default `/mnt`) and, on UEFI, the
  ESP (vfat) at `<mount>/boot`. The installer then, in order:
  1. validates the mount (is a real mountpoint, at least 40G free) and the
     boot mount (`<mount>/boot` mounted and vfat on UEFI), aborting before
     anything is written if a check fails;
  2. asks for the timezone with type-to-search suggestions (type part of a
     name such as `Africa/Ca`, pick a number or a full name), shows the
     default pacstrap package list (`base`, kernel, firmware, `sudo`,
     NetworkManager, detected CPU microcode) and asks for any additional
     packages to add;
  3. asks for hostname, locale, username + password, root password, and
     whether to install GRUB (UEFI vs BIOS is auto-detected from the live
     system; if GRUB is chosen it asks about another OS for os-prober);
  4. shows a summary and asks for confirmation, then executes in order:
     `pacstrap` → `genfstab` (backing up any existing fstab) → chroot
     configuration (timezone + `hwclock`, locale, hostname, root password,
     user creation in the `wheel` group with sudo enabled, NetworkManager
     service) → GRUB install + `grub-mkconfig` (with os-prober enabled when
     requested) → desktop setup automatically inside the new system (its
     first step installs yay via `ensure_yay()` — AUR packages cannot be
     pacstrapped). For
     that last step the repo is copied to `/home/<user>/arch-config-setup`,
     sudo is primed with the user password you entered — passed over stdin
     only, never written to disk or shown in process arguments — and kept
     alive with a background refresh while `bash setup.sh --desktop` runs
     in the chroot.

  Preview a full install without executing anything:

  ```sh
  bash setup.sh --install --dry-run
  ```

  On BIOS systems there is no ESP check; GRUB is installed to the disk
  backing the mounted root filesystem. Declining GRUB skips bootloader
  installation entirely (you configure your own, e.g. systemd-boot).

The desktop installer backs up existing configs to `~/.config-backup-<timestamp>`
before copying files. Review the NVIDIA packages in `setup.sh` and the monitor
layout in [`config/hypr/monitors.lua`](config/hypr/monitors.lua) for your hardware.

The desktop configs are documented in [Hyprland](config/hypr/README.md),
[Kitty](config/kitty/README.md), and [Waybar](config/waybar/README.md).

To sync a local change back to the repo, copy the specific file you changed.
For example, `cp ~/.config/hypr/keybinds.lua config/hypr/`.
