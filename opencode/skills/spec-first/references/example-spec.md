---
serve-purpose: Đặc tả chức năng áp mã giảm giá ở bước thanh toán. Ví dụ mẫu cho khung feature spec.
status: approved
decided-by: chủ sản phẩm
decided-on: 2026-11-02
related-docs:
  - docs/rules.md
---

# Feature: Áp mã giảm giá ở thanh toán

## Mục tiêu

Người mua nhập một mã giảm giá ở bước thanh toán và thấy tổng tiền mới trước khi trả. Chức năng này tồn tại để chiến dịch khuyến mãi chạy được mà không cần sửa giá gốc của sản phẩm.

## Phạm vi

- Trong: nhập mã, kiểm tra tính hợp lệ, trừ tiền trên tổng đơn, xoá mã đã áp.
- Ngoài: áp nhiều mã cùng lúc, mã theo từng dòng hàng, mã tự động gợi ý, giao diện quản trị tạo mã.

## Mô hình dữ liệu (nếu có)

`discount_code`: `code` (duy nhất), `amount_off`, `expires_at`, `used_by_order` (null khi chưa dùng).

`order`: `subtotal`, `discount_applied`, `total` với `total = subtotal - discount_applied`.

## Luồng chính

`UC-1` Áp mã: người mua nhập `code` ở bước thanh toán, bấm áp. Hệ thống kiểm tra mã tồn tại, chưa hết hạn, chưa dùng. Hợp lệ thì `discount_applied` bằng `amount_off` và `total` giảm theo; không hợp lệ thì `total` không đổi và trả lỗi tương ứng.

`UC-2` Xoá mã: người mua bấm xoá. `discount_applied` về 0, `total` về `subtotal`, `quantity` của từng dòng hàng không đổi.

## Hợp đồng API / interface (nếu có)

`POST /api/cart/discount` với `{ code }`. Trả 200 kèm `{ total }`, hoặc 409 `DISCOUNT_USED`, hoặc 422 `DISCOUNT_EXPIRED`.

`DELETE /api/cart/discount` trả 200 kèm `{ total }`.

## Acceptance criteria

| ID | Điều kiện | Cách kiểm |
| --- | --- | --- |
| `AC-1` | Mã hợp lệ trừ đúng `amount_off` khỏi `total` | `DiscountTest#validCodeAppliesAmount` |
| `AC-2` | Mã đã dùng trả 409 và `total` không đổi `(BR-2)` | `DiscountTest#usedCodeRejected` |
| `AC-3` | Mã hết hạn trả 422, body chứa `expires_at` | `curl -X POST /api/cart/discount -d '{"code":"TET2025"}'` |
| `AC-4` | Xoá mã đưa `total` về `subtotal`, `quantity` không đổi | `DiscountTest#removeRestoresTotal` |
| `AC-5` | Áp mã thứ hai khi đã có mã trả 409 `(BR-2)` | `DiscountTest#secondCodeRejected` |

## Câu hỏi mở

Mã giảm giá có áp cho phí vận chuyển hay chỉ áp cho `subtotal`? Chưa quyết, nên hiện tại chỉ áp cho `subtotal`.
