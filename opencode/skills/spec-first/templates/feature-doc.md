---
serve-purpose: <một câu, bề mặt này là gì và tài liệu trả lời câu hỏi gì>
status: draft
# decided-by: <tên người chốt>        chỉ điền khi spec đã chốt
# decided-on: <YYYY-MM-DD>
# updated-on: <YYYY-MM-DD>            khi nội dung đổi sau ngày chốt
# related-docs:                       mỗi mục một dòng, path từ gốc repo, phải tồn tại
#   - <path/tới/docs/liên/quan.md>
---

# Feature: <tên bề mặt>

## Mục tiêu

<một đoạn: bề mặt này dùng để làm gì, cho ai>

## Phạm vi

- Trong: <các màn, tab, lệnh hoặc hành vi thuộc bề mặt>
- Ngoài: <phần cố ý không làm>

## Mô hình dữ liệu

<thực thể hoặc trường thay đổi; trỏ doc schema sở hữu thay vì chép cả bảng>

## Cấu trúc bề mặt

<với panel: từng màn, từng tab và thông tin hiển thị. Với CLI: từng lệnh và output. Với protocol: từng message>

## Luật sửa dữ liệu

<ai sửa được gì, điều kiện, lỗi, journal. Hoặc "bề mặt chỉ đọc" nếu không có thao tác sửa>

## Hợp đồng API / interface

<route, input, output, quyền; trỏ doc sở hữu nếu có>

## Acceptance criteria

| ID | Điều kiện | Cách kiểm |
| --- | --- | --- |
| `AC-1` | <điều kiện> | <tên test, lệnh, hoặc bước thủ công có input> |

## Câu hỏi mở

<điều chưa quyết, ghi rõ để không tự chốt khi implement>
