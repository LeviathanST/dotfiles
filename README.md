# dotfiles

Cấu hình cá nhân cho Arch Linux. Worktree của repo là `~/.config`: mọi file được track đều nằm dưới thư mục này.

- Remote: `github.com/LeviathanST/dotfiles`
- Submodule `nvim`: `github.com/LeviathanST/nvim-config`
- Hyprland 0.57 đọc `hypr/hyprland.lua`, không đọc `.conf`; profile nằm trong `hypr/profiles/`, con trỏ ở `~/.local/state/hypr/current` (ngoài git).

## Dựng máy mới

Cần git. Trên máy Arch vừa cài:

```bash
git clone --recurse-submodules git@github.com:LeviathanST/dotfiles.git ~/.config
~/.config/bootstrap.sh
```

Nếu `~/.config` đã có file thì clone ra chỗ tạm rồi rsync vào (không ghi đè file mới hơn):

```bash
git clone --recurse-submodules git@github.com:LeviathanST/dotfiles.git /tmp/dotfiles
rsync -a /tmp/dotfiles/ ~/.config/
~/.config/bootstrap.sh
```

## `bootstrap.sh` làm gì

1. Init submodule `nvim` nếu chưa có. Không đụng bản đang đứng ở nhánh khác.
2. Cài package còn thiếu: `packages/native.txt` bằng `sudo pacman -S --needed`, `packages/aur.txt` bằng `yay -S --needed`. Đủ rồi thì không gọi sudo.
3. Symlink `~/.local/bin/hypr-profile` vào `hypr/scripts/hypr-profile`, tạo `~/.local/state/hypr/current` trỏ về `profiles/mine` nếu chưa có.
4. `systemctl --user daemon-reload`, enable `disk-snap.timer` và `remio-guard.service`, bỏ qua unit nào thiếu binary.
5. In ra việc còn lại: login shell phải là fish, chưa commit gì không.

Chạy lại bao nhiêu lần cũng được, không đổi gì thêm. Muốn bỏ bước cài package thì thêm `--skip-packages`.

## Khi cài thêm package

Cập nhật hai danh sách để lần dựng máy sau có chúng:

```bash
pacman -Qqen | LC_ALL=C sort -u > packages/native.txt
pacman -Qqm  | LC_ALL=C sort -u > packages/aur.txt
```

## Cố ý không track

- Mật khẩu, token, khoá: `~/.ssh`, `~/.config/*/auth*`.
- `~/.local/bin`: binary cài tay (disk-snap, remio-guard, remio-launch, herdr*); chỉ symlink `hypr-profile` do bootstrap tạo.
- `~/.local/share`, `~/.local/state`.
- Config ứng dụng tự sinh lúc chạy (xem `.gitignore`): Deskflow, Brave, antigravity, chromium...
- `systemd/user/runemark.service` (đang untracked).
- Thứ phải tự cấu hình theo máy: Wi-Fi, Deskflow server, portal grant của Hyprland.
