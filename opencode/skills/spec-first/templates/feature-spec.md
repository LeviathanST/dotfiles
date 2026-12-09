---
serve-purpose: <một câu, tài liệu này trả lời câu hỏi gì>
status: draft
# decided-by: <tên người chốt>        chỉ điền khi spec đã chốt
# decided-on: <YYYY-MM-DD>
# updated-on: <YYYY-MM-DD>            khi nội dung đổi sau ngày chốt
# related-docs:                       mỗi mục một dòng, path từ gốc repo, phải tồn tại
#   - <path/tới/docs/liên/quan.md>
---

# Feature: <tên chức năng>

## Mục tiêu

<một đoạn văn: chức năng này tồn tại để làm gì, cho ai>

## Phạm vi

- Trong: <chức năng này làm những gì>
- Ngoài: <chức năng này cố ý không làm gì. Danh sách này chặn scope creep>

## Mô hình dữ liệu (nếu có)

<thực thể, trường, quan hệ ở mức nghiệp vụ; trỏ sang spec kỹ thuật nếu có>

## Luồng chính

<từng bước người dùng đi qua, kèm trạng thái lỗi. Nhiều luồng thì đánh `UC-n`>

## Hợp đồng API / interface (nếu có)

<endpoint, input, output, hoặc trỏ sang spec kỹ thuật của module>

## Acceptance criteria

| ID | Điều kiện | Cách kiểm |
| --- | --- | --- |
| `AC-1` | <điều kiện> | <tên test, lệnh, hoặc bước thủ công có input> |
| `AC-2` | <điều kiện> `(BR-n)` | <cách kiểm> |

## Câu hỏi mở

<điều chưa quyết, ghi rõ để không tự chốt khi implement>
