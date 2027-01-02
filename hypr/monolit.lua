-- Monolit's part of the Hyprland config. install.sh adds the line that loads it:
--   dofile("/home/you/.local/share/monolit/hypr/monolit.lua") -- monolit
-- To change a key or the look, put your own hl.* lines after that one.
-- `description` is what the list of shortcuts shows (SUPER+/); "key.*" are names it translates, and your own can be any text.
local here = debug.getinfo(1, "S").source:match("^@(.*)/hypr/[^/]*$")
local cmd = "'" .. here .. "/bin/monolit' "
local function held(text) return { locked = true, repeating = true, description = text } end

-- `monolit apps on` leaves this file when qt5ct or qt6ct have Monolit's colours. Both answer to the name "qt5ct".
local state = os.getenv("MONOLIT_STATE_DIR") or (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/monolit"
for _, name in ipairs({ "qt6ct", "qt5ct" }) do
    local file = not os.getenv("QT_QPA_PLATFORMTHEME") and io.open(state .. "/" .. name .. "-before")
    if file then file:close(); hl.env("QT_QPA_PLATFORMTHEME", "qt5ct"); break end
end

-- systemd hears about the session first: the shell and other programs ask for the portals as soon as they start.
hl.on("hyprland.start", function() hl.exec_cmd(cmd .. "session start; " .. cmd .. "start") end)
hl.on("hyprland.shutdown", function() hl.exec_cmd(cmd .. "session stop") end)

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(cmd .. "volume up"), held("key.volumeUp"))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(cmd .. "volume down"), held("key.volumeDown"))
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(cmd .. "volume mute"), { locked = true, description = "key.mute" })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd(cmd .. "volume mic"), { locked = true, description = "key.mic" })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(cmd .. "brightness up"), held("key.brighter"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(cmd .. "brightness down"), held("key.darker"))
hl.bind("Caps_Lock", hl.dsp.exec_cmd(cmd .. "osd caps"), { locked = true, non_consuming = true, release = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd(cmd .. "media toggle"), { locked = true, description = "key.play" })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd(cmd .. "media toggle"), { locked = true, description = "key.play" })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd(cmd .. "media next"), { locked = true, description = "key.next" })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd(cmd .. "media previous"), { locked = true, description = "key.previous" })
for _, bind in ipairs({
    { "SUPER + D", "launcher" }, { "SUPER + C", "clipboard" }, { "SUPER + W", "wallpaper" }, { "SUPER + B", "system" },
    { "SUPER + N", "network" }, { "SUPER + V", "audio" }, { "SUPER + S", "today" }, { "SUPER + M", "music" },
    { "SUPER + U", "wellbeing" }, { "CTRL + ALT + P", "power" }, { "SUPER + slash", "keys" }, { "SUPER + Tab", "overview" },
}) do
    hl.bind(bind[1], hl.dsp.exec_cmd(cmd .. "panel toggle " .. bind[2]), { description = "key." .. bind[2] })
end
hl.bind("Print", hl.dsp.exec_cmd(cmd .. "capture picture"), { description = "key.picture" })
hl.bind("SUPER + SHIFT + Print", hl.dsp.exec_cmd(cmd .. "capture edit"), { description = "key.edit" })
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(cmd .. "capture text"), { description = "key.text" })
hl.bind("SUPER + Print", hl.dsp.exec_cmd(cmd .. "capture record"), { description = "key.record" })
hl.bind("SUPER + H", hl.dsp.exec_cmd(cmd .. "settings toggle"), { description = "key.settings" })
hl.bind("SUPER + R", hl.dsp.exec_cmd(cmd .. "restart"), { description = "key.restart" })
hl.bind("SUPER + L", hl.dsp.exec_cmd(cmd .. "lock"), { description = "key.lock" })
hl.bind("SUPER + SHIFT + E", hl.dsp.exec_cmd(cmd .. "editor open desktop"), { description = "key.editor" })
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd(cmd .. "style next"), { description = "key.style" })
hl.bind("SUPER + A", hl.dsp.exec_cmd(cmd .. "bar toggle"), { description = "key.bar" })

-- Monolit moves its own slabs; Hyprland must not animate them again.
hl.layer_rule({ name = "monolit-still", match = { namespace = "monolit-.*" }, no_anim = true })

-- The settings window floats at the size it asks for instead of filling the workspace.
hl.window_rule({ name = "monolit-settings", match = { class = "org.quickshell", title = "Monolit" }, float = true, center = true, rounding = 32 })

hl.curve("monolit", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
-- Lets a new lock process take over if the first one dies. The screen stays locked in between.
hl.config({ misc = { allow_session_lock_restore = true } })

hl.config({ general = { gaps_in = 1, gaps_out = 0, border_size = 0 }, decoration = { rounding = 0, shadow = { enabled = false } } })
for _, leaf in ipairs({ "windows", "windowsOut", "workspaces", "fade" }) do
    hl.animation({ leaf = leaf, enabled = true, speed = 2.2, bezier = "monolit" })
end
