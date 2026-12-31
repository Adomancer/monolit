-- Test session: one virtual 1080p screen, no animations from Hyprland, no keybinds.
hl.monitor({ output = "", mode = "1920x1080@60", position = "auto", scale = 1 })
hl.config({
    misc = { allow_session_lock_restore = true, disable_hyprland_logo = true, disable_splash_rendering = true },
    animations = { enabled = false },
})
