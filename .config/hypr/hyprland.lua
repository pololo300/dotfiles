-- Hyprland configuration (Lua)
-- STRICT 1:1 port of the previous hyprlang config.
-- Every setting, bind and behaviour from hyprland.conf / userprefs.conf /
-- animations.conf / keybindings.conf is reproduced here unchanged.
-- hyprlang (hyprland.conf) is deprecated as of 0.55 and removed after 0.56.

local home = os.getenv("HOME")
local scrPath = home .. "/.local/share/bin"

-- ---------------------------------------------------------------------------
-- Environment  (was: env = ... in hyprland.conf)
-- ---------------------------------------------------------------------------
hl.env("PATH", (os.getenv("PATH") or "") .. ":" .. scrPath)
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("GDK_SCALE", "1")

-- ---------------------------------------------------------------------------
-- Monitors  (was: monitor = ... in hyprland.conf)
-- ---------------------------------------------------------------------------
hl.monitor({ output = "eDP-1", mode = "preferred", position = "0x0", scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "-1920x0", scale = 1 })

-- ---------------------------------------------------------------------------
-- Input  (was: input { ... } in hyprland.conf)
-- ---------------------------------------------------------------------------
hl.config({
	input = {
		kb_layout = "es",
		follow_mouse = 1,
		sensitivity = 0,
		force_no_accel = true,
		numlock_by_default = true,
		touchpad = {
			natural_scroll = true,
		},
	},

	-- was: device { name = epic mouse V1, sensitivity = -0.5 }
	-- (device not currently connected, kept so it applies when plugged in)
	-- hl.device is invoked separately below; see note.

	-- -----------------------------------------------------------------------
	-- General  (was: userprefs.conf general{} + hyprland.conf general.snap{})
	-- -----------------------------------------------------------------------
	general = {
		gaps_in = 4,
		gaps_out = 8,
		border_size = 3,
		col = {
			active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
			inactive_border = "rgba(595959aa)",
		},
		resize_on_border = true,
		allow_tearing = false,
		layout = "dwindle",
		snap = {
			enabled = true,
			window_gap = 30,
			monitor_gap = 30,
			border_overlap = false,
		},
	},

	-- -----------------------------------------------------------------------
	-- Group  (was: userprefs.conf group{} + group:groupbar{})
	-- -----------------------------------------------------------------------
	group = {
		merge_groups_on_drag = false,
		merge_groups_on_groupbar = false,
		groupbar = {
			render_titles = false,
			height = 2,
			col = {
				active = "rgb(7aa2f7)",
			},
		},
	},

	-- -----------------------------------------------------------------------
	-- Decoration  (was: userprefs.conf decoration{})
	-- -----------------------------------------------------------------------
	decoration = {
		rounding = 3,
		active_opacity = 1.0,
		inactive_opacity = 0.95,
	},

	-- -----------------------------------------------------------------------
	-- Layouts  (was: hyprland.conf dwindle{} / master{})
	-- -----------------------------------------------------------------------
	dwindle = {
		preserve_split = true,
	},
	master = {
		new_status = "master",
	},

	-- -----------------------------------------------------------------------
	-- Misc  (was: hyprland.conf misc{})
	-- -----------------------------------------------------------------------
	misc = {
		vrr = 0,
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		force_default_wallpaper = 0,
	},

	-- -----------------------------------------------------------------------
	-- Xwayland  (was: hyprland.conf xwayland{})
	-- -----------------------------------------------------------------------
	xwayland = {
		force_zero_scaling = true,
	},
})

-- ---------------------------------------------------------------------------
-- Per-device input  (was: device { name = epic mouse V1, sensitivity = -0.5 })
-- ---------------------------------------------------------------------------
hl.device({
	name = "epic mouse V1",
	sensitivity = -0.5,
})

-- ---------------------------------------------------------------------------
-- Gestures  (was: gesture = 3, horizontal, workspace)
-- ---------------------------------------------------------------------------
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- ---------------------------------------------------------------------------
-- Animations  (was: animations.conf)
-- Curve/animation definitions are kept verbatim even though animations are
-- disabled globally, so re-enabling them restores the original behaviour.
-- ---------------------------------------------------------------------------
hl.config({ animations = { enabled = false } })

hl.curve("wind", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("winIn", { type = "bezier", points = { { 0.1, 1.1 }, { 0.1, 1.1 } } })
hl.curve("winOut", { type = "bezier", points = { { 0.3, -0.3 }, { 0, 1 } } })
hl.curve("liner", { type = "bezier", points = { { 1, 1 }, { 1, 1 } } })

hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "wind", style = "slide" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4, bezier = "winIn", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "winOut", style = "slide" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 2, bezier = "wind", style = "slide" })
hl.animation({ leaf = "border", enabled = true, speed = 1, bezier = "liner" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 30, bezier = "liner", style = "loop" })
hl.animation({ leaf = "fade", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "wind" })

-- ---------------------------------------------------------------------------
-- Autostart  (was: exec-once = ... in hyprland.conf, in the same order)
-- ---------------------------------------------------------------------------
hl.on("hyprland.start", function()
	hl.exec_cmd("hypridle")
	hl.exec_cmd(scrPath .. "/resetxdgportal.sh")
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	hl.exec_cmd("dbus-update-activation-environment --systemd --all")
	hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	hl.exec_cmd("blueman-applet")
	hl.exec_cmd("udiskie --no-automount --smart-tray")
	hl.exec_cmd("NetworkManager")
	hl.exec_cmd("nm-applet --indicator")
	hl.exec_cmd("dunst")
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	hl.exec_cmd(scrPath .. "/batterynotify.sh")
	hl.exec_cmd("hyprpaper -c ~/.config/hypr/hyprpaper.conf")
	hl.exec_cmd("/usr/bin/kdeconnectd")
	hl.exec_cmd("/usr/bin/kdeconnect-indicator")
end)

-- ---------------------------------------------------------------------------
-- Binds
-- ---------------------------------------------------------------------------
require("modules.keybinds")

-- ---------------------------------------------------------------------------
-- Lid switch  (was: the two bindl= lines at the end of hyprland.conf)
-- ---------------------------------------------------------------------------
hl.bind("switch:on:Lid Switch",
	hl.dsp.exec_cmd("systemctl suspend"), -- hypridle locks (hyprlock) before sleep
	{ locked = true })

hl.bind("switch:off:Lid Switch",
	hl.dsp.exec_cmd("hyprctl dispatch 'hl.dsp.dpms({ action = \"enable\" })'"),
	{ locked = true })
