---
serve-purpose: Một report hoàn chỉnh, để copy đúng hình dạng và đúng cách chia mức độ.
---

# Ví dụ report

Input: `docs/queue.md`, doc implementation cho hàng đợi thanh toán, 60 dòng.

## Report

Không có lỗi chặn. 2 mục nên sửa, 2 mục nhỏ.

| Mức | Dòng | Vấn đề | Sửa thành |
|---|---|---|---|
| `nên sửa` | `docs/queue.md:14` | thiếu mục "Biên và lỗi": không nói payload sai thì làm gì | "payload thiếu `order_id` bị trả `400 invalid_payload`, không vào queue, log `warn` kèm `request_id`" |
| `nên sửa` | `docs/queue.md:31` | "hệ thống sẽ retry": không nêu ai retry, mấy lần, cách nào | "`PaymentWorker` retry 3 lần, backoff 2s, 4s, 8s; hết lượt thì ghi `payments.status = 'failed'`" |
| `nhỏ` | `docs/queue.md:8` | "nhằm mục đích giảm tải": danh từ hoá | "để giảm tải" |
| `nhỏ` | `docs/queue.md:52` | "một số trường hợp" không kiểm được | "khi `amount > 10000000`, worker chuyển sang queue `payments_large`" |

Đã kiểm:

- Format: có `status: implemented`, mục đích ở dòng 3, index có entry, link tới `docs/payments.md` mở được.
- Rubric implementation: thiếu mục 4 và 5, có mục 6 là `go test ./payments`.
- Wording: hai câu mơ hồ, đã ghi ở trên.

## Vì sao dòng 14 và 31 là `nên sửa`, không phải `nhỏ`

Cả hai là chỗ người đọc sẽ làm sai. Ai viết consumer thứ hai cần biết retry do worker làm để không retry lần nữa; thiếu câu đó thì hệ quả là ghi trùng. Câu mơ hồ ở chỗ đó gây lỗi thật, không chỉ xấu câu. Dòng 8 và 52 chỉ làm câu nặng hơn, người đọc vẫn làm đúng.

## Ghi chú

Không tìm thấy lệnh sinh ra con số "khoảng 2.000 job mỗi phút" ở dòng 44. Mark là "chưa xác minh", không mark là sai: số có thể đúng, nhưng doc không chứng minh được.
