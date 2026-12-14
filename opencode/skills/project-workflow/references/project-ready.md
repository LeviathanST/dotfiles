---
serve-purpose: Tiêu chí và format report khi audit project-ready bằng project-workflow.
---

# Project-ready: audit

Project-ready nghĩa là một phiên mới nhặt project lên làm tiếp được ngay, không phải hỏi lại context cơ bản, và không bị docs đánh lừa. Đây là ready-to-continue, không phải production-ready. Audit này là một chế độ của router, không phải stage.

Chạy audit khi người dùng hỏi project sẵn sàng chưa hay còn thiếu gì, hoặc khi được yêu cầu trước khi đóng milestone và trước merge nhánh lớn. Lượt audit chỉ báo cáo: không sửa file, không tự chạy các entry point trong bảng gợi ý.

## Tiêu chí

| # | Hạng mục | Đạt khi | Bằng chứng | Thiếu hoặc lệch thì vào |
| --- | --- | --- | --- | --- |
| 1 | Context và mục tiêu | `docs/story.md` đủ bốn mục: là gì, cho ai, điều gì đổi, `Stop if`; nội dung còn khớp code hiện tại | Đọc story và đối chiếu code, theo cách review mode của `/new-project` làm | `/new-project` review mode |
| 2 | Roadmap thật và được cập nhật | `docs/roadmap.md` tồn tại khi project nhiều milestone; milestone kế tiếp chi tiết, milestone sau một dòng kết quả; checkbox khớp trạng thái spec và `git log` theo `AC-n` | Đối chiếu ba chiều: checkbox, `status` của spec được trích, `git log --grep 'AC-n'` | Skill `roadmap`: lập lại kế hoạch hoặc đồng bộ |
| 3 | Docs đồng bộ và đúng format | `docs/index.md` đủ mọi file docs và link mở được; doc implementation khai ba trục trạng thái kèm bằng chứng kiểm chứng | Report của `quality-docs` ở Review mode trên index và các doc chính | `quality-docs` Review mode, sửa ở lượt sau |
| 4 | Rules và spec | `docs/rules.md` tồn tại nếu spec có trích `BR-n`; trạng thái spec khớp code; câu hỏi mở của từng spec còn hiện diện | Đọc spec và rules, đối chiếu `status` trong frontmatter | Skill `spec-first` |
| 5 | Build, test, CI | Các lệnh trong `AGENTS.md` của project chạy được ở lần kiểm gần nhất, có ghi kết quả và thời điểm; CI của nhánh chính, nếu có, không đỏ | Output lệnh vừa chạy trong lượt audit, hoặc link trạng thái CI | Chạy trực tiếp lệnh của project. Không có skill riêng cho việc này |
| 6 | Trạng thái repo | Không thay đổi chưa commit nào treo mà không rõ chủ đích; không secret bị tracked; trạng thái branch và PR đọc được | `git status` và `git branch` trong lượt audit | Skill `git-discipline` khi cần commit hoặc push |
| 7 | Câu hỏi mở và khoảng trống | Mọi `Câu hỏi mở` trong roadmap và spec được gom lại trong report; không gap nào bị giấu | Trích từ các mục câu hỏi mở hiện có | Entry point của nguồn chứa câu hỏi đó |
| 8 | Mức workflow khớp quy mô | Mức ăn liền/thường/nặng đang dùng khớp ba câu hỏi định cỡ hiện tại; quá nặng và quá nhẹ đều là lệch | Đối chiếu story và dấu hiệu nâng cỡ với stage và artifact đang tồn tại | Định cỡ lại theo `project-workflow`, rồi vào stage bị thiếu hoặc cắt artifact thừa |

Thiếu `docs/roadmap.md` ở mục 2 chỉ là lệch khi project đi qua nhiều milestone. Project một đợt ngắn đạt mục này bằng một câu rõ ràng: không cần roadmap vì phạm vi nằm gọn trong một spec duy nhất.

## Luật bằng chứng

- Mỗi hạng mục phải có `path:line` hoặc output lệnh kèm thời điểm. Có file không bằng file đúng.
- Không chạy được lệnh ở mục 5 thì ghi “chưa chạy”, không suy ra là xanh.
- Không tuyên bố ready khi còn hạng mục thiếu chưa có bằng chứng. Hạng mục lệch đã được ghi rõ trong report thì được tính là biết trước, không tính là đạt.

## Format report

Mở đầu một dòng verdict: "Project-ready: đạt" hoặc "Project-ready: chưa đạt, x thiếu, y lệch". Sau đó là bảng:

| Hạng mục | Trạng thái | Bằng chứng | Việc gợi ý |
| --- | --- | --- | --- |
| Roadmap | lệch | `docs/roadmap.md:12` tick `MS-1` nhưng spec còn `draft` | Đồng bộ theo skill `roadmap`, hoặc `/verify` spec trước |

Trạng thái chỉ dùng ba từ: `đạt`, `thiếu`, `lệch`. Cuối report là danh sách việc gợi ý xếp theo thứ tự stage của router, mỗi việc một entry point. Lượt audit dừng ở report; sửa thật thuộc lượt sau và qua cổng duyệt của từng entry point.
