---
serve-purpose: Nội dung tối thiểu một doc implementation phải có.
---

# Rubric: doc implementation

Doc implementation trả lời "cái này chạy thế nào, hôm nay". Không phải kế hoạch, không phải kiến trúc tổng thể.

## Phải có

| # | Mục | Câu hỏi phải trả lời được | Ví dụ đạt |
|---|---|---|---|
| 1 | Mục đích | Giải quyết gì, cho ai | một đoạn, không phải danh sách tính năng |
| 2 | Trạng thái | Chạy chưa, cờ nào bật, migration nào đã chạy, môi trường nào | "`feature.payments` bật ở staging; migration `0042` đã chạy prod ngày 2026-11-30" |
| 3 | Luồng chính | Bước 1..n, mỗi bước có tên hàm, route, hoặc bảng | "`POST /orders` ghi `orders`, phát `order.created`, `PaymentWorker` nhận" |
| 4 | Biên và lỗi | Input nào bị từ chối, trả gì, log ở đâu, mã lỗi | "thiếu `order_id`: `400 invalid_payload`, không vào queue, log `warn` kèm `request_id`" |
| 5 | Thay đổi dữ liệu | Bảng, cột, kiểu, ai ghi, khi nào | "`payments.status` thêm giá trị `failed`; chỉ `PaymentWorker` ghi" |
| 6 | Cách kiểm | Tên test hoặc lệnh chạy được | `go test ./payments -run TestRetry` |
| 7 | Ngoài phạm vi | Cái gì cố tình chưa làm | "chưa retry qua ngày; payload quá hạn bị bỏ" |

## Lỗi hay gặp

- Tường thuật lại code từng dòng. Doc giải thích ý định; câu lệnh đã tự giải thích câu lệnh.
- Dán 40 dòng code thay cho một câu. Code block chỉ để chỉ chỗ khó, không để thay lời.
- "Xử lý lỗi đầy đủ". Lỗi nào, trả mã gì, ai nhận.
- Trạng thái mơ hồ: "đã implement" mà không nói migration hay cờ nào đã chạy.
- Số liệu không kèm lệnh sinh ra.
- Trộn kế hoạch tương lai vào mô tả hiện tại mà không đánh dấu.

## Kiểm nhanh

Chạy mục 6. Lệnh không chạy được hoặc không tồn tại nghĩa là doc sai ở chỗ quan trọng nhất.
