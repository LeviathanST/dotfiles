---
serve-purpose: Nội dung tối thiểu một decision record (ADR) phải có.
---

# Rubric: decision record

Một decision record tồn tại để sáu tháng sau có người hỏi "sao lại thế này" và tìm được câu trả lời mà không phải đoán. Không có lựa chọn bị loại nghĩa là chưa từng có quyết định, chỉ có một việc đã xảy ra.

## Phải có

| # | Mục | Câu hỏi phải trả lời được | Ví dụ đạt |
| --- | --- | --- | --- |
| 1 | Quyết định | Một câu khẳng định, không phải chủ đề | "Dùng Postgres advisory lock cho job thanh toán, không dùng Redis lock" |
| 2 | Ngày và người | Ai quyết, khi nào | "2026-11-30, nhóm backend" |
| 3 | Bối cảnh | Ràng buộc dẫn tới quyết định | "hai worker chạy song song gây ghi trùng; Redis không nằm trong SLO" |
| 4 | Lựa chọn bị loại | Từng lựa chọn và lý do loại | "Redis lock: thêm dependency mới ngoài SLO; bỏ" |
| 5 | Hệ quả | Cái gì dễ hơn, cái gì khó hơn, nợ gì được nhận | "lock theo connection; không chặn được khi Postgres chết, chấp nhận" |
| 6 | Khi nào xem lại | Điều kiện cụ thể khiến quyết định này sai | "xem lại khi có hơn 50 job đồng thời" |
| 7 | Trạng thái | `proposed` / `accepted` / `superseded by <link>` | "accepted; bị thay bởi ADR-14" |

## Lỗi hay gặp

- Viết sau khi code xong để hợp thức hoá. Dấu hiệu: không có lựa chọn nào bị loại.
- Tiêu đề là chủ đề ("Về việc locking") thay vì quyết định.
- "Sẽ xem lại khi cần". Đó không phải điều kiện, nên không bao giờ xem lại.
- Không nêu hệ quả tiêu cực. Mọi quyết định thật đều có giá; record không có giá là record không trung thực.
- Trộn nhiều quyết định vào một file, nên không cái nào superseded riêng được.
- Sửa record cũ thay vì viết record mới và đánh dấu cũ là superseded.
- Không nêu tên lựa chọn bị loại. Rule chỉ nêu sản phẩm ngoài khi cần áp cho narrative; ADR phải giữ tên và lý do loại từng lựa chọn để người đọc sau kiểm lại được quyết định. Nếu lựa chọn bị loại là tiền nhiệm của hệ thống, nêu tiền nhiệm đầy đủ ở đây hoặc trong migration note của chính quyết định thay thế đó.

## Kiểm nhanh

Đọc mục 1 và mục 6. Nếu mục 6 không phải một điều kiện đo được, record này sẽ nằm im và bị vi phạm mà không ai biết.
