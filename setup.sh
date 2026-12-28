#!/bin/bash
set -e

# ============================================================
#  Full Arch + Hyprland + KDE Setup Script
#  Run: bash setup.sh
#  Configs live in ./config and are copied to ~/.config
# ============================================================

BOLD='\033[1m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
RED='\033[0;31m'
RESET='\033[0m'

info()  { echo -e "${CYAN}[*]${RESET} $1"; }
ok()    { echo -e "${GREEN}[✓]${RESET} $1"; }
err()   { echo -e "${RED}[✗]${RESET} $1"; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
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

    # ── NVIDIA drivers (open kernel modules) ────────────────
    sudo pacman -S --needed --noconfirm \
        nvidia-open nvidia-settings nvidia-utils \
        linux-firmware-nvidia egl-wayland libvdpau opencl-nvidia

    # ── Base system ─────────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        base base-devel linux linux-firmware linux-headers \
        git nano vim nano-syntax-highlighting neovim \
        archlinux-keyring sbctl

    # ── Bootloader ──────────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        grub efibootmgr os-prober

    # ── Hyprland + Wayland ──────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        hyprland hyprlock hypridle hyprpaper hyprpicker \
        hyprcursor hyprgraphics hyprlang hyprutils \
        hyprwayland-scanner hyprlauncher \
        xdg-desktop-portal xdg-desktop-portal-hyprland \
        xdg-desktop-portal-gtk xdg-desktop-portal-kde \
        grim slurp wl-clipboard cliphist wlogout

    # ── Bar / Launcher / OSD ────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        wofi swaync swayosd nwg-look waypaper \
        cava jq

    # ── Terminal / Shell ────────────────────────────────────
    sudo pacman -S --needed --noconfirm \
        kitty zsh zoxide fzf ripgrep eza bat fastfetch btop chkservice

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
        noto-fonts noto-fonts-emoji ttf-hack ttf-liberation ttf-roboto \
        ttf-jetbrains-mono-nerd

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
        waybar-git \
        wttrbar \
        grub-customizer \
        logo-ls \
        xfce-polkit \
        go-pray-bin \
        oreo-cursors-git \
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

    # Backup shell config
    [ -f "$HOME/.zshrc" ] && cp "$HOME/.zshrc" "$backup_dir/.zshrc" || true

    ok "Backup saved to $backup_dir"
}

# ============================================================
#  3. COPY CONFIGS FROM REPO
# ============================================================
copy_configs() {
    info "Copying configs from $SCRIPT_DIR/config to $config_dir ..."

    if [ ! -d "$SCRIPT_DIR/config" ]; then
        err "config/ directory not found next to setup.sh — run the script from inside the repo"
        exit 1
    fi

    # Desktop app configs (hypr, wofi, waybar, kitty, swayosd, ...)
    cp -r "$SCRIPT_DIR/config/." "$config_dir/"

    # Helper scripts referenced by the Hyprland keybinds
    if [ -d "$SCRIPT_DIR/bin" ]; then
        mkdir -p "$HOME/.local/bin"
        cp "$SCRIPT_DIR/bin/"* "$HOME/.local/bin/"
        chmod +x "$HOME/.local/bin/"* 2>/dev/null || true
    fi
    if [ -d "$SCRIPT_DIR/scripts" ]; then
        mkdir -p "$HOME/scripts"
        cp "$SCRIPT_DIR/scripts/"* "$HOME/scripts/"
        chmod +x "$HOME/scripts/"* 2>/dev/null || true
    fi

    ok "Configs copied"
}

# ============================================================
#  4. ENABLE SERVICES
# ============================================================
enable_services() {
    info "Enabling services..."

    sudo systemctl enable --now NetworkManager 2>/dev/null || true
    sudo systemctl enable --now bluetooth 2>/dev/null || true
    sudo systemctl enable --now sddm 2>/dev/null || true
    sudo systemctl enable --now swayosd-libinput-backend 2>/dev/null || true

    ok "Services enabled"
}

# ============================================================
#  5. DARK MODE + QT THEMING
# ============================================================
configure_theming() {
    info "Configuring dark mode and Qt theming..."

    # GTK dark mode
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark' 2>/dev/null || true

    # Qt theming env var
    if ! grep -q 'QT_QPA_PLATFORMTHEME' "$HOME/.zshrc" 2>/dev/null; then
        echo 'export QT_QPA_PLATFORMTHEME=kde' >> "$HOME/.zshrc"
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
    copy_configs
    enable_services
    configure_theming

    echo ""
    echo -e "${GREEN}${BOLD}Done!${RESET} Reboot or run: Hyprland"
}

main "$@"
