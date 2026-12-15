---
name: project-workflow
description: Dùng khi bắt đầu một project mới, quay lại một project đang dở, không rõ project đang ở stage nào hay tiếp theo dùng skill/command nào, hoặc khi một việc đi qua nhiều stage, hoặc khi được yêu cầu kiểm tra project-ready (project sẵn sàng chưa, còn thiếu gì). Định tuyến tới đúng entry point theo artifact hiện có trong repo, kèm cổng dừng của từng stage. Bỏ qua với task đơn lẻ, bugfix, refactor không đổi hành vi, và sửa cơ khí.
---

# Project Workflow

Đây là bản đồ, không phải luật. Nó chỉ trả lời ba câu: project đang ở stage nào, vào bằng entry point nào, và dừng ở đâu. Nội dung và các bước cụ thể thuộc về entry point. Router sai thì sửa router; entry point không bao giờ sai vì router.

## Khi nào dùng

- Bắt đầu project mới, quay lại project sau khi gián đoạn, hoặc người dùng hỏi "tiếp theo làm gì", "đang ở đoạn nào", "dùng cái nào trước".
- Một việc đi qua nhiều stage và việc chọn từng entry point lặp lại.
- Không dùng cho task đơn lẻ, bugfix, refactor không đổi hành vi, sửa cơ khí. Việc đó xử lý thẳng, theo luật skip của chính skill liên quan.

## Định cỡ workflow

Trước khi vào bảng stage, đọc nhãn của project và trả lời ba câu hỏi định cỡ:

1. Làm trong một đợt ngồi rồi thôi, hay quay lại nhiều lần trong nhiều tuần?
2. Sai hoặc mất thì ai chịu: chỉ mình bạn, hay còn người khác, dữ liệu thật, hay tiền bạc?
3. Quyết định làm ra có sửa lại rẻ không, hay là kiến trúc và migration khó rút?

| Mức | Cách dùng stage |
| --- | --- |
| Ăn liền | Bỏ stage 2. Code và docs tối thiểu chạy thẳng. Spec rút còn vài dòng ngay trong lúc làm, không file spec riêng. `/verify` thay bằng chạy test hoặc kiểm tay và ghi kết quả vào commit |
| Thường | Đủ bảng dưới. Stage 2 chỉ khi project đi qua nhiều milestone |
| Nặng | Như mức thường, cộng các chốt bắt buộc: roadmap, `docs/rules.md` đầy đủ, `/verify` trước khi merge, audit project-ready trước khi đóng milestone |

Định cỡ lúc đầu hay lạc quan. Nâng cỡ ngay khi có tín hiệu: xuất hiện người dùng thật thứ hai hoặc dữ liệu thật phải giữ; đụng migration hay quyết định kiến trúc khó rút; kéo dài quá đợt thứ hai mà chưa xong, hoặc có người hay session khác bắt đầu làm vào.

Chặn chiều ngược lại: workflow nặng chỉ đáng khi có người đọc artifact trong tương lai xác định được, là bạn sau này, một agent mới, hay đồng đội. Không có người đọc đó thì cắt artifact, không giữ vì cho xứng tầm.

## Stage hiện tại đọc từ artifact

Stage hiện tại là stage sớm nhất mà artifact đầu ra của nó chưa đạt. Đọc repo trước khi kết luận, không hỏi trí nhớ của người dùng khi artifact đã trả lời được.

| Stage | Tín hiệu trong repo | Vào bằng | Tạo ra | Cổng dừng |
| --- | --- | --- | --- | --- |
| 0. Chất vấn ý tưởng | Chưa có `docs/story.md`, chưa có quyết định làm | `/new-project` (`commands/new-project.md`) | `docs/story.md`, nhãn sản phẩm/toy/dừng | Hỏi một lần trước khi sang `/init`; không tự chạy |
| 1. Setup | Có story hoặc ý tưởng đã chốt, chưa có `AGENTS.md` của project | `/init` (`commands/init.md`) | `AGENTS.md`, git, CI theo case phát hiện | Không |
| 2. Tương lai | Có `AGENTS.md` của project, chưa có `docs/roadmap.md`, project đi qua nhiều milestone | Skill `roadmap` | `docs/roadmap.md` với `MS-n` | Dàn ý duyệt, viết xong dừng lượt |
| 3. Một feature | Milestone hoặc feature chưa có spec; hoặc spec đang `draft` | Skill `spec-first` | Feature spec với `AC-n` | Dàn ý duyệt; viết xong dừng lượt, không lăn vào code cùng lượt |
| 3b. Implement | Spec đã `approved` | Implement 1:1 theo spec, không entry point mới | Code và test khớp từng `AC-n` | Gặp gap hoặc mâu thuẫn thì dừng, sửa spec trước |
| 4. Kiểm chứng | Spec đã `implemented`, hoặc có diff chưa kiểm chứng | `/verify` (`commands/verify.md`) trong session mới | Bảng AC và danh sách scope creep | Người kiểm không sửa, không commit |
| 5. Đóng milestone | `/verify` khớp, cổng thoát của milestone đạt | Quay về skill `roadmap` | Tick milestone, mở milestone kế tiếp vào chi tiết | Không |

Nhận biết stage là tín hiệu, không phải logic thay thế. Cách phân biệt new/review mode thuộc `/new-project`; cách phân biệt các case thuộc `/init`. Xung đột giữa bảng này và entry point thì entry point thắng.

Ba trường hợp đọc artifact hay sai nhất:

- Thiếu `docs/roadmap.md` không phải lỗi mặc định. Project một đợt ngắn bỏ qua stage 2, đi thẳng xuống stage 3. Chỉ lập roadmap khi thứ tự milestone quan trọng hoặc công việc sẽ gián đoạn.
- Có `docs/story.md` nhưng code đã lệch story thì quay lại stage 0 ở review mode. Story cũ không giữ project ở stage cũ.
- Spec `implemented` mà chưa `/verify` thì đang ở stage 4, dù milestone có vẻ xong. Chưa kiểm chứng thì chưa đóng milestone.

Repo không theo các convention artifact trên (không story, không roadmap, không spec tách file) thì bảng không đọc được. Nói thẳng là không xác định được stage, hỏi người dùng một câu, không bịa stage.

## Project-ready (audit, không phải stage)

Khi người dùng hỏi project sẵn sàng chưa, còn thiếu gì, hoặc yêu cầu audit trước khi đóng milestone hay merge nhánh lớn: đọc `references/project-ready.md` và chạy audit theo đó. Lượt audit chỉ báo cáo, không sửa file, và không tuyên bố ready khi thiếu bằng chứng. Việc gợi ý trong report trỏ về entry point của từng stage.

## Việc xuyên suốt, không phải stage

| Việc | Vào bằng | Khi nào |
| --- | --- | --- |
| Viết hoặc review doc bất kỳ | Skill `quality-docs` | Mọi lúc viết doc |
| Văn bản tiếng Anh kiểu LLM-speak | Skill `claudish` | Plan, issue body, văn bản tiếng Anh cần viết thẳng |
| Việc của hôm nay, block `Làm` và `Nghỉ` | Skill `nhen` | Khi người dùng nói về hôm nay hoặc block đang chạy |

Ba việc này chạy song song với mọi stage. Đừng biến chúng thành stage bắt buộc trong một project không cần.

## Bản đồ sở hữu

Mỗi thành phần có một nhà. Câu định nghĩa phạm vi nằm ở bảng này, không nằm trong từng skill.

| Thành phần | Nhà | Sở hữu |
| --- | --- | --- |
| Feature spec, `AC-n`, `UC-n` | `spec-first` | cấu trúc spec, vòng duyệt, acceptance criteria |
| `docs/roadmap.md`, `MS-n` | `roadmap` | thứ tự milestone, MVP, cổng thoát |
| Prose, format, rubric của mọi doc | `quality-docs` | luật câu, index docs, rubric theo loại |
| Tiếng Anh kiểu LLM | `claudish` | câu và từ tiếng Anh |
| Block hôm nay | `nhen` | block `Làm` và `Nghỉ` |
| Routing, định cỡ, audit | `project-workflow` | bảng stage, ba mức, project-ready |

## Luật

- Router chỉ trỏ path. Không chép luật, các bước, hay bảng của entry point vào đây. Thêm skill hoặc command mới thì cập nhật bảng này trong cùng thay đổi đó.
- Không tự qua cổng dừng. Các cổng ở stage 0 và stage 3 tồn tại vì người dùng phải duyệt ở đó; router giữ nguyên chúng, không làm đường tắt.
- Task đơn lẻ không qua router. Description của từng skill tự khớp cho việc lẻ; router chỉ thắng khi việc là project, stage, hoặc quay lại giữa chừng.
- Một luật, một nhà. `AGENTS.md` trỏ về skill này bằng một dòng; bảng stage chỉ sống ở đây.
- Audit project-ready theo `references/project-ready.md`. Nó không phải stage và không tự chạy mỗi lần quay lại project.
