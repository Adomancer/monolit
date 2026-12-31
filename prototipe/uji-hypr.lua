hl.monitor({ output = "", mode = "1280x720", position = "auto", scale = 1 })
hl.config({ misc = { allow_session_lock_restore = true, disable_hyprland_logo = true }, animations = { enabled = false } })
hl.on("hyprland.start", function() hl.exec_cmd("kitty --title RAHASIA sh -c 'yes RAHASIA | head -200; sleep 60'") end)
