---
serve-purpose: Nội dung tối thiểu một lesson file phải có, để rule áp dụng được mà không cần biết tiền nhiệm.
---

# Rubric: lesson

Một lesson rút ra rule từ một sự cố, một lần lặp thiết kế hay một bài học mang từ nơi khác. Nó không kể lại biên niên của các phiên bản và tên gọi cũ. Người đọc không biết tiền nhiệm vẫn phải áp dụng được rule và kiểm được hậu quả nếu bỏ qua rule. Mục 1 đến 5 luôn phải có. Mục 6 chỉ áp dụng khi lesson được mang từ ngoài vào.

## Phải có

| # | Mục | Câu hỏi phải trả lời được | Ví dụ đạt |
|---|---|---|---|
| 1 | Rule | Lệnh khẳng định nào phải làm hoặc phải tránh, không nhắc tiền nhiệm | "Không gộp job khác SLO vào chung một worker pool" |
| 2 | Trigger | Điều kiện quan sát được nào khiến rule áp dụng | "email và payment dùng chung queue và worker pool" |
| 3 | Hậu quả nếu thiếu | Việc sai cụ thể nào xảy ra khi không áp dụng rule | "payment chờ sau job email chậm; độ trễ queue tăng theo lượng email tồn đọng" |
| 4 | Vì sao | Cơ chế khiến hậu quả xảy ra | "một job chậm giữ worker tới khi xong, job đứng sau không được xử lý dù chỉ cần vài giây" |
| 5 | Bằng chứng | File, lỗi, test, lệnh hoặc log nào kiểm được trigger và hậu quả | "log staging: payment chờ 18 phút trong lúc gửi email hàng loạt" |
| 6 | Nguồn | Chỉ khi mang lesson từ ngoài vào: sản phẩm nguồn, phiên bản hoặc link, ngày lấy. Nguồn nằm ở dòng provenance, không nằm trong câu rule | "Nguồn: Stripe Billing docs, truy cập 2026-12-14, mục retry webhook" |

## Ngoại lệ nêu tên

- Tên tiền nhiệm chỉ xuất hiện khi chính tiền nhiệm là chủ thể: decision record về việc thay tiền nhiệm, migration note của lần thay thế đó, hoặc postmortem của sự cố thuộc tiền nhiệm.
- Khi một idea lặp qua nhiều phiên bản với nhiều tên, không liệt kê các tên cũ trong lesson. Chỉ giữ trigger, hậu quả, cơ chế và bằng chứng còn kiểm được ở hiện tại.
- Sản phẩm ngoài chỉ được nêu ở dòng nguồn khi lesson được mang sang kèm trích dẫn. Không định nghĩa rule bằng đối chiếu kiểu "đừng làm như X".

## Lỗi hay gặp

- Mở đầu bằng tiểu sử ("bản đầu là...", "trước kia hệ thống dùng...") rồi mới rút rule. Đọc xong vẫn phải hỏi "thế hiện tại làm gì".
- Rule là khẩu hiệu không có trigger: "hãy cẩn thận khi đổi tên", "ưu tiên hiệu năng". Không xác định được khi nào rule áp dụng và khi nào vi phạm.
- Hậu quả chung chung: "gây lỗi", "khó bảo trì", "người dùng khó chịu". Không nói hành vi sai nào, ở đâu.
- Vì sao là thẩm quyền thay cho cơ chế: "vì đã từng gặp sự cố". Sự cố là bằng chứng, không thay cho nguyên nhân.
- Thiếu bằng chứng kiểm được. Không có trigger và hậu quả quan sát được thì lesson chỉ là ý kiến.

## Kiểm nhanh

Đưa rule cho người chưa biết hệ thống cũ. Họ phải nói được trigger nào sẽ gặp, hậu quả nào sẽ xảy ra nếu bỏ qua và bằng chứng nào để kiểm. Phải hỏi "bản cũ nào", "tên cũ là gì" nghĩa là lesson đang kể lịch sử thay vì đưa ra rule.
