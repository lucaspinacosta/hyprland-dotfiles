---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

---------------------------
---- APPLICATIONS ---------
---------------------------

-- Zen Browser (Flatpak)
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("zen-browser"))

-- Spotify
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("spotify"))

-- Visual Studio Code
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("code"))

-- Terminator
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("terminator"))

-- Kitty --
hl.bind(mainMod .. " + K", hl.dsp.exec_cmd("kitty"))

-- Slack
hl.bind(mainMod .. " + H", hl.dsp.exec_cmd("slack"))

-- Dolphin
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("dolphin"))

-- WhatsApp Desktop (Flatpak)
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("flatpak run io.github.mimbrero.WhatsAppDesktop"))

---------------------------
---- WINDOW MANAGEMENT ----
---------------------------

-- Toggle floating window
hl.bind(mainMod .. " + F", hl.dsp.window.float({ action = "toggle" }))

-- Close active window
hl.bind(mainMod .. " + Q", hl.dsp.window.close())

-- Exit / shutdown Hyprland
hl.bind(
	mainMod .. " + M",
	hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")
)

-- Lock screen
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("hyprlock"))

-- Application launcher
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))

-- Pseudo tile
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())

-- Toggle split (Dwindle layout)
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))

---------------------------
---- WINDOW FOCUS ---------
---------------------------

hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))

hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))

hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))

hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Move the focused window while keeping the same directional layout.
hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.move({ direction = "left" }))

hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))

hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.move({ direction = "up" }))

hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.move({ direction = "down" }))

---------------------------
---- WORKSPACES -----------
---------------------------

-- SUPER + 1-9/0
-- Switch workspace
--
-- SUPER + SHIFT + 1-9/0
-- Move active window to workspace
for i = 1, 10 do
	local key = i % 10 -- Workspace 10 maps to key 0

	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))

	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

---------------------------
---- SPECIAL WORKSPACE ----
---------------------------

-- Changed from SUPER + S because Spotify now uses SUPER + S

-- Toggle scratchpad
hl.bind(mainMod .. " + G", hl.dsp.workspace.toggle_special("magic"))

-- Move active window to scratchpad
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.window.move({ workspace = "special:magic" }))

---------------------------
---- WORKSPACE SCROLL -----
---------------------------

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))

hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

---------------------------
---- MOUSE ----------------
---------------------------

-- SUPER + Left Mouse Button
-- Drag window
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })

-- SUPER + Right Mouse Button
-- Resize window
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

---------------------------
---- AUDIO ----------------
---------------------------

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), {
	locked = true,
	repeating = true,
})

hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), {
	locked = true,
	repeating = true,
})

hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), {
	locked = true,
	repeating = true,
})

hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), {
	locked = true,
	repeating = true,
})

---------------------------
---- BRIGHTNESS -----------
---------------------------

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -d amdgpu_bl2 -e4 -n2 set 5%+"), {
	locked = true,
	repeating = true,
})

hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -d amdgpu_bl2 -e4 -n2 set 5%-"), {
	locked = true,
	repeating = true,
})

---------------------------
---- MEDIA CONTROLS -------
---------------------------

-- Requires playerctl

hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })

hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })

hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })

hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

---------------------------
---- SCREENSHOTS ----------
---------------------------

-- Print Screen -> select and save an area to Pictures/Screenshots
hl.bind("PRINT", hl.dsp.exec_cmd('hyprshot -m region -o "$HOME/Pictures/Screenshots"'))

-- Fn + F6 is emitted by the laptop firmware as Super + Shift + S.
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd('hyprshot -m region -o "$HOME/Pictures/Screenshots"'))
