---
serve-purpose: Nội dung tối thiểu một feature doc mô tả bề mặt sống phải có.
---

# Rubric: feature doc

Feature doc trả lời "bề mặt này gồm gì, hiện thông tin gì, human sửa được gì, sửa xong ghi ở đâu". Nó sở hữu bản đồ của một bề mặt sống như panel, CLI hay protocol. Nó không sở hữu luật chuyển trạng thái hay schema chi tiết của module khác; trích dẫn doc sở hữu.

## Phải có

| # | Mục | Câu hỏi phải trả lời được | Ví dụ đạt |
| --- | --- | --- | --- |
| 1 | Mục đích | Bề mặt này dùng để làm gì, cho ai | "panel local để human xem brief, run, journal và sửa dữ liệu" |
| 2 | Phạm vi | Cái gì ở trong, cái gì cố ý ngoài | "trong: màn brief và run; ngoài: trang quản lý project" |
| 3 | Bản đồ bề mặt | Màn, tab, lệnh hoặc resource nào; mỗi mục hiển thị trường nào, lấy từ đâu | "tab Tiêu chí hiện code, text, group, state, evidence, reason; dữ liệu từ `GET /api/briefs/:id`" |
| 4 | Luật sửa | Ai sửa được trường nào, điều kiện gì, lỗi gì, journal nào | "human sửa verify cần reason; thiếu trả `reason_required`; ghi `verify_changed` origin human" |
| 5 | Hợp đồng API | Route, input, output, quyền, trỏ doc sở hữu nếu có | "`POST /api/verify/:id/edit` human-only, body `{ text, group, reason }`" |
| 6 | Dữ liệu | Chỉ nêu thay đổi thuộc feature; bảng và trường đầy đủ link tới doc schema | "`projects.name` thêm ở migration v5; chi tiết bảng ở `docs/specs/store-schema.md`" |
| 7 | Acceptance criteria | Mỗi hành vi có `AC-n` ổn định, có cách kiểm | "`AC-5`: thiếu reason trả `reason_required`, không ghi journal; `bun test test/state/panel-edit.test.ts`" |
| 8 | Mở rộng | Thao tác mới của bề mặt này thêm vào đâu, không tách file nào | "thao tác panel mới thêm `UC-n` và `AC-n` số kế tiếp vào file này" |
| 9 | Trạng thái | Doc chỉ nhận `implemented` khi mọi AC trong doc đã được verify; thêm `UC` hoặc `AC` chưa xong thì đặt `draft` | "`status: implemented`; thêm `AC-13` cho nút mới thì đổi `status: draft` đến khi `AC-13` pass" |

## Lỗi hay gặp

- Tách mỗi thao tác nhỏ của cùng một màn thành một spec riêng. Bản đồ bề mặt bị vỡ.
- Liệt kê tab nhưng không nói tab hiển thị gì, lấy từ route nào.
- Có nút sửa mà không nói ai sửa được, reason có bắt buộc không, lỗi trả gì, journal nào.
- Chép schema hoặc luật chuyển trạng thái từ doc sở hữu sang. Chép rồi sẽ lệch.
- Bảng acceptance không có cột `Cách kiểm`, hoặc đánh số lại khi thêm dòng mới.
- Thêm bề mặt hoặc tab mới mà không cập nhật mục Bản đồ bề mặt.
- Dùng doc này thay cho quyết định kiến trúc. Vì sao chọn shape nằm ở decision record.

## Kiểm nhanh

Đưa doc cho người mới rồi hỏi: "mở panel, thấy tab này ở đâu, sửa trường này bằng cách nào, sửa xong journal ghi gì?". Trả lời được từ doc là đủ. Phải mở code nghĩa là thiếu mục 3 hoặc 4.
