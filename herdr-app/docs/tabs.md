---
status: implemented
owner: leviathanst
---

# Tabs, editor và panel

Tab bar giữ nguyên hình hiện tại, chỉ bỏ hai nút Files và Changes. Files trở thành
một modal duyệt cây thư mục, bấm vào file thì mở `nvim` trên file đó thay vì preview
read-only. Changes vẫn là panel gắn bên phải layout, bật tắt bằng phím. Hai việc này
tách nhau vì Files là "mở đúng file này", Changes là "liếc diff thường trực".

## Phạm vi

Trong phạm vi:

- `layouts/mine.json`: bỏ `content.pane.header` khỏi block `main`; stack
  `panel-body` chỉ còn child `changes` (bỏ child `files`). Giữ stack vì mod tabs
  chọn child bằng `layout.select`.
- Clone `mods/sheet-tabs` thành `mods/tabs`: giữ nguyên hình tab, bỏ hai nút Files
  và Changes cùng code của chúng, thêm `nextCommand` nhận `files` và `changes`.
- Clone `mods/files` thành `mods/nvimfiles`: đọc thư mục từ `props()`, chỉ còn cây
  thư mục, bấm file thì mở `nvim`, bấm thư mục vẫn mở rộng cây.
- `keys.json` section `global`: `alt-f` gọi `tabs.files`, `alt-c` gọi `tabs.changes`.

Ngoài phạm vi:

- Key sequence. `alt-f-c` không tồn tại trong `keys.json`; mỗi binding là một chord.
- Fuzzy finder, gõ để lọc. Cây dùng lại cách duyệt lười của `files`.
- Đổi hình tab ngoài việc bỏ hai nút, đổi theme, đổi icon app.
- Layout `main`, `terminals`, `win98`; các panel `files` trong layout khác.
- Mở `nvim` trong đúng pane đang chạy shell. Chỉ mở split mới.

## Bảng nghiệm thu

| ID | Điều kiện | Cách kiểm |
|---|---|---|
| `AC-1` | Tab bar không còn nút Files và Changes; icon app, spinner working, nút `+`, nút đóng tab vẫn như cũ | `herdr-app shot` trước và sau |
| `AC-2` | Không còn header pane phía trên vùng terminal | `herdr-app shot`, đối chiếu `layouts/mine.json` không còn `content.pane.header` |
| `AC-3` | `alt-f` mở modal chứa cây thư mục của thư mục làm việc của pane đang focus | bấm `alt-f`, đọc đường dẫn gốc trong modal, so với `panes()[i].cwd` qua `herdr-app status` |
| `AC-4` | `Enter` trên một file, hoặc bấm chuột vào nó, mở split bên phải chạy `nvim <đường dẫn tuyệt đối>`, đúng thư mục chứa file; modal đóng lại | bấm `Enter`, đọc `herdr-app ls` và tiêu đề pane mới |
| `AC-5` | Bấm một thư mục mở hoặc đóng cây, không mở `nvim` | bấm thư mục, xem modal và `herdr-app ls` |
| `AC-6` | Modal đóng sau khi mở `nvim`; bấm `alt-f` lần nữa khi modal đang mở thì đóng modal, không mở `nvim` | bấm hai lần, đếm pane |
| `AC-7` | `Esc` đóng modal, không mở gì | bấm `Esc` |
| `AC-8` | `alt-c` bật panel changes khi đang ẩn, tắt khi đang hiện | bấm hai lần, xem `layout()` qua `herdr-app status` |
| `AC-9` | Panel changes theo pane đang focus: đổi pane thì nội dung đổi theo | focus hai pane khác thư mục, so nội dung |
| `AC-10` | `alt-f` và `alt-c` hoạt động khi terminal đang giữ focus, không cần bấm chuột vào app | focus terminal, bấm phím |
| `AC-11` | Các phím cũ không đổi: `ctrl-shift-h/l` tab, `ctrl-shift-j/k` agent, `alt-n`, `ctrl-shift-b` | bấm từng phím |
| `AC-12` | Trong modal: `j`/`k` di chuyển con trỏ, `h` đóng thư mục đang mở hoặc về dòng cha, `l` mở thư mục hoặc sang dòng con đầu tiên, dòng có con trỏ nền `t.selected`, con trỏ luôn cuộn vào tầm nhìn | mở modal, bấm `j j k`, `l`, `h`, `herdr-app shot` sau mỗi bước |

## Quyết định

- `nvim` mở bằng `terminal.open {argv: ["nvim", path], folder: <thư mục chứa file>, place: "right"}`.
- Mod `tabs` mở modal bằng `openOverlay` và truyền `props: { cwd, on }` lấy tại thời
  điểm bấm phím, vì `files` đọc `focused()` mỗi render và focus đổi khi modal mở.
- Phím nằm ở section `global`: section `mod:<name>` chỉ áp dụng khi mod đó giữ bàn phím.
- `alt-c` chỉ chạy `layout.toggle:panel`; panel chỉ còn `changes` nên không cần chọn child.
- Panel changes vẫn nhớ theo space như hiện tại.

## Câu hỏi mở

- Mở `nvim` ở split phải hay tab mới? Spec chọn split phải; đổi sang tab mới chỉ sửa
  một tham số `place`.
