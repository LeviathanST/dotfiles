-- Monitors
-- Màn chính: preferred. HDMI-A-1: preferred.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto", scale = 1 })

-- Autostart
hl.on("hyprland.start", function()
    hl.exec_cmd("~/.config/hypr/scripts/wallpaper daemon")
    hl.exec_cmd("~/.config/hypr/scripts/wallpaper restore")
    hl.exec_cmd("fcitx5 -d")
    -- Dashboard overlay. Chạy nền, không hiện gì tới khi bind gọi toggle.
    hl.exec_cmd("qs -n -d -c dashboard")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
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
        gaps_in     = 3,
        gaps_out    = 8,
        border_size = 2,

        col = {
            active_border   = { colors = { "rgba(ca9ee6ff)", "rgba(f2d5cfff)" }, angle = 45 },
            inactive_border = { colors = { "rgba(b4befecc)", "rgba(6c7086cc)" }, angle = 45 },
        },

        layout           = "dwindle",
        resize_on_border = true,
    },

    group = {
        col = {
            border_active          = { colors = { "rgba(ca9ee6ff)", "rgba(f2d5cfff)" }, angle = 45 },
            border_inactive        = { colors = { "rgba(b4befecc)", "rgba(6c7086cc)" }, angle = 45 },
            border_locked_active   = { colors = { "rgba(ca9ee6ff)", "rgba(f2d5cfff)" }, angle = 45 },
            border_locked_inactive = { colors = { "rgba(b4befecc)", "rgba(6c7086cc)" }, angle = 45 },
        },
    },

    decoration = {
        rounding = 10,

        active_opacity     = 1,
        inactive_opacity   = 1,
        fullscreen_opacity = 1,

        dim_inactive = false,
        dim_strength = 0.5,
        dim_special  = 0.3,

        blur = {
            size              = 3,
            passes            = 5,
            new_optimizations = true,
            ignore_opacity    = true,
            xray              = false,
            special           = true,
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
        disable_hyprland_logo   = true,
    },
})

-- Input
hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

-- Window rules
hl.window_rule({
    name           = "suppress-maximize",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name    = "opacity-firefox",
    match   = { class = "^(firefox)$" },
    opacity = "0.90 0.90",
})

hl.window_rule({
    name    = "opacity-kitty",
    match   = { class = "^(kitty)$" },
    opacity = "0.80 0.80",
})

hl.window_rule({
    name  = "float-firefox-pip",
    match = { class = "^(firefox)$", title = "^(Picture-in-Picture)$" },
    float = true,
})

hl.window_rule({
    name  = "float-firefox-library",
    match = { class = "^(firefox)$", title = "^(Library)$" },
    float = true,
})

for _, title in ipairs({ "^(top)$", "^(btop)$", "^(htop)$" }) do
    hl.window_rule({
        name  = "float-kitty-" .. title:gsub("[^%w]", ""),
        match = { class = "^(kitty)$", title = title },
        float = true,
    })
end

-- Wallpaper picker: popup nổi, giữa màn hình
hl.window_rule({
    name        = "wallpaper-picker",
    -- RegEx, không phải Lua pattern: phải là \. chứ không phải %.
    match       = { class = [[^(dev\.hypr\.wallpaperpicker)$]] },
    float       = true,
    center      = true,
    border_size = 0,
    no_blur     = true,
    no_shadow   = true,
})

-- Layer rule: blur cho kitty
hl.layer_rule({
    name  = "blur-kitty",
    match = { namespace = "kitty" },
    blur  = true,
})

-- Layer rule: panel tự chạy animation, tắt animation của compositor để nó
-- không kéo giãn surface chồng lên lúc trượt vào.
hl.layer_rule({
    name  = "dashboard-native-motion",
    match = { namespace = "qs:dashboard" },
    no_anim = true,
})
