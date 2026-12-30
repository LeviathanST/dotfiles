-- Keybinds

local mod     = "SUPER"
local term    = "ghostty"
local browser = "brave --password-store=basic"
local fm      = "dolphin"
local menu    = "wofi --show drun"

-- External programs
hl.bind(mod .. " + Return", hl.dsp.exec_cmd(term))
hl.bind(mod .. " + E", hl.dsp.exec_cmd(fm))
hl.bind(mod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mod .. " + SHIFT + B", hl.dsp.exec_cmd("brave"))
hl.bind(mod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mod .. " + S", hl.dsp.exec_cmd("grim - | swappy -f -"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd([[grim -g "$(slurp)" - | swappy -f -]]))

-- Herdr app (desktop): focus cửa sổ đang mở, không có thì mở mới.
-- Cần jq. herdr-app lần gọi thứ hai tự thoát nên không tự focus được.
hl.bind(mod .. " + T", hl.dsp.exec_cmd([[
  hyprctl clients -j | jq -e 'any(.[]; .class == "herdr-app")' >/dev/null \
    && hyprctl dispatch 'hl.dsp.focus({ window = "class:herdr-app" })' \
    || herdr-app
]]))

-- Super Productivity: focus cửa sổ đang mở, không có thì mở AppImage.
hl.bind(mod .. " + SHIFT + P", hl.dsp.exec_cmd([[
  hyprctl clients -j | jq -e 'any(.[]; .class == "superproductivity")' >/dev/null \
    && hyprctl dispatch 'hl.dsp.focus({ window = "class:superproductivity" })' \
    || ~/.local/bin/super-productivity.AppImage
]]))

-- Dashboard overlay (quickshell). Config tên `dashboard` nằm ở
-- ~/.config/quickshell/dashboard/. `qs` phải chạy sẵn từ autostart.
hl.bind(mod .. " + Tab", hl.dsp.exec_cmd("qs -c dashboard ipc call dashboard toggle"))

-- Window functionalities
hl.bind(mod .. " + P", hl.dsp.window.pseudo())
hl.bind(mod .. " + SHIFT + J", hl.dsp.layout("togglesplit")) -- dwindle
hl.bind(mod .. " + M", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + SHIFT + C", hl.dsp.window.close())

hl.bind(mod .. " + SHIFT + Q", hl.dsp.exit())

-- Move focus
hl.bind(mod .. " + h", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + l", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + k", hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + j", hl.dsp.focus({ direction = "down" }))

-- Switch workspaces / move window to workspace
for i = 1, 10 do
    local key = i % 10 -- 10 -> phím 0
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Move/resize with mod + LMB/RMB
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Wallpaper
hl.bind(mod .. " + W", hl.dsp.exec_cmd("~/.config/hypr/scripts/wallpaper pick"))
hl.bind(mod .. " + SHIFT + W", hl.dsp.exec_cmd("~/.config/hypr/scripts/wallpaper random"))
hl.bind(mod .. " + CTRL + W", hl.dsp.exec_cmd("~/.config/hypr/scripts/wallpaper next"))

-- Remote access
hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd("~/.local/bin/remio-restart"))

-- Laptop multimedia keys
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl s 10%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 10%-"), { locked = true, repeating = true })
