-- Monolit's part of the Hyprland config. Load it with:
--   dofile(os.getenv("HOME") .. "/path/to/monolit/hypr/monolit.lua")
local here = debug.getinfo(1, "S").source:match("^@(.*)/hypr/[^/]*$")
local cmd = "'" .. here .. "/bin/monolit' "
local held = { locked = true, repeating = true }

hl.on("hyprland.start", function() hl.exec_cmd(cmd .. "start") end)

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(cmd .. "volume up"), held)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(cmd .. "volume down"), held)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(cmd .. "volume mute"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd(cmd .. "volume mic"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(cmd .. "brightness up"), held)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(cmd .. "brightness down"), held)
hl.bind("Caps_Lock", hl.dsp.exec_cmd(cmd .. "osd caps"), { locked = true, non_consuming = true, release = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd(cmd .. "media toggle"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd(cmd .. "media toggle"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd(cmd .. "media next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd(cmd .. "media previous"), { locked = true })
for key, panel in pairs({
    ["SUPER + D"] = "launcher", ["SUPER + C"] = "clipboard", ["SUPER + W"] = "wallpaper",
    ["SUPER + B"] = "system", ["SUPER + N"] = "network", ["SUPER + V"] = "audio",
    ["SUPER + S"] = "today", ["SUPER + M"] = "music", ["CTRL + ALT + P"] = "power",
}) do
    hl.bind(key, hl.dsp.exec_cmd(cmd .. "panel toggle " .. panel))
end
hl.bind("SUPER + L", hl.dsp.exec_cmd(cmd .. "lock"))
hl.bind("SUPER + SHIFT + E", hl.dsp.exec_cmd(cmd .. "editor open desktop"))
hl.bind("SUPER + A", hl.dsp.exec_cmd(cmd .. "bar toggle"))

-- Monolit moves its own slabs; Hyprland must not animate them again.
hl.layer_rule({ match = { namespace = "monolit-.*" }, no_anim = true })

hl.curve("monolit", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
-- Lets a new lock process take over if the first one dies. The screen stays locked in between.
hl.config({ misc = { allow_session_lock_restore = true } })

hl.config({ general = { gaps_in = 1, gaps_out = 0, border_size = 0 }, decoration = { rounding = 0, shadow = { enabled = false } } })
for _, leaf in ipairs({ "windows", "windowsOut", "workspaces", "fade" }) do
    hl.animation({ leaf = leaf, enabled = true, speed = 2.2, bezier = "monolit" })
end
