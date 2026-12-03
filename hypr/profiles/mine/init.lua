-- Profile: mine
-- Load các file theo thứ tự alphabet, giống glob profiles/<name>/*.conf ngày trước.
-- Thêm file mới thì thêm vào danh sách dưới đây.

local dir = debug.getinfo(1, "S").source:match("^@(.*)/[^/]+$") or "."

for _, name in ipairs({ "00-env", "10-keybinds", "20-hyprland" }) do
    dofile(dir .. "/" .. name .. ".lua")
end
