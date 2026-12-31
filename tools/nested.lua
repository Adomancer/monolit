-- Test session: one virtual 1080p screen, no animations from Hyprland, no keybinds.
hl.monitor({ output = "", mode = "1920x1080@60", position = "auto", scale = 1 })
hl.config({
    misc = { allow_session_lock_restore = true, disable_hyprland_logo = true, disable_splash_rendering = true },
    animations = { enabled = false },
})
-- The real mouse and keyboard stay out: a pointer resting on this window would pull the test's cursor away.
hl.device({ name = "wl_pointer", enabled = false })
hl.device({ name = "wl_keyboard", enabled = false })
