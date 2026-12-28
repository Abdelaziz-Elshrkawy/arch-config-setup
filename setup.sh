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
#  ARCH INSTALLER (pacstrap into a manually prepared target)
#  Partition, format and mount root + ESP yourself first (e.g. from
#  the Arch live ISO), then choose Install here. This script never
#  partitions or formats disks. It collects all answers first, then
#  executes in order: pacstrap -> fstab -> chroot config (timezone,
#  locale, hostname, passwords, user, sudo, services) -> bootloader
#  -> desktop setup inside the new system.
#  --dry-run (or SETUP_DRY_RUN=1) prints long/destructive commands
#  instead of executing them and downgrades mount checks to warnings.
# ============================================================
DRY_RUN="${SETUP_DRY_RUN:-0}"
MOUNT=""; TZ_NAME=""; HOST_NAME="arch"; LOCALE_NAME="en_US.UTF-8"
TARGET_USER=""; USERPASS=""; ROOTPASS=""
USE_GRUB=1; USE_OSPROBER=0; IS_EFI=0
PKGS=()

run_cmd() {
    if [ "$DRY_RUN" = 1 ]; then
        printf '[dry-run]'; printf ' %q' "$@"; printf '\n'
    else
        "$@"
    fi
}

run_chroot() {
    if [ "$DRY_RUN" = 1 ]; then
        printf '[dry-run] arch-chroot %q' "$MOUNT"; printf ' %q' "$@"; printf '\n'
    else
        arch-chroot "$MOUNT" "$@"
    fi
}

set_password() { # $1 = user (root or TARGET_USER), $2 = password (stdin only)
    if [ "$DRY_RUN" = 1 ]; then
        printf '[dry-run] arch-chroot %q chpasswd < "%s:<stdin>"\n' "$MOUNT" "$1"
    else
        printf '%s:%s\n' "$1" "$2" | arch-chroot "$MOUNT" chpasswd
    fi
}

valid_pkg_name() { [[ $1 =~ ^[A-Za-z0-9@._+\-]+$ ]]; }
valid_user_name() { [[ $1 =~ ^[a-z_][a-z0-9_-]*$ ]]; }

dedupe_pkgs() {
    local -A seen=()
    local -a dedup=()
    local p
    for p in "${PKGS[@]}"; do
        if [ -z "${seen[$p]:-}" ]; then seen[$p]=1; dedup+=("$p"); fi
    done
    PKGS=("${dedup[@]}")
}

prompt_password() { # $1 = label, $2 = global variable to set
    local label=$1 var=$2 p1="" p2=""
    while true; do
        IFS= read -r -s -p "$label: " p1 || true
        echo
        if [ -z "$p1" ]; then err "Empty password (or no input)"; exit 1; fi
        IFS= read -r -s -p "Confirm $label: " p2 || true
        echo
        if [ "$p1" = "$p2" ]; then break; fi
        err "Passwords do not match, try again"
    done
    printf -v "$var" '%s' "$p1"
}

prompt_timezone() {
    local input="" pick="" zone="" i
    local matches=()
    while true; do
        IFS= read -r -p "Timezone (start typing to search, e.g. Africa/Ca): " input || true
        if [ -z "$input" ]; then
            zone=$(readlink -f /etc/localtime 2>/dev/null | sed 's|.*/zoneinfo/||')
            if [ -z "$zone" ]; then zone=UTC; fi
            echo "Using detected timezone: $zone"
            TZ_NAME=$zone
            return 0
        fi
        if ! [[ $input =~ ^[A-Za-z0-9/_+.-]+$ ]]; then
            err "Invalid characters in timezone"; continue
        fi
        if [ -f "/usr/share/zoneinfo/$input" ]; then
            TZ_NAME=$input; return 0
        fi
        matches=()
        mapfile -t matches < <(compgen -G "/usr/share/zoneinfo/${input}*" 2>/dev/null \
            | sed 's|^/usr/share/zoneinfo/||' | sort)
        if [ "${#matches[@]}" -eq 0 ]; then
            mapfile -t matches < <(find /usr/share/zoneinfo -type f -printf '%P\n' 2>/dev/null \
                | grep -F -- "$input" | sort | head -n 20)
        fi
        if [ "${#matches[@]}" -eq 0 ]; then
            err "No timezone matches '$input'"; continue
        fi
        echo "Matches:"
        for i in "${!matches[@]}"; do
            printf '  %2d) %s\n' $((i + 1)) "${matches[$i]}"
        done
        IFS= read -r -p "Pick a number (or type a full name): " pick || true
        if [[ $pick =~ ^[0-9]+$ ]] && [ "$pick" -ge 1 ] && [ "$pick" -le "${#matches[@]}" ]; then
            TZ_NAME=${matches[$((pick - 1))]}; return 0
        fi
        if [ -f "/usr/share/zoneinfo/$pick" ]; then
            TZ_NAME=$pick; return 0
        fi
        err "Invalid choice, try again"
    done
}

check_mount_and_boot() {
    local input="" avail="" fstype=""
    IFS= read -r -p "Installation mount DIR (default /mnt): " input || true
    MOUNT=${input:-/mnt}
    MOUNT=${MOUNT%/}
    if [ -z "$MOUNT" ]; then MOUNT=/; fi
    if [ ! -d "$MOUNT" ]; then
        err "$MOUNT does not exist. Partition, format and mount the target first."
        exit 1
    fi
    if mountpoint -q "$MOUNT"; then
        ok "Mount OK: $MOUNT"
    elif [ "$DRY_RUN" = 1 ]; then
        err "WARN: $MOUNT is not a mountpoint (dry-run, continuing)"
    else
        err "$MOUNT is not a mounted filesystem. Mount your formatted root partition there first."
        exit 1
    fi
    avail=$(df --output=avail -BG "$MOUNT" 2>/dev/null | tail -n 1 | tr -dc '0-9')
    info "Free space on $MOUNT: ${avail:-unknown}G (need at least 40G)"
    if [ -z "$avail" ] || [ "$avail" -lt 40 ]; then
        if [ "$DRY_RUN" = 1 ]; then
            err "WARN: free-space check failed or under 40G (dry-run, continuing)"
        else
            err "Not enough free space on $MOUNT (need at least 40G)."
            exit 1
        fi
    fi
    if [ -d /sys/firmware/efi ]; then
        IS_EFI=1
        if mountpoint -q "$MOUNT/boot"; then
            ok "Boot mount OK: $MOUNT/boot"
        elif [ "$DRY_RUN" = 1 ]; then
            err "WARN: $MOUNT/boot is not a mountpoint (dry-run, continuing)"
        else
            err "UEFI detected but $MOUNT/boot is not mounted. Mount the ESP (vfat) at $MOUNT/boot first."
            exit 1
        fi
        fstype=$(findmnt -n -o FSTYPE -T "$MOUNT/boot" 2>/dev/null || true)
        if [ -n "$fstype" ] && [ "$fstype" != vfat ]; then
            if [ "$DRY_RUN" = 1 ]; then
                err "WARN: $MOUNT/boot is $fstype, expected vfat (dry-run, continuing)"
            else
                err "$MOUNT/boot is $fstype, expected vfat (ESP)."
                exit 1
            fi
        elif [ -n "$fstype" ]; then
            ok "Boot filesystem OK: $fstype"
        fi
    else
        info "BIOS boot detected: no ESP check"
    fi
}

prompt_packages() {
    local ucode="" extra="" p
    case $(grep -m1 vendor_id /proc/cpuinfo 2>/dev/null) in
        *GenuineIntel*) ucode=intel-ucode ;;
        *AuthenticAMD*) ucode=amd-ucode ;;
    esac
    PKGS=(base linux linux-firmware sudo networkmanager)
    if [ -n "$ucode" ]; then PKGS+=("$ucode"); fi
    echo "Pacstrap packages (defaults):"
    printf '  %s\n' "${PKGS[@]}"
    IFS= read -r -p "Additional packages to install (space-separated, Enter for none): " extra || true
    for p in $extra; do
        if valid_pkg_name "$p"; then
            PKGS+=("$p")
        else
            err "Ignoring invalid package name: $p"
        fi
    done
    dedupe_pkgs
}

add_bootloader_pkgs() {
    if [ "$USE_GRUB" != 1 ]; then return 0; fi
    PKGS+=(grub)
    if [ "$IS_EFI" = 1 ]; then PKGS+=(efibootmgr); fi
    if [ "$USE_OSPROBER" = 1 ]; then PKGS+=(os-prober); fi
    dedupe_pkgs
}

desktop_ready() {
    local missing=() c=""
    if [ ! -f /etc/arch-release ]; then
        missing+=("not an Arch system (/etc/arch-release missing)")
    fi
    for c in Hyprland waybar wofi kitty; do
        if ! command -v "$c" >/dev/null 2>&1; then missing+=("$c not installed"); fi
    done
    if [ ! -f "$HOME/.config/hypr/config.lua" ]; then
        missing+=("Hyprland config not copied (~/.config/hypr/config.lua)")
    fi
    if [ ! -f "$HOME/.config/waybar/config.jsonc" ]; then
        missing+=("Waybar config not copied (~/.config/waybar/config.jsonc)")
    fi
    if [ "${#missing[@]}" -gt 0 ]; then
        err "Desktop setup is not ready:"
        printf '  - %s\n' "${missing[@]}" >&2
        return 1
    fi
    ok "Desktop prerequisites OK"
    return 0
}

prime_sudo() { # prime the target user's sudo timestamp (password via stdin only)
    printf '%s\n' "$USERPASS" | arch-chroot "$MOUNT" su - "$TARGET_USER" -c 'sudo -S true' >/dev/null 2>&1
}

continue_desktop_in_chroot() {
    info "Copying this repo into the new system and continuing with the desktop setup..."
    run_cmd cp -r "$SCRIPT_DIR" "$MOUNT/home/$TARGET_USER/arch-config-setup"
    run_cmd rm -rf "$MOUNT/home/$TARGET_USER/arch-config-setup/.git"
    run_chroot chown -R "$TARGET_USER:$TARGET_USER" "/home/$TARGET_USER/arch-config-setup"
    if [ "$DRY_RUN" = 1 ]; then
        printf '[dry-run] prime sudo for %s, then run: cd ~/arch-config-setup && bash setup.sh --desktop\n' "$TARGET_USER"
        return 0
    fi
    # Prime the sudo timestamp with the password from the prompt (stdin
    # only, never on disk or argv) and refresh it during the long install.
    prime_sudo || err "WARN: could not prime sudo; the desktop setup may fail"
    ( while true; do
        sleep 240
        printf '%s\n' "$USERPASS" | arch-chroot "$MOUNT" su - "$TARGET_USER" -c 'sudo -S true' >/dev/null 2>&1
      done ) &
    local refresh_pid=$!
    arch-chroot "$MOUNT" su - "$TARGET_USER" -c 'cd "$HOME/arch-config-setup" && bash setup.sh --desktop'
    kill "$refresh_pid" 2>/dev/null || true
}

execute_install() {
    info "Installing packages with pacstrap..."
    run_cmd pacstrap -K "$MOUNT" "${PKGS[@]}"

    info "Generating fstab..."
    if [ -s "$MOUNT/etc/fstab" ]; then
        run_cmd cp "$MOUNT/etc/fstab" "$MOUNT/etc/fstab.bak"
    fi
    if [ "$DRY_RUN" = 1 ]; then
        printf '[dry-run] genfstab -U %q >> %q\n' "$MOUNT" "$MOUNT/etc/fstab"
    else
        genfstab -U "$MOUNT" >> "$MOUNT/etc/fstab"
    fi

    info "Configuring timezone, locale and hostname..."
    run_chroot ln -sf "/usr/share/zoneinfo/$TZ_NAME" /etc/localtime
    run_chroot hwclock --systohc
    run_cmd sed -i "s|^# *${LOCALE_NAME}.*|${LOCALE_NAME}|" "$MOUNT/etc/locale.gen"
    run_chroot locale-gen
    if [ "$DRY_RUN" = 1 ]; then
        printf '[dry-run] write LANG=%s to %s\n' "$LOCALE_NAME" "$MOUNT/etc/locale.conf"
        printf '[dry-run] write %s to %s (and /etc/hosts entry)\n' "$HOST_NAME" "$MOUNT/etc/hostname"
    else
        printf 'LANG=%s\n' "$LOCALE_NAME" > "$MOUNT/etc/locale.conf"
        printf '%s\n' "$HOST_NAME" > "$MOUNT/etc/hostname"
        if ! grep -q "$HOST_NAME" "$MOUNT/etc/hosts" 2>/dev/null; then
            printf '127.0.1.1\t%s.localdomain\t%s\n' "$HOST_NAME" "$HOST_NAME" >> "$MOUNT/etc/hosts"
        fi
    fi

    info "Setting root password, creating user $TARGET_USER..."
    set_password root "$ROOTPASS"
    run_chroot useradd -m -G wheel -s /bin/bash "$TARGET_USER"
    set_password "$TARGET_USER" "$USERPASS"
    run_cmd sed -i 's/^# %wheel ALL=(ALL:ALL) ALL/%wheel ALL=(ALL:ALL) ALL/' "$MOUNT/etc/sudoers"

    case " ${PKGS[*]} " in
        *" networkmanager "*)
            info "Enabling NetworkManager..."
            run_chroot systemctl enable NetworkManager
            ;;
    esac

    if [ "$USE_GRUB" = 1 ]; then
        info "Installing GRUB..."
        if [ "$IS_EFI" = 1 ]; then
            run_chroot grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=ARCH
        else
            local src="" pk="" disk=""
            src=$(findmnt -n -o SOURCE "$MOUNT" 2>/dev/null || true)
            pk=$(lsblk -no PKNAME "$src" 2>/dev/null | head -n 1 || true)
            disk="/dev/$pk"
            if [ "$DRY_RUN" = 1 ]; then
                printf '[dry-run] arch-chroot %q grub-install --target=i386-pc %q\n' "$MOUNT" "${disk:-/dev/DISK}"
            elif [ -n "$pk" ] && [ -b "$disk" ]; then
                arch-chroot "$MOUNT" grub-install --target=i386-pc "$disk"
            else
                err "Could not determine BIOS boot disk from $MOUNT (source: ${src:-unknown})"
                exit 1
            fi
        fi
        if [ "$USE_OSPROBER" = 1 ]; then
            info "Enabling os-prober for dual boot..."
            if [ "$DRY_RUN" = 1 ]; then
                printf '[dry-run] set GRUB_DISABLE_OS_PROBER=false in %s\n' "$MOUNT/etc/default/grub"
            elif grep -q 'GRUB_DISABLE_OS_PROBER' "$MOUNT/etc/default/grub" 2>/dev/null; then
                sed -i 's/^#*GRUB_DISABLE_OS_PROBER.*/GRUB_DISABLE_OS_PROBER=false/' "$MOUNT/etc/default/grub"
            else
                echo 'GRUB_DISABLE_OS_PROBER=false' >> "$MOUNT/etc/default/grub"
            fi
        fi
        run_chroot grub-mkconfig -o /boot/grub/grub.cfg
    else
        info "GRUB skipped by user choice."
    fi

    continue_desktop_in_chroot
}

install_arch() {
    if [ "$EUID" -ne 0 ] && [ "$DRY_RUN" != 1 ]; then
        err "The installer must run as root (e.g. from the Arch live ISO)."
        exit 1
    fi
    info "Arch installation: partition, format and mount root + boot yourself first; this script validates the mounts, then installs."
    check_mount_and_boot
    prompt_timezone
    prompt_packages

    local ans=""
    while true; do
        IFS= read -r -p "Hostname [arch]: " HOST_NAME || true
        HOST_NAME=${HOST_NAME:-arch}
        if [[ $HOST_NAME =~ ^[a-zA-Z0-9-]+$ ]]; then break; fi
        err "Invalid hostname (letters, digits, -)"
    done
    IFS= read -r -p "Locale [$LOCALE_NAME]: " ans || true
    if [ -n "$ans" ]; then LOCALE_NAME=$ans; fi

    while true; do
        IFS= read -r -p "Username to create: " TARGET_USER || true
        if valid_user_name "$TARGET_USER" && [ "$TARGET_USER" != root ]; then break; fi
        err "Invalid username (start with a letter or _, then letters/digits/-/_; not root)"
    done
    if grep -q "^${TARGET_USER}:" "$MOUNT/etc/passwd" 2>/dev/null; then
        err "User $TARGET_USER already exists in $MOUNT/etc/passwd"
        exit 1
    fi
    prompt_password "Password for $TARGET_USER" USERPASS
    prompt_password "Root password" ROOTPASS

    IFS= read -r -p "Install GRUB bootloader? [Y/n]: " ans || true
    case $ans in
        [Nn]*) USE_GRUB=0 ;;
        *) USE_GRUB=1 ;;
    esac
    if [ "$USE_GRUB" = 1 ]; then
        IFS= read -r -p "Another OS installed (dual boot, use os-prober)? [y/N]: " ans || true
        case $ans in
            [Yy]*) USE_OSPROBER=1 ;;
            *) USE_OSPROBER=0 ;;
        esac
    fi
    add_bootloader_pkgs

    echo
    echo "=== Summary ==="
    echo "Mount:      $MOUNT"
    if [ "$IS_EFI" = 1 ]; then echo "Boot:       $MOUNT/boot (UEFI ESP)"; else echo "Boot:       BIOS (no ESP)"; fi
    echo "Timezone:   $TZ_NAME"
    echo "Hostname:   $HOST_NAME"
    echo "Locale:     $LOCALE_NAME"
    echo "User:       $TARGET_USER (wheel group, sudo enabled)"
    if [ "$USE_GRUB" = 1 ]; then
        echo "Bootloader: GRUB (os-prober: $([ "$USE_OSPROBER" = 1 ] && echo yes || echo no))"
    else
        echo "Bootloader: none (skipped)"
    fi
    printf 'Packages:   %s\n' "${PKGS[*]}"
    echo "AUR helper: yay (installed by the desktop setup's ensure_yay in the chroot)"
    echo "Then:       desktop setup continues automatically inside the new system."
    IFS= read -r -p "Proceed with installation? [y/N]: " ans || true
    case $ans in
        [Yy]*) ;;
        *) err "Aborted by user"; exit 1 ;;
    esac

    execute_install
    unset USERPASS ROOTPASS
    ok "Installation complete. Unmount and reboot into your new system:"
    echo "  umount -R $MOUNT; reboot"
}

run_desktop_setup() {
    ensure_yay
    install_packages
    backup_configs
    copy_configs
    enable_services
    configure_theming

    echo ""
    echo -e "${GREEN}${BOLD}Done!${RESET} Reboot or run: Hyprland"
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

    local mode="" arg choice=""
    for arg in "$@"; do
        case $arg in
            --install) mode=install ;;
            --desktop) mode=desktop ;;
            --dry-run) DRY_RUN=1 ;;
        esac
    done

    if [ -z "$mode" ]; then
        echo "Choose an action:"
        echo "  1) Install Arch (pacstrap into a target you partition/format/mount yourself first)"
        echo "  2) Desktop setup (packages + configs on the current system)"
        IFS= read -r -p "Choice [2]: " choice || true
        case $choice in
            1|install|i) mode=install ;;
            *) mode=desktop ;;
        esac
    fi

    if [ "$mode" = install ]; then
        install_arch
    else
        # Interactive desktop runs first verify the needed parts exist; a
        # missing part means this system still needs the installer. The
        # internal --desktop flag (used by the installer's chroot
        # continuation) skips both the mode prompt and this check.
        if [ "$DRY_RUN" = 1 ]; then
            echo "[dry-run] desktop setup would run here (ensure_yay, install_packages, copy_configs, enable_services, configure_theming); skipped"
            return 0
        fi
        if [[ " $* " != *" --desktop "* ]]; then
            if ! desktop_ready; then
                local ans=""
                IFS= read -r -p "Required parts are missing. Run the Arch installer now? [y/N]: " ans || true
                case $ans in
                    [Yy]*) install_arch; return 0 ;;
                    *) err "You need to install first (choose Install, or run: bash setup.sh --install)"; exit 1 ;;
                esac
            fi
        fi
        run_desktop_setup
    fi
}

main "$@"
