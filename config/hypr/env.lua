hl.env("XCURSOR_PATH", "${HOME}/.local/share/icons:${HOME}/.icons:/usr/share/icons")
hl.env("HYPRCURSOR_THEME", "oreo_black_cursors")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "oreo_black_cursors")
hl.env("XCURSOR_SIZE", "24")

-- Qt follows KDE theme (kdeglobals BreezeDark) in both sessions; no qt6ct override.
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
