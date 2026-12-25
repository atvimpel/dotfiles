require("keybindings")
require("windowrules")
require("animations")
require("monitors")
require("colors")

local colors = require("colors")

-- ── environment ────────────────────────────────────────────────────────────────

hl.env("GTK_MODULES", "appmenu-gtk-module")
hl.env("UBUNTU_MENUPROXY", "1")
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
hl.env("XCURSOR_THEME", "Hackneyed-Dark-24px")
hl.env("XCURSOR_SIZE", "24")

-- ── startup ────────────────────────────────────────────────────────────────────

hl.on("hyprland.start", function()
	-- wayland environment (once)
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	hl.exec_cmd("systemctl --user start hyprpolkitagent")

	-- system services
	hl.exec_cmd("udiskie --no-notify -t &")
	hl.exec_cmd("paplay ~/.sounds/login.wav")
	hl.exec_cmd("python ~/dotfiles/hypr/scripts/sound_daemon.py")
	hl.exec_cmd("/usr/bin/gnome-keyring-daemon --start --components=secrets")
	hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")

	-- clipboard
	hl.exec_cmd("wl-clip-persist --clipboard regular")
	hl.exec_cmd("wl-paste --type text  --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")

	-- theming
	hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'")
	hl.exec_cmd("hyprctl setcursor Adwaita 18 ")

	-- ui layer
	hl.exec_cmd("swaync")
	hl.exec_cmd("hyprpm reload")
	-- load patched hyprbars with side title-bar support
	hl.exec_cmd("hyprctl plugin load ~/.config/hypr/plugins/hyprbars.so")
	hl.exec_cmd("hyprpaper")
	hl.exec_cmd("waybar")
	hl.exec_cmd("awww-daemon")
	hl.exec_cmd("gsr-ui")
	hl.exec_cmd("~/.config/waybar/scripts/adaptive_island_cpu.py")

	hl.exec_cmd("hyprctl reload")
	hl.exec_cmd("hyprresume")
end)

hl.on("config.reloaded", function()
	hl.exec_cmd("pkill swayosd-server; swayosd-server --top-margin 0.96")
end)

-- ── config ─────────────────────────────────────────────────────────────────────

hl.config({
	cursor = {
		inactive_timeout = 0,
	},

	decoration = {
		active_opacity = 1,
		inactive_opacity = 1,
		rounding = 12,
		rounding_power = 2,

		blur = {
			enabled = false,
			passes = 1,
			size = 3,
			new_optimizations = true,
			xray = false,
			popups = true,
		},

		dim_inactive = false,
		dim_strength = 0.15,
		dim_special = 0.2,

		shadow = {
			enabled = true,
			color = "0xcc000000",
			color_inactive = "0x55000000",
			offset = { 0, 10 },
			range = 100,
			render_power = 4,
			scale = 0.98,
		},
	},

	dwindle = {
		force_split = true,
		smart_split = true,
	},

	ecosystem = {
		no_donation_nag = true,
	},

	general = {
		border_size = 2,
		gaps_in = 5,
		gaps_out = 12,
		resize_on_border = false,
		col = {
			active_border = colors.primary,
			inactive_border = colors.outline_variant,
		},
		snap = {
			enabled = false,
		},
	},

	gestures = {
		workspace_swipe_forever = true,
	},

	input = {
		kb_layout = "gb",
		kb_variant = "",
		kb_options = "caps:super",
		natural_scroll = false,
		device = {
			["hs6209-2.4g-wireless-receiver-mouse"] = {
				map = { [276] = "BTN_LEFT" },
			},
		},
	},

	master = {
		allow_small_split = false,
		mfact = 0.9,
		new_status = "slave",
		orientation = "right",
	},

	misc = {
		animate_manual_resizes = true,
		animate_mouse_windowdragging = true,
		disable_hyprland_logo = true,
		font_family = "Google Sans Flex",
	},

	xwayland = {
		enabled = true,
		force_zero_scaling = false,
	},
})


