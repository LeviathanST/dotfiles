#!/usr/bin/env bash
# Dựng máy mới từ repo dotfiles này (worktree là ~/.config).
# Chạy lại nhiều lần được: cái gì xong rồi thì thôi.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}"
LOCAL_BIN="$HOME/.local/bin"
PROFILE="mine"
UNITS=(disk-snap.timer remio-guard.service)

SKIP_PACKAGES=0
for arg in "$@"; do
  case "$arg" in
    --skip-packages) SKIP_PACKAGES=1 ;;
    -h|--help)
      sed -n '2,3p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
      printf 'dùng: %s [--skip-packages]\n' "${BASH_SOURCE[0]}"
      exit 0
      ;;
    *) printf 'cờ không hợp lệ: %s\n' "$arg" >&2; exit 2 ;;
  esac
done

say()  { printf '\n== %s\n' "$*"; }
ok()   { printf '  ok: %s\n' "$*"; }
warn() { printf '  cảnh báo: %s\n' "$*" >&2; }

if [ "$REPO_DIR" != "$HOME/.config" ]; then
  warn "repo không nằm ở ~/.config ($REPO_DIR); một vài bước giả định như vậy"
fi

# 1. Submodule nvim: chỉ init khi chưa có, không đụng bản đang checkout dở
say "submodule"
if [ -e "$REPO_DIR/nvim/.git" ]; then
  ok "nvim đã init"
else
  git -C "$REPO_DIR" submodule update --init --recursive
fi

# 2. Package còn thiếu
install_missing() {
  local list="$1" runner="$2" label="$3" name
  local -a missing=()
  while IFS= read -r name; do
    [ -n "$name" ] || continue
    pacman -Qq "$name" >/dev/null 2>&1 || missing+=("$name")
  done < "$list"
  if [ "${#missing[@]}" -eq 0 ]; then
    ok "$label: đủ"
    return 0
  fi
  if ! command -v "${runner%% *}" >/dev/null 2>&1; then
    warn "$label: thiếu ${#missing[@]} package nhưng không có ${runner%% *}, bỏ qua"
    return 0
  fi
  say "cài ${#missing[@]} package $label"
  printf '%s\n' "${missing[@]}" | $runner -S --needed -
}

if [ "$SKIP_PACKAGES" -eq 1 ]; then
  say "package: bỏ qua vì --skip-packages"
else
  say "package"
  if [ -f "$REPO_DIR/packages/native.txt" ]; then
    install_missing "$REPO_DIR/packages/native.txt" "sudo pacman" "native"
  else
    warn "không có packages/native.txt"
  fi
  if [ -f "$REPO_DIR/packages/aur.txt" ]; then
    install_missing "$REPO_DIR/packages/aur.txt" "yay" "AUR"
  fi
fi

# 3. Symlink ra ngoài ~/.config và con trỏ profile Hyprland
say "symlink"
mkdir -p "$LOCAL_BIN"
ln -sfn "$REPO_DIR/hypr/scripts/hypr-profile" "$LOCAL_BIN/hypr-profile"
ok "$LOCAL_BIN/hypr-profile -> $REPO_DIR/hypr/scripts/hypr-profile"

if [ -L "$STATE_DIR/hypr/current" ] && [ -d "$STATE_DIR/hypr/current" ]; then
  ok "profile Hyprland đang là $(basename "$(readlink "$STATE_DIR/hypr/current")")"
else
  mkdir -p "$STATE_DIR/hypr"
  ln -sfn "$REPO_DIR/hypr/profiles/$PROFILE" "$STATE_DIR/hypr/current"
  ok "$STATE_DIR/hypr/current -> $REPO_DIR/hypr/profiles/$PROFILE"
fi

# 4. Systemd user unit, chỉ unit nào có binary của nó trên máy
say "systemd --user"
if ! systemctl --user show-environment >/dev/null 2>&1; then
  warn "user manager chưa chạy, bỏ qua enable; chạy lại script trong phiên đồ hoạ"
else
  systemctl --user daemon-reload
  for unit in "${UNITS[@]}"; do
    unit_file="$REPO_DIR/systemd/user/$unit"
    [ -f "$unit_file" ] || continue
    exec_path="$(sed -n 's/^ExecStart=//p' "$unit_file" | head -1 | awk '{print $1}')"
    case "$exec_path" in
      %h/*) exec_path="$HOME/${exec_path#%h/}" ;;
    esac
    if [ -n "$exec_path" ] && [ ! -x "$exec_path" ]; then
      warn "$unit: thiếu $exec_path, không enable"
      continue
    fi
    if systemctl --user enable --now "$unit" >/dev/null 2>&1; then
      ok "$unit"
    else
      warn "$unit: enable thất bại"
    fi
  done
fi

# 5. Việc còn lại không script nào làm hộ được
say "còn lại"
login_shell="$(getent passwd "$USER" | cut -d: -f7)"
if [ "$login_shell" = "/usr/bin/fish" ]; then
  ok "login shell là fish"
else
  warn "login shell là $login_shell, đổi bằng: chsh -s /usr/bin/fish"
fi
changed="$(git -C "$REPO_DIR" status --short | wc -l)"
if [ "$changed" -eq 0 ]; then
  ok "git sạch"
else
  printf '  git còn %s thay đổi chưa commit (xem: git -C ~/.config status --short)\n' "$changed"
fi
printf '  thứ phải tự lo: ~/.local/bin (disk-snap, remio-guard, remio-launch, herdr*), ~/.ssh, Deskflow config, token\n'
