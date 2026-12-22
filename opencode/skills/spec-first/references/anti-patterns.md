---
serve-purpose: Các lý do hay được dùng để bỏ qua spec, và các dấu hiệu một spec đang bị viết sai cách.
---

# Anti-patterns

## Ngụy biện hay gặp

| Ngụy biện | Thực tế |
| --- | --- |
| "Việc đơn giản, khỏi cần spec" | Spec hai dòng vẫn hơn không có spec. Acceptance criteria vẫn cần, vì đó là thứ duy nhất kiểm được sau khi code xong. |
| "Viết spec làm chậm" | 15 phút viết spec tránh vài giờ làm lại. Chậm là do spec mơ hồ, không phải do có spec. |
| "Code xong rồi viết docs cũng được" | Đó là mô tả code, không phải spec. Giá trị nằm ở chỗ làm rõ trước khi code. |
| "Yêu cầu rõ ràng rồi" | Yêu cầu rõ vẫn có giả định ngầm. Bước liệt kê assumptions tồn tại để chúng lộ ra. |
| "Requirements kiểu gì cũng đổi" | Vì thế spec là tài liệu sống: cập nhật trước khi implement, không phải sau. |
| "Mỗi thao tác nhỏ là một feature nên tách spec riêng" | Thao tác thuộc bề mặt đã có doc thì thêm `UC-n` và `AC-n` vào doc đó. Tách file làm vỡ bản đồ panel hoặc CLI. |

## Red flags trong lúc làm

- Viết docs mà không qua thảo luận và duyệt dàn ý.
- Viết spec xong tự chuyển sang code trong cùng lượt.
- Implement thứ không có trong spec.
- Dùng checkbox trong tài liệu. Ngoại lệ duy nhất là file roadmap.
- Tham chiếu phase trong docs module.
- Sửa migration đã chạy mà không cập nhật spec.
- Acceptance criteria không có cột "Cách kiểm".
- Tạo spec mới cho thao tác thuộc bề mặt đã có doc sở hữu.
- Thêm hoặc đổi tab, nút, lệnh mà không cập nhật mục bản đồ bề mặt của doc sở hữu.

## Nói cho rõ: ví dụ

Sai:

> File nộp được giữ lại, nén gzip, chỉ khi lượt còn sống.

Đúng:

> `content_import_run.source` (bytea, Postgres trên server) giữ mảng `items` đã serialize, nén gzip; có giá trị khi `status` là `pending` hoặc `failed`; xoá khi `status` là `applied` hoặc `rejected`.

Câu sai có bốn chỗ để đoán: "file nộp" là bảng nào, "được giữ lại" là giữ ở đâu, "lượt" là gì, và "còn sống" nghĩa là trạng thái nào. Câu đúng trả lời cả bốn bằng tên cột và giá trị cụ thể.

## Trước khi kết thúc

- Assumptions đã liệt kê và được xác nhận.
- Dàn ý đã được duyệt trước khi viết.
- Acceptance criteria ở dạng khẳng định, mỗi dòng có ID và cách kiểm.
- Mọi câu mới hoặc câu sửa đã qua phép thử một câu.
- Index ở `docs/index.md` đã cập nhật nếu thêm hoặc đổi tên file.
- Đã đọc `docs/index.md` và chọn đúng doc sở hữu; nếu là doc bề mặt thì hành vi mới đã nằm trong đúng mục màn, tab hoặc lệnh.
