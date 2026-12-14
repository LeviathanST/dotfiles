---
name: quality-docs
description: Dùng khi review một doc của project (ghi chú kiến trúc, ghi chú implementation, runbook, decision record, lesson file, mục README) hoặc khi viết một doc như vậy. Kiểm tra doc có đủ nội dung loại doc đó cần, theo đúng format của project, và đọc như người thật viết. Báo finding dưới dạng file:line kèm câu thay thế. Bỏ qua với changelog, API dump tự sinh, và comment inline.
---

# Quality Docs

Một doc tốt khi người chưa biết hệ thống đọc xong làm được ngay mà không cần hỏi. Skill này audit điều đó, và cung cấp cùng bộ luật lúc viết.

- Luật câu và chữ: `references/wording.md`.
- Rubric nội dung theo loại doc: `references/rubric-architecture.md`, `references/rubric-implementation.md`, `references/rubric-runbook.md`, `references/rubric-decision.md`, `references/rubric-lesson.md`, `references/rubric-roadmap.md`.
- Report mẫu: `references/example-report.md`.

## Hai chế độ

| Chế độ | Kích hoạt | Output |
| --- | --- | --- |
| Review | "kiểm doc này", "review docs", một doc được đưa ra để góp ý | Chỉ báo cáo. Không sửa gì trừ khi được yêu cầu. |
| Write | "viết doc", "cập nhật doc" | Doc, đã kiểm theo cùng rubric trước khi dừng. |

Không trộn hai chế độ trong một lượt. Báo cáo và sửa cùng lúc sẽ giấu đi câu nào bạn đã phán sai.

## Vòng lặp

1. Đọc `docs/index.md` và `AGENTS.md` của project. Format của project thắng ở chỗ nó chặt hơn các rubric này. Không có format của project thì rubric là sàn.
2. Đọc toàn bộ doc. Không bao giờ audit từ một mẫu.
3. Phân loại theo mục, không theo file. Runbook có đoạn mở đầu kiến trúc thì chịu hai rubric. Không chắc: mặc định dùng `rubric-implementation`, loại lỏng nhất.
4. Kiểm format, rẻ và làm trước: status trong frontmatter, một đoạn mục đích trong mười dòng đầu, phạm vi trong và ngoài, một entry trong docs index, link mở được, không bản sao thứ hai của bảng mà file khác sở hữu, và quét các đoạn văn trên 200 ký tự chứa từ ba quan hệ độc lập trở lên. Báo mỗi đoạn như vậy là `nên sửa` kèm bản thay thế dạng bullet.
5. Kiểm nội dung theo rubric của từng mục. Thiếu một mục chỉ là finding khi loại doc đó bắt buộc phải có. Không bịa yêu cầu cho doc không bao giờ nhận mình là loại đó.
6. Kiểm wording. Mỗi câu mơ hồ cần một câu thay thế, không phải một lời phàn nàn.
7. Xác minh mỗi finding bằng cách trích dòng. Không trích được thì bỏ.

## Định dạng

Sàn cho một doc của project sống thành file, trừ khi `AGENTS.md` của project nói khác.

- Một index ở `docs/index.md`, liệt kê mọi file docs và câu hỏi nó trả lời. Thêm, đổi tên, hay xoá file thì cập nhật index trong cùng lượt.
- Index là bản đồ, không phải luật. Nó không chép lại nội dung file nói gì.
- Không bản sao thứ hai của bảng index trong `AGENTS.md`. Luật giữ index luôn mới thuộc về đó; bảng thì không.

## Định dạng report

Mở đầu bằng số lượng: "không có lỗi chặn" hoặc "1 lỗi chặn, 3 nên sửa". Người đọc không phải tự suy ra.

| Mức | Dòng | Vấn đề | Sửa thành |
| --- | --- | --- | --- |
| `chặn` | `docs/queue.md:31` | "hệ thống sẽ retry": không nêu ai retry, mấy lần | "`PaymentWorker` retry 3 lần, backoff 2s, 4s, 8s" |
| `nên sửa` | `docs/queue.md:14` | thiếu mục "Biên và lỗi" | payload sai bị trả gì, log ở đâu |
| `nhỏ` | `docs/queue.md:8` | "nhằm mục đích" | "để" |

Mức độ:

- `chặn`: làm theo doc sẽ tạo hành động sai, hoặc không tạo hành động nào. Thiếu lệnh, thiếu điều kiện, một khẳng định mà code bác bỏ.
- `nên sửa`: thiếu một mục rubric bắt buộc, hoặc một câu mơ hồ chặn việc kiểm chứng.
- `nhỏ`: chữ đệm, lệch giọng, định dạng.

Trình bày tối đa 12 finding đầy đủ. Hơn thế thì liệt kê `path:line`, mỗi dòng một mục. Report không giới hạn sẽ bị bỏ qua.

## Skill này không kiểm được gì

- Sự thật. Nó kiểm tra doc có nêu lệnh sinh ra con số hay không, không kiểm tra con số đúng hay sai. Doc sai vẫn có thể rõ ràng hoàn hảo và đạt.
- Runtime. Doc mô tả hôm nay hay một kế hoạch chỉ là bằng chứng văn bản. Nghi ngờ: mở code, hoặc đánh dấu finding là "chưa xác minh".
- Format không tồn tại. Không có `docs/index.md`, không có convention của project: nói thẳng vậy. Không bịa một chuẩn rồi chấm theo chuẩn đó.

## Ranh giới

- `spec-first` sở hữu quy trình: cấu trúc spec, acceptance criteria, vòng lặp duyệt. Skill này sở hữu prose, kể cả prose trong spec. `spec-first` trỏ về đây cho wording và format.
- `roadmap` sở hữu thứ tự milestone, MVP, ID `MS-n`, và cổng thoát trong `docs/roadmap.md`. Skill này sở hữu prose qua `references/rubric-roadmap.md`. Chi tiết feature vẫn thuộc `spec-first`.
- `claudish` xử lý tiếng Anh LLM-speak. `references/wording.md` xử lý cấu trúc câu và mơ hồ tiếng Việt.
- Một luật, một nhà. Trùng lặp thấy ở hai file: sửa bản cũ hơn, không thêm bản thứ ba.

## Luật

- Chế độ Review không sửa gì trừ khi được yêu cầu.
- Mỗi finding mang một câu thay thế hoặc một hành động cụ thể. Không có thì finding là ý kiến; bỏ đi.
- Docs viết bằng tiếng Việt. Tên hàm, bảng, route, và lệnh giữ nguyên dạng tiếng Anh.
- Không chấm điểm. Điểm không nói được dòng nào cần sửa.
- Nội dung đã chốt là canonical. Nêu hành vi đã thống nhất mà không có dấu "đã quyết" hay "đã xong" và không có văn lịch sử. Bỏ mục đã trả lời khỏi danh sách câu hỏi mở trong cùng thay đổi ghi câu canonical và link decision record của nó.
- Giữ ba trạng thái tách riêng. Trạng thái quyết định sống trong decision record. Trạng thái triển khai và bằng chứng kiểm chứng sống trong header hoặc frontmatter của doc: trạng thái code, môi trường, cờ hay migration, và lệnh kiểm chứng kèm kết quả, môi trường, và ngày. Prose kể hành vi; nó không mang cả ba trạng thái nào.
