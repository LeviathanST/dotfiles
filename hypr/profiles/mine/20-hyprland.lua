-- Monitors
-- Màn chính: preferred. HDMI-A-1: preferred.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto", scale = 1 })

-- Autostart
hl.on("hyprland.start", function()
	hl.exec_cmd("~/.config/hypr/scripts/wallpaper daemon")
	hl.exec_cmd("~/.config/hypr/scripts/wallpaper restore")
	hl.exec_cmd("fcitx5 -d")
	-- Deskflow server: chia sẻ bàn phím/chuột. Đóng cửa sổ vẫn chạy nền.
	hl.exec_cmd("deskflow")
	-- Dashboard overlay. Chạy nền, không hiện gì cho tới khi bind gọi toggle.
	hl.exec_cmd("qs -n -d -c dashboard")
	-- Notification daemon: popup giữa trên, viền rút ngắn theo thời gian.
	-- Mako vẫn cài làm fallback nếu qs tắt; đừng chạy cả hai cùng lúc.
	hl.exec_cmd("qs -n -d -c notifications")
	-- Messenger web app: phải để cửa sổ này mở thì mới nhận thông báo tin nhắn.
	hl.exec_cmd("chromium --password-store=basic --user-data-dir=/home/leviathanst/.local/share/messenger-profile --app=https://www.facebook.com/messages")
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	-- Remote access. Grant screen-sharing đã lưu trong portal restore token,
	-- nên không cần bấm tay sau reboot.
	hl.exec_cmd("~/.local/bin/remio-launch")
	-- Chỉ khoá khi khởi động tự động (autologin). Tự mở Hyprland thì không khoá.
	if os.getenv("HYPR_AUTOLOGIN") == "1" then
		hl.exec_cmd("sh -c 'sleep 3; exec hyprlock'")
	end
end)

-- Cursor
hl.config({
	cursor = {
		no_hardware_cursors = true,
	},
})

-- Look and feel
hl.config({
	general = {
		gaps_in = 0,
		gaps_out = 0,
		border_size = 2,

		col = {
			active_border = { colors = { "rgba(ca9ee6ff)", "rgba(f2d5cfff)" }, angle = 0 },
			inactive_border = { colors = { "rgba(b4befecc)", "rgba(6c7086cc)" }, angle = 0 },
		},

		layout = "dwindle",
		resize_on_border = true,
	},

	group = {
		col = {
			border_active = { colors = { "rgba(ca9ee6ff)", "rgba(f2d5cfff)" }, angle = 0 },
			border_inactive = { colors = { "rgba(b4befecc)", "rgba(6c7086cc)" }, angle = 0 },
			border_locked_active = { colors = { "rgba(ca9ee6ff)", "rgba(f2d5cfff)" }, angle = 0 },
			border_locked_inactive = { colors = { "rgba(b4befecc)", "rgba(6c7086cc)" }, angle = 0 },
		},
	},

	decoration = {
		rounding = 0,

		active_opacity = 1,
		inactive_opacity = 1,
		fullscreen_opacity = 1,

		dim_inactive = false,
		dim_strength = 0.5,
		dim_special = 0.3,

		blur = {
			size = 3,
			passes = 5,
			new_optimizations = true,
			ignore_opacity = true,
			xray = false,
			special = true,
		},
	},

	-- Tắt animation như bản .conf cũ
	animations = {
		enabled = false,
	},

	dwindle = {
		preserve_split = true,
	},

	master = {
		new_status = "master",
	},

	misc = {
		force_default_wallpaper = -1,
		disable_hyprland_logo = true,
	},
})

-- Input
hl.config({
	input = {
		kb_layout = "us",
		kb_variant = "",
		kb_model = "",
		kb_options = "",
		kb_rules = "",

		follow_mouse = 1,
		sensitivity = 0,

		touchpad = {
			natural_scroll = false,
		},
	},
})

hl.device({
	name = "epic-mouse-v1",
	sensitivity = -0.5,
})

-- Window rules
hl.window_rule({
	name = "suppress-maximize",
	match = { class = ".*" },
	suppress_event = "maximize",
})

hl.window_rule({
	name = "opacity-firefox",
	match = { class = "^(firefox)$" },
	opacity = "0.90 0.90",
})

hl.window_rule({
	name = "opacity-kitty",
	match = { class = "^(kitty)$" },
	opacity = "0.80 0.80",
})

hl.window_rule({
	name = "float-firefox-pip",
	match = { class = "^(firefox)$", title = "^(Picture-in-Picture)$" },
	float = true,
})

hl.window_rule({
	name = "float-firefox-library",
	match = { class = "^(firefox)$", title = "^(Library)$" },
	float = true,
})

for _, title in ipairs({ "^(top)$", "^(btop)$", "^(htop)$" }) do
	hl.window_rule({
		name = "float-kitty-" .. title:gsub("[^%w]", ""),
		match = { class = "^(kitty)$", title = title },
		float = true,
	})
end

-- Wallpaper picker: popup nổi, giữa màn hình
hl.window_rule({
	name = "wallpaper-picker",
	-- RegEx, không phải Lua pattern: phải là \. chứ không phải %.
	match = { class = [[^(dev\.hypr\.wallpaperpicker)$]] },
	float = true,
	center = true,
	border_size = 0,
	no_blur = true,
	no_shadow = true,
})

-- Portal share picker (chọn màn hình chia sẻ): nổi + canh giữa.
-- Bắt buộc: grant-remote bấm bằng toạ độ, picker bị tile là lệch hết.
hl.window_rule({
	name = "share-picker-float",
	match = { class = "^(hyprland-share-picker)$" },
	float = true,
	center = true,
	size = "960 540",
})

-- Layer rule: blur cho kitty
hl.layer_rule({
	name = "blur-kitty",
	match = { namespace = "kitty" },
	blur = true,
})

-- Layer rule cho quickshell dashboard.
-- Blur do chính quickshell xin qua ext-background-effect-v1 (region bám theo
-- card), nên ở đây KHÔNG bật blur nữa — bật cả hai sẽ blur nguyên khung surface
-- và làm blur hiện ra trước cả panel. Chỉ tắt animation của compositor để nó
-- không kéo giãn surface chồng lên animation của mình.
hl.layer_rule({
	name = "dashboard-native-motion",
	match = { namespace = "qs:dashboard" },
	no_anim = true,
})
