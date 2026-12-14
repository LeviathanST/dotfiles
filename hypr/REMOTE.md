# Remote access — Remio + Hyprland, không cần chạm máy

Cập nhật: 2026-12-04

## Đường đi

```
boot
 └─ getty@tty1 --autologin leviathanst
     └─ fish (~/.config/fish/conf.d/00-autologin-hypr.fish)
         ├─ guard: Hyprland vừa exit < 20s → rơi về shell, không lặp
         └─ HYPR_AUTOLOGIN=1; exec Hyprland
             ├─ hl.exec_cmd remio-host.AppImage --no-gui
             ├─ hl.exec_cmd sh -c 'sleep 3; exec hyprlock'   (chỉ khi HYPR_AUTOLOGIN=1)
             └─ hyprland.start hooks khác (wallpaper, fcitx5, dbus env)
```

Kết nối từ client → thấy màn hình khoá → gõ mật khẩu → vào desktop.
Không có bước bấm grant nào, vì portal đã có restore token trên đĩa.

## File đã sửa / tạo

| File | Nội dung |
|---|---|
| `/etc/systemd/system/getty@tty1.service.d/autologin.conf` | `agetty --autologin leviathanst` |
| `~/.config/fish/conf.d/00-autologin-hypr.fish` | autologin → Hyprland, guard 20s, set `HYPR_AUTOLOGIN` |
| `~/.config/hypr/profiles/mine/20-hyprland.lua` | thêm Remio + hyprlock vào block `hyprland.start` |
| `~/.config/hypr/profiles/mine/10-keybinds.lua` | `SUPER+SHIFT+R` → `remio-restart` |
| `~/.config/hypr/hyprlock.conf` | lock screen tối giản |
| `~/.local/bin/remio-restart` | restart Remio, chờ tới `Ready` (~10s) |
| `~/.local/bin/remio-recover` | phục hồi đầy đủ: picker → portal → Remio |
| `~/.local/bin/grant-remote` | cấp lại grant từ xa: bật wayvnc + bơm chuột vào picker |
| `~/.local/bin/remio-guard` | tail log, gọi `remio-recover` khi `capture_failed` |
| `~/.config/systemd/user/remio-guard.service` | chạy guard ở login |
| `/etc/udev/rules.d/60-uinput.rules` | `/dev/uinput` cho group input + uaccess |
| `/etc/modules-load.d/uinput.conf` | load `uinput` lúc boot |
| `/etc/ssh/sshd_config.d/10-keyonly.conf` | tắt password auth (nếu đã áp) |
| `~/.config/remio/screencopy-tokens.bak` | bản sao restore token |

## Lệnh thường dùng

```bash
# Trạng thái
~/.local/bin/remio-host.AppImage --status

# Restart Remio khi client báo "no screen to share" hoặc hình đen
~/.local/bin/remio-restart

# Mở khoá màn hình từ xa (nếu hyprlock treo)
pkill hyprlock

# Fallback khi Remio chết hẳn — VNC, không phụ thuộc portal
wayvnc -o HDMI-A-1 100.80.72.41
# client: vnc://100.80.72.41:5900

# Xem guard làm gì
tail -f ~/.local/state/remio-guard/guard.log
systemctl --user status remio-guard
```

## Khi có sự cố

**Client báo "no screen to share" / hình đen**
Portal session treo — thường sau khi màn hình bật/tắt giữa phiên. Guard tự gọi `remio-recover` trong ~10s:
đóng picker → restart portal → chờ Remio tự xin lại → nếu vẫn không được mới restart Remio.

Nếu 3 phút sau vẫn không vào được, xem guard đã làm gì:
```bash
tail -20 ~/.local/state/remio-guard/guard.log
```
Dòng `CẦN NGƯỜI BẤM` nghĩa là grant token đã mất — không có cách nào phục hồi từ xa, phải có người bấm picker tại máy.

**Mất restore token** (file `screencopy-tokens` mất, hoặc portal hỏi lại)
Chạy `grant-remote` — nó bật `wayvnc`, bơm chuột vào picker, chọn `HDMI-A-1`, tick Remember, Share, rồi xác nhận capture sống lại. Không cần chạm máy, chạy được cả qua SSH.

Token chỉ được ghi khi picker được tick "Remember this choice for future requests". Không tick thì lần sau lại hỏi. Đây chính là cái đã gây phiền trước đây.

Cơ chế: token client giữ chỉ là khoá tra trong permission store của `xdg-desktop-portal`; entry bị xoá ngay khi phiên bắt đầu và ghi lại khi phiên đóng bình thường. Phiên đứt bất thường → mất entry → phải grant lại. Không thể khôi phục bằng token cũ.

**Không vào được, không rõ lý do**
```bash
ssh leviathanst@100.80.72.41
~/.local/bin/remio-host.AppImage --status
hyprctl monitors | grep -E '^Monitor|dpmsStatus'
journalctl --user -u xdg-desktop-portal-hyprland -b | grep -iE 'restore|prompt|Sharing'
```

**Hyprland crash lúc boot**
Shell trên tty1 sau 20s (guard), hoặc `Ctrl+Alt+F2`. Chạy `Hyprland` tay để xem lỗi.

## Chi tiết kỹ thuật đáng nhớ

- Remio xin `persist_mode=2` (vĩnh viễn). xdph chỉ ghi token khi picker được tick "Remember", và token lưu ở `~/.local/share/xdg-desktop-portal-hyprland/screencopy-tokens`.
- Trên Wayland Remio **chỉ** capture qua PipeWire portal, không có đường wlr-screencopy. Trên X11 nó dùng XShm/XDamage — đó là lý do đổi sang X11 thì không cần grant, nhưng mất Hyprland.
- Input trên Wayland cần `/dev/uinput` ghi được (uinput backend), nếu không thì view-only. XTest không dùng được vì không inject vào Wayland được.
- Hyprland **không** chặn screencopy khi session bị `ext-session-lock` khoá → stream được màn hình khoá và mở khoá từ xa.
- Remio docs nói rõ host Linux cần "a desktop session, not a server over SSH" → không bao giờ dùng được ở tty.

## Chưa làm (cân nhắc)

- **Đóng nắp = suspend.** `logind` mặc định suspend khi gập nắp. Nếu cần truy cập lúc nắp đóng:
  ```ini
  # /etc/systemd/logind.conf.d/10-remote.conf
  [Login]
  HandleLidSwitch=ignore
  HandleLidSwitchExternalPower=ignore
  HandleLidSwitchDocked=ignore
  ```
  Đánh đổi: máy chạy nóng, tốn pin.
- **Không bật firewall.** Lý do: Docker quản iptables (`docker0` + 3 bridge) và Remio ưu tiên P2P UDP trong LAN — default-deny sẽ đẩy Remio về relay. SSH đã key-only nên đường brute force đã đóng.
- **Màn hình tắt bằng nút nguồn** vẫn giữ HPD/EDID nên `HDMI-A-1` còn sống. Nếu rút dây hoặc mất điện màn hình, output biến mất → cần `hyprctl output create headless` (grant lại một lần) hoặc HDMI dummy plug.
