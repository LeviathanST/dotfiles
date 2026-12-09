---
status: implemented
owner: leviathanst
---

# Pixel toast

`mods/pixel-toast` thay mod `toast` của Herdr để mọi notification (agent cần bạn,
agent xong, update) có hình pixel: nền lưới 24px hiện theo sóng, khung 8px có con rắn
chạy vòng ăn thức ăn, nội dung gọn hai dòng. Mockup đã duyệt: `/tmp/opencode/toast-mockup.html`.

## Phạm vi

Trong phạm vi:

- `mods/pixel-toast/` (clone từ `toast`), `mod.json` có overlay 432×96 để mở thử bằng
  `mod.open`.
- `layouts/mine.json`: root thêm `"toast": "pixel-toast"`.
- Ghi chú trong `AGENTS.local.md`.

Ngoài phạm vi:

- Âm thanh (`settings.json` sounds) và thời gian tự tắt (app quyết định qua `props().timeout`).
- Chamfer 8px của mockup: mod không cắt được hình, nên toast thật có góc vuông.
- Hiệu ứng khi biến mất: app đóng overlay, mod không kịp vẽ sóng ngược.
- Layout `main`, `terminals`, `win98`.

## Bảng nghiệm thu

| ID | Điều kiện | Cách kiểm |
|---|---|---|
| `AC-1` | Root `layouts/mine.json` có `"toast": "pixel-toast"`, không sinh `layout.error` | `python3 -c` đọc `layouts/mine.json`; `ls layout.error` |
| `AC-2` | Mod qua `herdr-app check`, không lỗi trong `status` | `herdr-app check mods/pixel-toast`; `herdr-app status` |
| `AC-3` | Notification thật hiện với lưới, khung 8px, tiêu đề 15px, thân 13px, dấu level bên trái | để một agent báo blocked, `herdr-app shot` |
| `AC-4` | Lưới hiện dần theo `cột × 10ms + dòng × 18ms`, nội dung hiện sau 620ms | `herdr-app shot` ở 0.5s và 1.5s |
| `AC-5` | Khung có một vệt sáng chạy vòng, đuôi 5 đến 10, một pixel cam là thức ăn; đầu chạm thì thức ăn nhảy chỗ khác, đuôi không dài thêm | xem hai ảnh cách nhau ~1s |
| `AC-6` | Bấm vào toast chạy `action` rồi đóng overlay | bấm, đọc `herdr-app status` |

## Quyết định

- Góc vuông, không chamfer: `gpui-kit` không có clip-path hay mask hình.
- Một `cx.timer.every(40)` cho cả sóng lưới, con rắn và độ mờ nội dung, vì `loop()` chỉ
  chạy from→to và không có delay nên không tạo được đuôi rắn. Cái giá: cửa sổ vẽ lại
  ~25 lần/giây trong suốt thời gian toast sống, khoảng 4 giây.
- Lưới 24px, khung 8px, đuôi random 5..10 mỗi lần hiện, `PIXEL_AT = 620ms`.
- Thức ăn đặt trước đầu ít nhất `đuôi + 2` ô, ăn xong chọn lại phía trước.
