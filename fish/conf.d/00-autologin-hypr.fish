# Autologin: getty trên tty1 đăng nhập sẵn user này, shell khởi động Hyprland.
# Guard: nếu Hyprland vừa exit trong vòng 20s (crash), rơi về shell thay vì lặp vô hạn.
if status is-login; and test (tty) = /dev/tty1
    set -l stamp /tmp/hypr-autostart.stamp
    if test -f $stamp; and test (math (date +%s) - (stat -c %Y $stamp)) -lt 20
        echo "Hyprland vừa thoát — vào shell để kiểm tra."
    else
        touch $stamp
        # Báo cho config Hyprland biết đây là khởi động tự động → khoá màn hình ngay.
        set -gx HYPR_AUTOLOGIN 1
        exec Hyprland
    end
end
