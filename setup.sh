#!/bin/bash
set -e

# ============================================================
#  Full Arch + Hyprland + KDE Setup Script
#  Run: sh setup.sh
# ============================================================

BOLD='\033[1m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
RED='\033[0;31m'
RESET='\033[0m'

info()  { echo -e "${CYAN}[*]${RESET} $1"; }
ok()    { echo -e "${GREEN}[✓]${RESET} $1"; }
err()   { echo -e "${RED}[✗]${RESET} $1"; }

backup_dir="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
config_dir="$HOME/.config"

# ============================================================
#  0. ENSURE YAY (AUR helper)
# ============================================================
ensure_yay() {
    if command -v yay &>/dev/null; then
        ok "yay found: $(command -v yay)"
        return
    fi

    info "yay not found. Installing yay..."

    # Refresh keyring + mirrors first (fresh install may have stale keys)
    sudo pacman -Syy --noconfirm
    sudo pacman -S --needed --noconfirm archlinux-keyring
    sudo pacman -S --needed --noconfirm git base-devel

    local tmpdir
    tmpdir=$(mktemp -d)
    git clone https://aur.archlinux.org/yay.git "$tmpdir/yay"
    (cd "$tmpdir/yay" && makepkg -si --noconfirm)
    rm -rf "$tmpdir"

    if command -v yay &>/dev/null; then
        ok "yay installed: $(command -v yay)"
    else
        err "yay installation failed"
        exit 1
    fi
}

# ============================================================
#  1. PACKAGES
# ============================================================
install_packages() {
    info "Installing packages..."

    # ── NVIDIA drivers ──────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        nvidia nvidia-utils lib32-nvidia-utils \
        linux-firmware-nvidia egl-wayland libvdpau opencl-nvidia

    # ── Base system ─────────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        base base-devel linux linux-firmware linux-headers \
        git nano vim nano-syntax-highlighting \
        archlinux-keyring sbctl

    # ── Bootloader ──────────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        grub efibootmgr os-prober

    # ── Hyprland + Wayland ──────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        hyprland hyprlock hypridle hyprpaper hyprpicker \
        hyprcursor hyprgraphics hyprlang hyprutils \
        hyprwayland-scanner hyprwire hyprtoolkit hyprlauncher \
        xdg-desktop-portal xdg-desktop-portal-hyprland \
        xdg-desktop-portal-gtk xdg-desktop-portal-kde \
        grim slurp wl-clipboard cliphist wlogout

    # ── Bar / Launcher / OSD ────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        waybar wofi swaync swayosd nwg-look waypaper

    # ── Terminal / Shell ────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        kitty zsh zoxide fzf ripgrep eza bat fastfetch btop

    # ── File managers ───────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        nemo dolphin nautilus ark file-roller

    # ── Audio ───────────────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        pipewire pipewire-pulse wireplumber pipewire-audio \
        pavucontrol alsa-firmware alsa-utils sof-firmware \
        easyeffects playerctl brightnessctl

    # ── Bluetooth ───────────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        blueman bluez bluez-libs

    # ── Networking ──────────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        networkmanager network-manager-applet kdeconnect

    # ── OCR ─────────────────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        tesseract tesseract-data-eng tesseract-data-osd

    # ── Media ───────────────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        mpv yt-dlp

    # ── Fonts ───────────────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        noto-fonts noto-fonts-emoji ttf-hack ttf-liberation

    # ── Archives ────────────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        unzip unrar p7zip

    # ── Build tools ─────────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        cmake pkgconf polkit-gnome polkit-kde-agent

    # ── Qt / KDE theming ────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        qt5-base qt5-svg qt5ct qt5-declarative \
        qt5-graphicaleffects qt5-quickcontrols qt5-quickcontrols2 \
        qt6-base qt6-svg qt6ct qt6-declarative qt6-wayland \
        kvantum papirus-icon-theme gtk3 gtk4

    # ── Plasma / KDE ────────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        sddm sddm-kcm plasma-desktop plasma-workspace kwin \
        kscreenlocker kdeplasma-addons plasma5-integration \
        konsole kate dolphin systemsettings kde-cli-tools

    # ── Misc ────────────────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        ntfs-3g dpkg reflector wev socat htmlq

    # ── AUR packages (via yay) ──────────────────────────────
    info "Installing AUR packages..."
    yay -S --needed --noconfirm \
        sweet-theme-git \
        google-chrome \
        visual-studio-code-bin \
        microsoft-edge-stable-bin \
        mpvpaper \
        wlogout \
        wttrbar \
        grub-customizer \
        logo-ls \
        xfce-polkit \
        rar

    ok "Packages installed"
}

# ============================================================
#  2. BACKUP EXISTING CONFIGS
# ============================================================
backup_configs() {
    info "Backing up existing configs to $backup_dir ..."

    local dirs=(
        hypr wofi waybar kitty swaync swayosd
        qt5ct qt6ct kvantum
        gtk-3.0 gtk-4.0
        sddm
        zsh
    )

    mkdir -p "$backup_dir"

    for d in "${dirs[@]}"; do
        if [ -d "$config_dir/$d" ]; then
            cp -r "$config_dir/$d" "$backup_dir/$d" 2>/dev/null || true
        fi
    done

    # Backup individual files
    [ -f "$config_dir/.zshrc" ] && cp "$config_dir/.zshrc" "$backup_dir/.zshrc" 2>/dev/null || true

    ok "Backup saved to $backup_dir"
}

# ============================================================
#  3. CREATE CONFIG DIRECTORIES
# ============================================================
create_dirs() {
    info "Creating config directories..."

    local dirs=(
        hypr wofi waybar kitty swaync swayosd
        qt5ct qt6ct kvantum
        gtk-3.0 gtk-4.0
    )

    for d in "${dirs[@]}"; do
        mkdir -p "$config_dir/$d"
    done

    ok "Directories created"
}

# ============================================================
#  4. WRITE CONFIG FILES
# ============================================================
write_configs() {

    # --- Hyprland Lua Config ---
    info "Writing hyprland.lua..."
    cat > "$config_dir/hypr/hyprland.lua" << 'HYPRCONF'
terminal = "kitty"
fileManager = "dolphin"
menu = "hyprlauncher"

hl.monitor({
	output = "eDP-1",
	mode = "1920x1080@120.0",
	position = "0x0",
	scale = 1,
})

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

hl.config({
	general = {
		gaps_in = 5,
		gaps_out = 5,
		border_size = 1,
		col = {
			active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
			inactive_border = "rgba(595959aa)",
		},
		resize_on_border = false,
		allow_tearing = false,
		layout = "dwindle",
	},

	decoration = {
		rounding = 5,
		rounding_power = 5,
		shadow = {
			enabled = true,
			range = 4,
			render_power = 3,
			color = 0xee1a1a1a,
		},
		blur = {
			enabled = true,
			size = 3,
			passes = 1,
			vibrancy = 0.1696,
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
		sensitivity = 0,
		touchpad = {
			natural_scroll = true,
		},
	},
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})

hl.device({
	name = "epic-mouse-v1",
	sensitivity = -0.5,
})

require("animations")
require("rules")
require("keybinds")
require("autostart")
HYPRCONF

    # --- Animations ---
    info "Writing animations.lua..."
    cat > "$config_dir/hypr/animations.lua" << 'HYPRANIM'
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
hl.curve("easy", { type = "spring", mass = 1, stiffness = 71.2633, dampening = 15.8273644 })

local anims = {
	{ leaf = "global",        enabled = true, speed = 10,   bezier = "default" },
	{ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" },
	{ leaf = "windows",       enabled = true, speed = 4.79, spring = "easy" },
	{ leaf = "windowsIn",     enabled = true, speed = 4.1,  spring = "easy", style = "popin 87%" },
	{ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" },
	{ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" },
	{ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" },
	{ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" },
	{ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" },
	{ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" },
	{ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear", style = "fade" },
	{ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" },
	{ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" },
	{ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" },
	{ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" },
	{ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" },
	{ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" },
}

for _, a in ipairs(anims) do
	hl.animation(a)
end
HYPRANIM

    # --- Rules ---
    info "Writing rules.lua..."
    cat > "$config_dir/hypr/rules.lua" << 'HYPRRULES'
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
HYPRRULES

    # --- Keybinds ---
    info "Writing keybinds.lua..."
    cat > "$config_dir/hypr/keybinds.lua" << 'HYPRKEYS'
local mainMod = "SUPER"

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
hl.bind(
	mainMod .. " + SHIFT + S",
	hl.dsp.exec_cmd("sh -c 'grim -g \"$(slurp)\" - | wl-copy -t image/png'")
)
hl.bind(
	mainMod .. " + SHIFT + T",
	hl.dsp.exec_cmd("sh -c 'grim -g \"$(slurp)\" - | tesseract stdin stdout | wl-copy'")
)
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("hyprpicker -a"))

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

local media_keys = {
	{ key = "XF86AudioRaiseVolume", cmd = "swayosd-client --output-volume=+5" },
	{ key = "XF86AudioLowerVolume", cmd = "swayosd-client --output-volume=-5" },
	{ key = "XF86AudioMute", cmd = "swayosd-client --output-volume=mute-toggle" },
	{ key = "XF86AudioMicMute", cmd = "swayosd-client --input-volume=mute-toggle" },
	{ key = "XF86MonBrightnessUp", cmd = "swayosd-client --brightness=+5" },
	{ key = "XF86MonBrightnessDown", cmd = "swayosd-client --brightness=-5" },
}

for _, m in ipairs(media_keys) do
	hl.bind(m.key, hl.dsp.exec_cmd(m.cmd), { locked = true, repeating = true })
end

hl.bind(
	mainMod .. " + XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("swayosd-client --input-volume=+5"),
	{ locked = true, repeating = true }
)
hl.bind(
	mainMod .. " + XF86AudioLowerVolume",
	hl.dsp.exec_cmd("swayosd-client --input-volume=-5"),
	{ locked = true, repeating = true }
)

hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86Favorites", hl.dsp.exec_cmd("hyprlock"))
HYPRKEYS

    # --- Autostart ---
    info "Writing autostart.lua..."
    cat > "$config_dir/hypr/autostart.lua" << 'HYPRSTART'
hl.on("hyprland.start", function()
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	hl.exec_cmd("waybar")
	hl.exec_cmd("waypaper --restore")
	hl.exec_cmd("swayosd-server")
	hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
end)
HYPRSTART

    # --- Hyprlock ---
    info "Writing hyprlock.conf..."
    cat > "$config_dir/hypr/hyprlock.conf" << 'HYPRLOCK'
background {
    monitor =
    path = screenshot
    blur_passes = 3
    blur_size = 8
    noise = 0.02
    contrast = 0.9
    brightness = 0.8
    vibrancy = 0.2
    vibrancy_darkness = 0.5
}

label {
    monitor =
    text = cmd[update:1000] echo "$(date +"%I:%M:%S %p")"
    color = rgba(ffffffee)
    font_size = 96
    font_family = JetBrains Mono
    position = 0, 120
    halign = center
    valign = center
    shadow_passes = 3
    shadow_size = 8
}

label {
    monitor =
    text = cmd[update:1000] echo "$(date +"%A, %B %d, %Y")"
    color = rgba(ffffffaa)
    font_size = 24
    font_family = JetBrains Mono
    position = 0, 40
    halign = center
    valign = center
}

label {
    monitor =
    text = $USER
    color = rgba(ffffffcc)
    font_size = 18
    font_family = JetBrains Mono
    position = 0, -80
    halign = center
    valign = center
}

input-field {
    monitor =
    size = 300, 50
    outline_thickness = 2
    dots_size = 0.33
    dots_spacing = 0.15
    dots_center = true
    dots_rounding = -1
    outer_color = rgba(ffffff55)
    inner_color = rgba(ffffff11)
    font_color = rgba(ffffffee)
    fade_on_empty = false
    placeholder_text = <span foreground="##ffffffaa">Password...</span>
    hide_input = false
    rounding = -1
    check_color = rgba(204, 136, 34, 0.8)
    fail_color = rgba(204, 34, 34, 0.8)
    fail_text = <b>$ATTEMPTS</b> failed attempt(s)
    fail_transition = 300
    capslock_color = rgba(136, 204, 34, 0.8)
    numlock_color = rgba(34, 136, 204, 0.8)
    bothlock_color = rgba(136, 136, 34, 0.8)
    invert_numlock = false
    swap_fallback = false
    position = 0, -20
    halign = center
    valign = center
}
HYPRLOCK

    # --- Wofi ---
    info "Writing wofi config..."
    cat > "$config_dir/wofi/config" << 'WOFICONFIG'
allow_images=true
width=420
show=drun
prompt=Search
height=400
always_parse_args=true
show_all=true
term=kitty
hide_scroll=true
print_command=true
insensitive=true
columns=1
WOFICONFIG

    cat > "$config_dir/wofi/style.css" << 'WOFISTYLE'
window {
margin: 0px;
border: 1px solid rgba(189, 147, 249, 0.5);
background-color: rgba(40, 42, 54, 0.85);
border-radius: 12px;
}

#input {
margin: 5px;
border: none;
color: #f8f8f2;
background-color: rgba(68, 71, 90, 0.8);
border-radius: 8px;
}

#inner-box {
margin: 5px;
border: none;
background-color: #282a36;
}

#outer-box {
margin: 5px;
border: none;
background-color: #282a36;
}

#scroll {
margin: 0px;
border: none;
}

#text {
margin: 5px;
border: none;
color: #f8f8f2;
}

#entry.activatable #text {
color: #282a36;
}

#entry > * {
color: #f8f8f2;
}

#entry:selected {
background-color: rgba(68, 71, 90, 0.7);
border-radius: 8px;
}

#entry:selected #text {
font-weight: bold;
}

#entry #icon {
margin: 0px 5px;
}

#entry:selected #icon {
color: #f8f8f2;
}
WOFISTYLE

    # --- Kitty ---
    info "Writing kitty.conf..."
    cat > "$config_dir/kitty/kitty.conf" << 'KITTYCONF'
background_opacity         0.8
dynamic_background_opacity yes
KITTYCONF

    # --- Waybar ---
    info "Writing waybar config..."
    cat > "$config_dir/waybar/config" << 'WAYBARCONF'
{
  "layer": "bottom",
  "position": "top",
  "height": 40,
  "spacing": 2,
  "exclusive": true,
  "gtk-layer-shell": true,
  "passthrough": false,
  "fixed-center": true,
  "modules-left": [
    "custom/weather",
    "cpu",
    "memory"
  ],
  "modules-center": [
    "hyprland/workspaces"
  ],
  "modules-right": [
    "network",
    "battery",
    "pulseaudio",
    "clock",
    "clock#simpleclock",
    "tray",
    "custom/notification",
    "custom/power"
  ],
  "hyprland/workspaces": {
    "format": "{id}",
    "all-outputs": false,
    "disable-scroll": false,
    "active-only": false,
    "on-click-right": "toggle-floating"
  },
  "hyprland/window": {
    "format": "{title}"
  },
  "tray": {
    "show-passive-items": true,
    "spacing": 10
  },
  "clock#simpleclock": {
    "tooltip": false,
    "format": " {:%I:%M:%S %p}",
    "interval": 1
  },
  "clock": {
    "format": " {:L%a  %d  %b}",
    "calendar": {
      "format": {
        "days": "<span weight='normal'>{}</span>",
        "months": "<span color='#cdd6f4'><b>{}</b></span>",
        "today": "<span color='#f38ba8' weight='700'><u>{}</u></span>",
        "weekdays": "<span color='#f9e2af'><b>{}</b></span>",
        "weeks": "<span color='#a6e3a1'><b>W{}</b></span>"
      },
      "mode": "month",
      "mode-mon-col": 1,
      "on-scroll": 1
    },
    "tooltip-format": "<span color='#cdd6f4' font='Lexend 16'><tt><small>{calendar}</small></tt></span>"
  },
  "cpu": {
    "format": " {usage}%",
    "tooltip": true,
    "interval": 1
  },
  "memory": {
    "format": " {used:0.1f} Gb"
  },
  "pulseaudio": {
    "format": "{icon}  {volume}%",
    "format-muted": "    muted",
    "format-icons": {
      "headphone": "",
      "default": [
        " ",
        " ",
        " "
      ]
    },
    "on-click": "pavucontrol"
  },
  "custom/power": {
    "tooltip": false,
    "on-click": "wlogout -p layer-shell &",
    "format": "⏻"
  },
  "custom/notification": {
    "escape": true,
    "exec": "swaync-client -swb",
    "exec-if": "which swaync-client",
    "format": "{icon}",
    "format-icons": {
      "none": "󰅺",
      "notification": "󰡟"
    },
    "on-click": "sleep 0.1 && swaync-client -t -sw",
    "return-type": "json",
    "tooltip": false
  },
  "network": {
    "interval": 5,
    "format-wifi": "  {essid} ({signalStrength}%)",
    "format-ethernet": "  {ipaddr}",
    "format-disconnected": "  Disconnected",
    "tooltip-format": "{ifname}\nIP: {ipaddr}\nSpeed: {bandwidthUpBits}↑ / {bandwidthDownBits}↓",
    "on-click": "kitty --exec nmtui"
  },
  "custom/weather": {
    "format": " {}°C ",
    "tooltip": true,
    "interval": 3600,
    "exec": "wttrbar --location=cairo --main-indicator=temp_C",
    "return-type": "json"
  },
  "battery": {
    "format": "{capacity}% {icon}",
    "interval": 5,
    "format-charging": "{capacity}% \udb80\udc84",
    "format-discharging": "{capacity}% {icon}",
    "format-icons": [
      "\udb80\udc7a",
      "\udb80\udc7b",
      "\udb80\udc7c",
      "\udb80\udc7d",
      "\udb80\udc7e",
      "\udb80\udc7f",
      "\udb80\udc80",
      "\udb80\udc81",
      "\udb80\udc82",
      "\udb80\udc79"
    ]
  }
}
WAYBARCONF

    cat > "$config_dir/waybar/style.css" << 'WAYBARSTYLE'
* {
  min-height: 0;
  min-width: 0;
  font-family: Lexend, "JetBrainsMono NFP";
  font-size: 16px;
  font-weight: 600;
}

window#waybar {
  transition-property: background-color;
  transition-duration: 0.5s;
  background-color: rgba(39, 39, 38, 0);
}

#workspaces button {
  padding: 0.2rem 0.6rem;
  border-radius: 25px;
  background-color: #1e1e2e;
  color: #cdd6f4;
}

#workspaces button:hover {
  color: #1e1e2e;
  background-color: #cdd6f4;
}

#workspaces button.active {
  background-color: #1e1e2e;
  color: #3980f3;
  background-color: rgb(82, 82, 82);
}

#workspaces button.urgent {
  background-color: #1e1e2e;
  color: #f38ba8;
}

#clock,
#pulseaudio,
#custom-logo,
#custom-power,
#custom-spotify,
#custom-notification,
#cpu,
#tray,
#memory,
#window,
#mpris,
#custom-weather,
#battery,
#network {
  padding: 0.1rem 0.6rem;
  margin: 0.2rem 0.25rem;
  border-radius: 6px;
  background-color: #1e1e2e;
}

#mpris.playing {
  color: #a6e3a1;
}

#mpris.paused {
  color: #9399b2;
}

#custom-sep {
  padding: 0px;
  color: #585b70;
}

window#waybar.empty #window {
  background-color: transparent;
}

#cpu {
  color: #94e2d5;
}

#memory {
  color: #cba6f7;
}

#clock {
  color: #74c7ec;
}

#clock.simpleclock {
  color: #89b4fa;
}

#window {
  color: #cdd6f4;
}

#pulseaudio {
  color: #b4befe;
}

#pulseaudio.muted {
  color: #a6adc8;
}

#custom-logo {
  color: #89b4fa;
}

#custom-power {
  color: #f38ba8;
}

#network {
  color: #a6e3a1;
}

#network.disconnected {
  color: #f38ba8;
}

#battery {
  color: #f9e2af;
}

#battery.charging {
  color: #a6e3a1;
}

#battery.full {
  color: #a6e3a1;
}

#battery.low {
  color: #f38ba8;
}

tooltip {
  background-color: #181825;
  border: 2px solid #89b4fa;
}
WAYBARSTYLE

    # --- SwayOSD ---
    info "Writing swayosd config..."
    cat > "$config_dir/swayosd/config.json" << 'SWAYOSD'
{
  "min_volume": 0,
  "max_volume": 100,
  "volume_step": 5,
  "brightness_step": 5,
  "max_brightness": 100
}
SWAYOSD

    ok "All config files written"
}

# ============================================================
#  5. ENABLE SERVICES
# ============================================================
enable_services() {
    info "Enabling services..."

    sudo systemctl enable --now NetworkManager 2>/dev/null || true
    sudo systemctl enable --now bluetooth 2>/dev/null || true
    sudo systemctl enable --now sddm 2>/dev/null || true

    ok "Services enabled"
}

# ============================================================
#  6. DARK MODE + QT THEMING
# ============================================================
configure_theming() {
    info "Configuring dark mode and Qt theming..."

    # GTK dark mode
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark' 2>/dev/null || true

    # Qt theming env var
    if ! grep -q 'QT_QPA_PLATFORMTHEME' "$HOME/.zshrc" 2>/dev/null; then
        echo 'export QT_QPA_PLATFORMTHEME=qt6ct' >> "$HOME/.zshrc"
    fi

    ok "Dark mode and Qt theming configured"
}

# ============================================================
#  MAIN
# ============================================================
main() {
    echo -e "${BOLD}${CYAN}"
    echo "╔══════════════════════════════════════╗"
    echo "║   Arch + Hyprland + KDE Setup       ║"
    echo "╚══════════════════════════════════════╝"
    echo -e "${RESET}"

    ensure_yay
    install_packages
    backup_configs
    create_dirs
    write_configs
    enable_services
    configure_theming

    echo ""
    echo -e "${GREEN}${BOLD}Done!${RESET} Reboot or run: Hyprland"
}

main "$@"
