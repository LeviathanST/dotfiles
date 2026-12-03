-- Entrypoint. Không đặt setting ở đây.
-- Nội dung nằm trong profiles/<name>/*.lua, load theo thứ tự alphabet qua init.lua.
-- Con trỏ profile nằm ngoài repo (~/.local/state/hypr/current) để đổi profile
-- không làm bẩn git. Đổi profile: hypr-profile use <name>
--
-- Hyprland 0.57 chỉ đọc hyprland.lua (hoặc hyprland/init.lua), không đọc
-- hyprland.conf nữa. File .conf và profiles/*.conf cũ chỉ để tham khảo.

local stateDir = os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")
local profile  = stateDir .. "/hypr/current/init.lua"

local chunk, err = loadfile(profile)
if not chunk then
    error("không load được profile (" .. profile .. "): " .. tostring(err), 0)
end

chunk()
