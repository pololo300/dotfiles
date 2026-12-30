-- Keybinds  (strict 1:1 port of keybindings.conf, same order, same actions)
-- Ordered arrays are used instead of pairs() so registration order is
-- deterministic and identical to the original file.

local home = os.getenv("HOME")
local scrPath = home .. "/.local/share/bin"

local mainMod = "SUPER" -- was: $mainMod = Super
local term = "kitty"    -- was: $term = kitty
local file = "nemo"     -- was: $file = nemo
local browser = "firefox" -- was: $browser = zen-browser

-- Window / session actions
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + Delete", hl.dsp.exit())
hl.bind(mainMod .. " + W", hl.dsp.window.float())
hl.bind(mainMod .. " + G", hl.dsp.group.toggle())
hl.bind("ALT + Return", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + BackSpace", hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("killall waybar || waybar"))

-- ROFI
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("pkill -x rofi || " .. scrPath .. "/cliphist.sh c"))
hl.bind(mainMod .. " + SHIFT + BackSpace", hl.dsp.exec_cmd(home .. "/.config/rofi/powermenu/type-2/powermenu.sh"))
hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd("pkill -x rofi || " .. home .. "/.config/rofi/launchers/type-2/launcher.sh"))
hl.bind(mainMod .. " + U", hl.dsp.exec_cmd("pkill -x rofi || " .. home .. "/code/scripts/scripts-launcher.sh"))

-- Application shortcuts
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(term))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(file))
hl.bind(mainMod .. " + F", hl.dsp.exec_cmd(browser))
hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd(scrPath .. "/sysmonlaunch.sh"))

-- Screenshot (hyprshot) -- kept as-is: this bind coexisted with the
-- screenshot.sh one further down on the same key, both fired.
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("hyprshot -m region -o ~/Pictures/Screenshots/"))

-- Quick apps
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("kitty yazi"))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("spotify"))

-- Audio control  (bindl -> locked, bindel -> repeating + locked)
hl.bind("F10", hl.dsp.exec_cmd(scrPath .. "/volumecontrol.sh -o m"), { locked = true })
hl.bind("F11", hl.dsp.exec_cmd(scrPath .. "/volumecontrol.sh -o d"), { repeating = true, locked = true })
hl.bind("F12", hl.dsp.exec_cmd(scrPath .. "/volumecontrol.sh -o i"), { repeating = true, locked = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(scrPath .. "/volumecontrol.sh -o m"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd(scrPath .. "/volumecontrol.sh -i m"), { locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(scrPath .. "/volumecontrol.sh -o d"), { repeating = true, locked = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(scrPath .. "/volumecontrol.sh -o i"), { repeating = true, locked = true })

-- Media control
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- Brightness control
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(scrPath .. "/brightnesscontrol.sh i"), { repeating = true, locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(scrPath .. "/brightnesscontrol.sh d"), { repeating = true, locked = true })

-- Move between grouped windows
hl.bind("ALT + Tab", hl.dsp.group.next())
hl.bind("ALT + SHIFT + Tab", hl.dsp.group.prev())
hl.bind(mainMod .. " + R", hl.dsp.window.move({ out_of_group = "left" }))

-- Screenshot / screencapture
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd(scrPath .. "/screenshot.sh s"))
hl.bind(mainMod .. " + CTRL + P", hl.dsp.exec_cmd(scrPath .. "/screenshot.sh sf"))
hl.bind(mainMod .. " + ALT + P", hl.dsp.exec_cmd(scrPath .. "/screenshot.sh m"))
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd(scrPath .. "/ocr.sh")) -- OCR region to clipboard
hl.bind("Print", hl.dsp.exec_cmd(scrPath .. "/screenshot.sh p"))

-- Move / change window focus
local focus_order = {
	{ "Left", "left" }, { "Right", "right" }, { "Up", "up" }, { "Down", "down" },
	{ "H", "left" }, { "L", "right" }, { "K", "up" }, { "J", "down" },
}
for _, v in ipairs(focus_order) do
	hl.bind(mainMod .. " + " .. v[1], hl.dsp.focus({ direction = v[2] }))
end

hl.bind(mainMod .. " + O", hl.dsp.layout("togglesplit"))

-- Switch workspaces
for i = 1, 10 do
	hl.bind(mainMod .. " + " .. tostring(i % 10), hl.dsp.focus({ workspace = tostring(i) }))
end

-- Switch workspaces to a relative workspace
local rel_order = { { "Right", "r+1" }, { "Left", "r-1" }, { "L", "r+1" }, { "H", "r-1" } }
for _, v in ipairs(rel_order) do
	hl.bind(mainMod .. " + CTRL + " .. v[1], hl.dsp.focus({ workspace = v[2] }))
end

-- Move windows (swap)
local swap_order = { { "H", "left" }, { "L", "right" }, { "K", "up" }, { "J", "down" } }
for _, v in ipairs(swap_order) do
	hl.bind(mainMod .. " + ALT + " .. v[1], hl.dsp.window.swap({ direction = v[2] }))
end

-- Resize windows  (binde -> repeating)
local resize_order = {
	{ "Right", 30, 0 }, { "Left", -30, 0 }, { "Up", 0, -30 }, { "Down", 0, 30 },
	{ "L", 30, 0 }, { "H", -30, 0 }, { "K", 0, -30 }, { "J", 0, 30 },
}
for _, v in ipairs(resize_order) do
	hl.bind(mainMod .. " + SHIFT + " .. v[1],
		hl.dsp.window.resize({ x = v[2], y = v[3], relative = true }),
		{ repeating = true })
end

-- Move focused window to a workspace
for i = 1, 10 do
	hl.bind(mainMod .. " + SHIFT + " .. tostring(i % 10),
		hl.dsp.window.move({ workspace = tostring(i) }))
end

-- Move focused window to a relative workspace
for _, v in ipairs(rel_order) do
	hl.bind(mainMod .. " + CTRL + ALT + " .. v[1], hl.dsp.window.move({ workspace = v[2] }))
end

-- Scroll through existing workspaces
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move / resize focused window with the mouse  (bindm -> mouse)
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind(mainMod .. " + Z", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + X", hl.dsp.window.resize(), { mouse = true })

-- Move / switch to special workspace (scratchpad)
hl.bind(mainMod .. " + ALT + S", hl.dsp.window.move({ workspace = "special", follow = false }))
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special(""))

-- Move focused window to a numbered workspace, silently
for i = 1, 10 do
	hl.bind(mainMod .. " + ALT + " .. tostring(i % 10),
		hl.dsp.window.move({ workspace = tostring(i), follow = false }))
end

-- play-pause to display (kept verbatim from the original config)
hl.bind("XF86Display", hl.dsp.exec_cmd("playerctl play-pause"))


-- Move windows through screens
hl.bind(mainMod .. " + ALT + SHIFT + L", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + ALT + SHIFT + H", hl.dsp.window.move({ direction = "left" }))
