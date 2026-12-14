---
status: approved
owner: leviathanst
---

# Sidebar `tree`

Sidebar của layout `mine` gộp spaces và agents thành một cây hai cấp: mỗi space là
một dòng gốc, mỗi agent của space đó là một dòng con. Thay cho ba block hiện tại
(`sidebar-top`, `sidebar-lists` với `sheet-side`, `sidebar-footer`), sidebar chỉ còn
một block chạy mod `tree`. Mục tiêu là tối thiểu: một panel, không search, không
chọn máy, không nút phụ, trạng thái đọc bằng màu cả dòng.

## Phạm vi

Trong phạm vi:

- Mod mới `mods/tree/` (một `main.js`, một `mod.json`).
- Sửa `layouts/mine.json`: node `sidebar` chỉ còn một `block` trỏ tới `tree`.
- Ghi lại quyết định trong `AGENTS.local.md`.

Ngoài phạm vi:

- Layout `main`, `terminals`, `win98`.
- Kéo thả đổi thứ tự space, menu chuột phải, chọn máy, tìm kiếm, đổi kiểu sort.
- Gom sub-agent thành cây nhiều cấp, danh sách tab, badge số lượng.
- Tạo space mới từ sidebar. `ctrl-shift-n` vẫn là đường duy nhất.
- Rail riêng cho sidebar hẹp. Dưới 160px cây vẫn vẽ bình thường.

## Bảng nghiệm thu

| ID | Điều kiện | Cách kiểm |
|---|---|---|
| `AC-1` | Node `sidebar` của `layouts/mine.json` chứa đúng một `block`, `content.mod` là `tree` | `python3 -c` đọc `layouts/mine.json`, in số con của node `sidebar` |
| `AC-2` | Mỗi space trong `spaces()` là một dòng gốc, hiện tên space, không dot màu, không chữ cái đầu | `herdr-app ls` đối chiếu số dòng, `herdr-app shot` |
| `AC-3` | Dòng gốc có marker `[-]` khi đang mở, `[+]` khi đang đóng, đặt bên trái tên | `herdr-app shot` |
| `AC-4` | Bấm marker đổi trạng thái đúng space đó, không đổi space khác | bấm trên app, xem sidebar |
| `AC-5` | Space đang đóng ẩn hết agent con; mở lại thì hiện đủ | bấm `-` rồi `+` trên một space có agent |
| `AC-6` | Trạng thái đóng/mở sống qua restart app | `herdr-app do app.restart`, mở lại, xem sidebar |
| `AC-7` | Mỗi agent của space là một dòng con một cấp; nhãn là `tab_name` của agent (tab chưa đặt tên thì là số thứ tự, giống tab bar), cắt bớt nếu dài, không lặp tên space, không hiện branch | so nhãn với tab bar và `herdr-app ls`, field `tabs[].name` |
| `AC-8` | Màu chữ cả dòng agent: `blocked` đỏ (`t.blocked`), `working` vàng (`t.working`), `done` xanh lá (`t.done`), `idle` và không rõ xám (`t.idle`) | `herdr-app shot` khi có agent blocked và agent working |
| `AC-9` | Bấm dòng agent chạy `agent.focus` với đúng terminal của agent đó | bấm, đọc `herdr-app status`, field `agent` |
| `AC-10` | Bấm tên space (không phải marker) chạy `space.select` | bấm, đọc `herdr-app status`, field `space` |
| `AC-11` | `ctrl-shift-j` và `ctrl-shift-k` đi qua từng project theo thứ tự workspace: hết project cuối của workspace này thì sang project đầu của workspace kế, hết danh sách mới quay vòng. Workspace đang đóng vẫn góp project vào thứ tự | bấm `ctrl-shift-j` từ project cuối của một workspace, đọc field `agent`; so với thứ tự `herdr-app ls` |
| `AC-12` | Space không có agent chỉ có dòng gốc, không có marker | tạo space trống bằng `ctrl-shift-n`, xem sidebar |
| `AC-13` | Cây cuộn được khi cao hơn sidebar, con trỏ vẫn bấm được sau khi cuộn | thu nhỏ cửa sổ tới khi cây tràn, cuộn |
| `AC-14` | Dòng project đang được chiếu nền `t.selected`; dòng workspace không có nền active (trừ space của tab đang chiếu khi tab đó không có agent, AC-16, và space không có agent đang được chiếu, AC-15) và mọi dòng workspace cùng màu `t.muted` | `herdr-app shot`, đối chiếu field `agent` của `herdr-app status` |
| `AC-15` | Trong layout `mine`, `ctrl-shift-j` và `ctrl-shift-k` dừng ở cả space không có agent: space đó là một bước dừng, dừng ở đó thì space được chọn, tab đang chọn của nó hiện ra; dòng space có nền `t.selected`. Space có agent giữ nguyên thứ tự agent như AC-11. Anchor của bước nhảy là dòng của `focused().space`: dùng `focused().agent` chỉ khi agent đó nằm trong space đang chiếu, vì tab không có agent vẫn trả về agent đầu danh sách (AC-16), và dùng nó làm anchor thì từ space rỗng mọi lần bấm đều chọn lại chính space đó | tạo một space không chạy agent (`ctrl-shift-n`), bấm `ctrl-shift-j`/`ctrl-shift-k` từ space kế bên, đọc field `space` của `herdr-app status` và `herdr-app shot`; lặp lại từ một space rỗng và từ tab chạy `nvim` |
| `AC-16` | Tab đang chiếu không có agent (ví dụ tab chạy `nvim`) thì dòng space của tab đó có nền `t.selected`, không dòng agent nào có nền. `focused().agent` trong trường hợp này trả về agent đầu danh sách, không được dùng làm dấu | chuyển sang tab không có agent, `herdr-app shot` đối chiếu dòng có nền với field `space` của `herdr-app status` |

## Quyết định

- Màu lấy từ `theme()`, không hardcode hex, để theme đổi thì sidebar đổi theo.
- Đóng/mở lưu theo id space trong shared state, không theo tên space (tên đổi được).
- Mod công bố thứ tự cây qua `setAgentOrder` để phím agent dùng chung thứ tự.
- Dòng gốc của space dùng `t.muted` cho mọi space. Dòng project đang được chiếu
  thêm nền `t.selected`; màu chữ của project giữ nguyên màu trạng thái.
- Không có heading, không có footer.
- `ctrl-shift-j/k` trong layout `mine` gọi `tree.next`/`tree.prev` (section `layout:mine`
  của `keys.json`), nên `agent.next/prev` ở section `global` chỉ còn dùng cho layout khác.
  Space không có agent là bước dừng; space có agent giữ nguyên thứ tự agent (AC-11).
- Dòng agent chỉ được tô khi agent đó có `tab` trùng `focused().tab`; nếu không, dòng
  space của `focused().space` được tô. Lý do: `focused().agent` vẫn trả về một agent
  (đầu danh sách) khi tab đang chiếu không có agent (AC-16).

## Câu hỏi mở

Không còn.
