---
serve-purpose: Nội dung tối thiểu một doc kiến trúc phải có, và các lỗi hay gặp.
---

# Rubric: doc kiến trúc

Doc kiến trúc trả lời "hình dạng này là gì và vì sao". Nó không trả lời "làm sao chạy".

## Phải có

| # | Mục | Câu hỏi phải trả lời được | Ví dụ đạt |
|---|---|---|---|
| 1 | Ranh giới | Cái gì thuộc thành phần này, cái gì không | "`billing` sở hữu bảng `invoices`; không đọc bảng của `auth`" |
| 2 | Phụ thuộc | Ai gọi ai, hướng nào, qua kênh nào | "`api` gọi `billing` qua `POST /invoices`; `billing` phát `invoice.paid` lên stream `events`" |
| 3 | Dữ liệu | Bảng nào thuộc sở hữu, ai ghi, ai chỉ đọc | "chỉ `billing` ghi `invoices`; `reporting` đọc qua view `v_invoices`" |
| 4 | Vì sao hình dạng này | Ràng buộc nào dẫn tới thiết kế | "tách `billing` vì chu kỳ deploy theo giá khác chu kỳ của `api`" |
| 5 | Điều gì vỡ | Failure mode khi tải tăng, khi dependency chết | "`billing` chết thì `api` trả 503 sau timeout 2s, không queue lại" |
| 6 | Điểm vào code | File hoặc package để đọc tiếp | "`src/billing/main.ts`, khởi tạo trong `createBilling()`" |
| 7 | Cố tình không làm | Giới hạn phạm vi hiện tại | "chưa hỗ trợ nhiều loại tiền tệ" |

## Lỗi hay gặp

- Sơ đồ có mũi tên nhưng không nói mũi tên nghĩa là gì: gọi đồng bộ, event, hay chung một DB.
- Liệt kê công nghệ thay cho lý do. "Dùng Kafka" không phải kiến trúc; "dùng Kafka vì cần replay 7 ngày" mới là.
- Tên trừu tượng: "service", "layer", "module" mà không có tên thật.
- Không nêu bảng dữ liệu, nên không ai biết ai được ghi.
- Trộn hướng dẫn cài đặt vào doc kiến trúc. Cài đặt thuộc runbook.
- Kể lại lịch sử ("ban đầu là monolith"). Chỉ giữ ràng buộc còn hiệu lực.
- Giữ marker "đã quyết", "đã xử lý" hay "chưa triển khai" trong đoạn mô tả hành vi, hoặc giữ câu hỏi đã có trả lời trong danh sách câu hỏi mở. Câu trả lời chuyển thành hành vi canonical kèm link ADR; danh sách mở chỉ giữ câu chưa trả lời.
- Định nghĩa ranh giới bằng so sánh với sản phẩm ngoài ("không giống X", "tốt hơn Y"). Viết ranh giới theo mục đích: thành phần này sở hữu và không sở hữu việc gì.

## Kiểm nhanh

Đưa doc cho người mới rồi hỏi: "thành phần này ghi bảng nào, ai được đọc?". Trả lời được là đủ. Trả lời "chắc là qua API" nghĩa là thiếu mục 2 và 3.
