---
serve-purpose: Nội dung tối thiểu một runbook phải có, để người trực làm được lúc 3 giờ sáng.
---

# Rubric: runbook

Runbook viết cho người đang vội và đang sợ. Mỗi bước phải chép ra chạy được, không phải suy luận.

## Phải có

| # | Mục | Câu hỏi phải trả lời được | Ví dụ đạt |
|---|---|---|---|
| 1 | Khi nào | Thời điểm chạy, ai chạy, mất bao lâu | "khi queue `payments` sau 10 phút; on-call chạy; khoảng 15 phút" |
| 2 | Chuẩn bị | Quyền, biến môi trường, backup, thư mục làm việc | "cần role `deployer`; đứng ở `/srv/app`; lấy token bằng `op read ...`" |
| 3 | Từng bước | Lệnh copy nguyên văn, đánh số, kết quả mong đợi từng bước | "1. `make deploy`; chờ tới khi log có `listening on :8080`" |
| 4 | Thành công | Output cụ thể hoặc câu query chứng minh | "`select count(*) from payments where status='pending'` trả dưới 100" |
| 5 | Rollback | Lệnh, và điều kiện kích hoạt | "quá 5 phút chưa có `listening`: chạy `make rollback`" |
| 6 | Khi hỏng | Triệu chứng, nguyên nhân thường gặp, việc làm | "`connection refused`: Postgres chưa lên, chờ 30s rồi thử lại" |
| 7 | Báo ai | Người hoặc kênh, kèm mức độ | "treo quá 20 phút: gọi `#inc-payments` và trực hạ tầng" |

## Lỗi hay gặp

- "Chạy script deploy" mà không nêu đường dẫn.
- Bước phụ thuộc thứ tự nhưng không đánh số.
- "Restore backup" không nêu backup nào, ở đâu, bản nào.
- Không có thời gian ước tính, nên người trực không phân biệt được chậm với treo.
- Lệnh dạng giả: `<your-token>` mà không nói lấy ở đâu.
- Rollback giả định chưa có migration mới chạy.
- Viết ở thể bị động: "backup cần được tạo" thay vì "chạy `pg_dump`".

## Kiểm nhanh

Đưa runbook cho người chưa từng trực. Họ chạy được tới bước cuối mà không hỏi gì là đạt. Hỏi "backup nào" hoặc "chờ bao lâu" nghĩa là thiếu mục 2 và 5.
