---
name: spec-first
description: Dùng khi một thay đổi làm đổi hành vi: feature mới, flow mới hoặc viết lại, API hoặc hợp đồng dữ liệu đổi, hoặc business rule mới hay đổi. Biến thảo luận thành feature spec hoặc cập nhật feature doc sở hữu bề mặt, được người dùng duyệt trước khi có code, và giữ code map 1:1 với acceptance criteria đánh số. Bỏ qua với typo, format, refactor không đổi hành vi, nâng dependency, và sửa docs thuần.
---

# Spec-first

Spec là bề mặt review. Người dùng không audit được code từng dòng; họ audit được một bảng. Mọi thứ ở đây tồn tại để giữ bảng đó nhỏ và đúng.

- Skeleton để chép: `templates/feature-spec.md` cho thay đổi độc lập, `templates/feature-doc.md` cho bề mặt sống. Chép file, không chép lại từ trí nhớ.
- Ví dụ mẫu: `references/example-spec.md` và `references/anti-patterns.md`.

## Khi nào áp dụng

- Feature mới, flow mới hoặc viết lại, API hoặc hợp đồng dữ liệu đổi, business rule mới hoặc đổi.
- Không phải việc này: typo, format, refactor không đổi hành vi, nâng dependency, sửa docs thuần. Những việc đó vẫn phải giữ nguyên nghĩa.
- Không chắc: hỏi một câu kèm lựa chọn.

## Chọn doc sở hữu

1. Đọc `docs/index.md` trước khi chọn chỗ viết.
2. Nếu thay đổi thuộc bề mặt đã có doc (panel, CLI, protocol, một màn, một lệnh): sửa doc đó, thêm `UC-n` và `AC-n` với số kế tiếp, không tạo file mới.
3. Chỉ tạo `docs/specs/<change>.md` khi thay đổi độc lập, không thuộc bề mặt nào. Tạo `docs/features/<surface>.md` khi đó là bề mặt mới sẽ tích nhiều hành vi.
4. Không rõ doc sở hữu: hỏi người dùng một câu kèm lựa chọn.

## Ba loại ID

| ID | Phạm vi | Sống ở | Ví dụ |
| --- | --- | --- | --- |
| `BR-n` | toàn sản phẩm | `docs/rules.md` | `BR-4: Email là duy nhất trên toàn hệ thống` |
| `AC-n` | một hành vi | bảng acceptance của doc sở hữu | `AC-2: Lọc theo cấp độ trả về đúng số kết quả` |
| `UC-n` | một flow | doc sở hữu, chỉ khi có hơn một flow | `UC-3: Người chưa đăng nhập mở link chia sẻ` |

Business rule không bao giờ sống trong một feature spec hay feature doc. Nó đúng xuyên nhiều feature, nên có một nhà ở `docs/rules.md` và các feature trích nó dưới dạng `(BR-4)`. Một rule chôn trong spec của một màn hình sẽ bị màn hình thứ hai vi phạm, và không ai phát hiện.

ID ổn định. Không bao giờ đánh số lại. Chỉ xoá một rule khi không còn gì trích tới nó, và nói rõ những commit nào đã trích nó.

## Bảng acceptance

| ID | Điều kiện | Cách kiểm |
| --- | --- | --- |
| `AC-1` | Đăng ký với email đã tồn tại trả 409 | `AuthTest#duplicateEmail` |

- Điều kiện là một ràng buộc ở thì hiện tại, kiểm được bởi người không biết code.
- Cách kiểm là tên test, một lệnh, hoặc bước thủ công chính xác kèm input. Không điền được nghĩa là criterion chưa tồn tại. Nói thẳng vậy; đừng viết dòng mơ hồ.
- Không checkbox trong docs. Checklist thuộc về PR hoặc issue.

## Vòng lặp

1. Đọc `docs/index.md`, chọn doc sở hữu. Thảo luận, chưa viết gì.
2. Liệt kê assumptions, đánh số. Mời người dùng sửa.
3. Trình dàn ý: các mục, ý của từng mục, và việc cố ý để ngoài. Chờ duyệt.
4. Viết. Dừng ở cuối lượt. Duyệt và bước tiếp theo diễn ra ở lượt sau; không bao giờ lăn vào code cùng lượt.
5. Implement 1:1 với spec. Không feature, flow, hay hành vi nào spec không nêu. Gap hoặc mâu thuẫn: dừng, hỏi, sửa spec trước.
6. Converge: chạy `/verify` trong session mới. Nó map diff tới AC ID và nêu mọi thay đổi không được yêu cầu.
7. Ghi lại: commit subject trích AC ID nó thỏa. `git log --grep 'AC-12'` khi đó là bản ghi implementation. Không file changelog riêng.

## Một doc phải có gì

- Một đoạn: cái này là gì và vì sao nó tồn tại, cho ai.
- Phạm vi: cái gì ở trong, và nêu rõ cái gì ở ngoài. Danh sách ngoài là thứ chặn scope creep. Danh sách rỗng nghĩa là feature không biên.
- Bảng acceptance.
- Doc bề mặt: thêm hành vi mới vào đúng bề mặt; bảng acceptance chỉ thêm dòng mới với số kế tiếp, không đánh số lại hay xóa AC đã triển khai.
- Câu hỏi mở, viết xuống để chúng không bị quyết lặng lẽ trong lúc implement.
- Status trong frontmatter: `draft` / `approved` / `implemented`.

## Viết spec

Cấu trúc, ID, và vòng lặp duyệt là việc của skill này. Chữ viết không phải.

Load skill `quality-docs` trước khi viết prose. Không chép luật của nó vào đây.

Sửa cơ khí (chính tả, định dạng) chỉ cần giữ nguyên nghĩa; sửa nội dung phải qua các luật đó.

## Giới hạn trung thực

- Một spec người dùng duyệt mà không đọc còn tệ hơn không có spec: nó rửa quyết định của agent thành của người dùng. Giữ bảng acceptance trong một màn hình. Không vừa thì tách theo bề mặt hoặc nhóm flow, không tách từng thao tác nhỏ của cùng bề mặt.
- `/verify` chứng minh bằng chứng tồn tại, không chứng minh hành vi đúng.
- Nếu cùng một agent viết cả spec lẫn test của nó, một cách hiểu sai sẽ pass cả hai. Cách phòng rẻ nhất là người dùng sửa cột Cách kiểm trước khi duyệt.

## Luật

- Không bao giờ viết rule, flow, hay con số nào người dùng chưa đồng ý.
- Sửa cơ khí (typo, format) bỏ qua quy trình này và phải giữ nguyên nghĩa.
- Không lặp lại điều `AGENTS.md` đã nói. Một luật, một nhà.
- Tiếng Việt cho docs và thảo luận; tiếng Anh cho code identifier và commit subject.
