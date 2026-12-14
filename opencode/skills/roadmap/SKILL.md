---
name: roadmap
description: Dùng khi bắt đầu hoặc lập lại kế hoạch cho một project kéo dài qua nhiều milestone, khi định nghĩa MVP, khi sắp xếp thứ tự milestone, hoặc khi quyết định làm tiếp việc gì. Biến tương lai thành docs/roadmap.md với ID MS-n ổn định, mỗi milestone một kết quả và một cổng thoát. Bỏ qua với một feature đơn lẻ (spec-first sở hữu việc đó), bugfix, refactor không đổi hành vi, và project kết thúc trong một đợt ngắn.
---

# Roadmap

Roadmap sở hữu thứ tự và điều kiện kết thúc. Nó không phải lịch trình, không phải backlog. Milestone nào không nói được bằng chứng gì chứng minh nó xong thì đó là mong muốn được đánh số.

- Skeleton để chép: `templates/roadmap.md`. Chép file, không chép lại từ trí nhớ.

## Khi nào áp dụng

- Project sẽ đi qua nhiều milestone, thứ tự giữa chúng quan trọng, hoặc công việc sẽ gián đoạn rồi làm tiếp sau.
- Định nghĩa MVP: milestone đầu tiên có cổng thoát chứng minh được giá trị lõi cho một người dùng có tên.
- Lập lại kế hoạch: đổi thứ tự, bỏ milestone, hoặc đưa milestone kế tiếp vào chi tiết.
- Người dùng hỏi rõ: "roadmap", "MVP gồm gì", "làm tiếp cái gì", "project đi qua những giai đoạn nào".
- Không phải việc này: một feature (đó là `spec-first`), bugfix, refactor không đổi hành vi, sửa cơ khí. Project kết thúc trong một đợt ngắn không cần file roadmap.

## ID

| ID | Phạm vi | Sống ở | Ví dụ |
| --- | --- | --- | --- |
| `MS-n` | toàn project | `docs/roadmap.md` | `MS-2: Người dùng quay lại hàng ngày bằng dữ liệu thật` |

```text
roadmap.md  MS-n: thứ tự, kết quả, cổng thoát
  -> feature spec  AC-n, UC-n   (spec-first sở hữu)
    -> docs/rules.md  BR-n     (business rule sở hữu)
```

Milestone trích spec bằng path. Nó không bao giờ chép acceptance criterion, business rule, hay danh sách task. Dòng chép thành nhà thứ hai, và hai bản sao sẽ lệch nhau lặng lẽ.

`MS-n` là ID ổn định. Không bao giờ đánh số lại. Milestone bị bỏ vẫn nằm trong file, đánh dấu `dropped` kèm một câu lý do. Xoá nó là xoá luôn sự kiện project từng định làm nó.

## MVP

MVP là milestone nhỏ nhất có cổng thoát chứng minh được giá trị lõi cho một người dùng có tên. Nó được định nghĩa bằng kết quả phải chứng minh, không bằng số feature. Danh sách "Ngoài MVP" quan trọng hơn danh sách "Có gì": nó chặn milestone đầu tiên nuốt trọn cả project.

## Một milestone

- Kết quả: một câu ở thì hiện tại. Người dùng có tên làm được gì khi milestone này đóng.
- Có gì: path tới feature spec. Không chép nội dung từ spec.
- Ngoài: việc milestone này cố ý không làm.
- Cổng thoát: điều kiện kiểm được để đóng milestone. Nó nêu tên các spec, và các `AC-n` trong spec đó, mà bằng chứng đã kiểm chứng của chúng chứng minh cổng thoát đạt. Không điền được mục này nghĩa là milestone chưa định nghĩa xong. Nói thẳng như vậy.
- Phụ thuộc: `MS-n` nào phải đóng trước, câu hỏi mở nào phải chốt trước.
- Câu hỏi mở: điểm chưa quyết, ghi rõ để lúc implement không tự quyết lặng lẽ.

Chỉ milestone kế tiếp được viết chi tiết như trên. Milestone sau chỉ ghi một dòng kết quả. Chi tiết viết trước cho mốc còn xa là phỏng đoán mặc áo đồng phục; hãy mở rộng milestone kế tiếp khi milestone hiện tại sắp đóng.

## Sơ đồ

Một khối Mermaid nằm trên các mục milestone. Nó là view dẫn xuất từ bảng, không bao giờ là nguồn thứ hai.

- Mặc định: `timeline`, nhãn là `MS-n` cộng một câu kết quả ngắn. Không ngày tháng.
- `gantt` chỉ khi có deadline bên ngoài đã chốt. Gantt cần ngày và thời lượng, nên nó khẳng định một lịch trình; đừng vẽ lịch trình chưa ai cam kết.
- Không PNG. Khối text diff sạch và vẫn đọc được khi viewer không render.
- Đổi thứ tự milestone trong bảng thì sửa sơ đồ trong cùng thay đổi đó.

## Vòng lặp

1. Thảo luận. Chưa viết gì.
2. Nêu người dùng, giá trị lõi, và MVP phải chứng minh điều gì. Liệt kê assumptions, đánh số. Mời người dùng sửa.
3. Trình dàn ý: các milestone theo thứ tự, kết quả và cổng thoát của từng milestone, việc cố ý để ngoài. Chờ duyệt.
4. Viết `docs/roadmap.md` từ template. Dừng ở cuối lượt.
5. Khi một milestone bắt đầu, đưa feature kế tiếp của nó vào `spec-first`. Roadmap xếp hàng việc; nó không bao giờ phê duyệt code.
6. Đóng milestone khi cổng thoát của nó có bằng chứng: các spec nó trích đã implemented và đã kiểm chứng. Tick checkbox của milestone, không đổi gì khác.
7. Lập lại kế hoạch công khai: đổi thứ tự, bỏ, hoặc mở rộng milestone kế tiếp ngay trong file, kèm lý do ở chỗ người dùng thấy được. Không bao giờ viết lại lịch sử lặng lẽ.

Kiểm đồng bộ ba chiều khi đóng milestone và khi `project-workflow` chạy audit project-ready: checkbox của milestone, `status` của các spec nó trích, và `git log --grep 'AC-n'` theo các acceptance criteria của spec đó phải khớp nhau. Lệch một chiều thì chưa đóng milestone; sửa roadmap hoặc spec trước, không tick cho xong.

## Viết

Cấu trúc, ID, và vòng lặp duyệt là việc của skill này. Chữ viết không phải.

Load skill `quality-docs` trước khi viết prose. Nó sở hữu luật câu, luật index docs, và `references/rubric-roadmap.md` cho loại doc này. Không chép luật của nó vào đây.

Docs bằng tiếng Việt. `MS-n`, path tới spec, và từ khoá Mermaid giữ nguyên dạng chính xác.

## Giới hạn trung thực

- Roadmap không ai lập lại sẽ thành wishlist có ngày tháng. Luật chi tiết theo chân trời và mặc định không ngày tồn tại để việc đó không trông như một kế hoạch.
- Milestone sau là giả thuyết. Một dòng kết quả là trung thực; mười task chi tiết cho mốc cách ba milestone không phải.
- Roadmap chứng minh thứ tự đã được quyết. Nó không chứng minh thứ tự đó đúng. Bằng chứng cho việc đó đến từ các milestone đã đóng.

## Luật

- Không bao giờ viết milestone, kết quả, hay cổng thoát nào mà người dùng chưa đồng ý.
- Một milestone, một checkbox. Không danh sách task trong file này; checklist thuộc về PR hoặc issue.
- Không ngày tháng mặc định. Thứ tự và phụ thuộc mang kế hoạch.
- Không chép `AC-n`, `BR-n`, hay nội dung spec vào roadmap. Link bằng path.
- `MS-n` ổn định, không đánh số lại. Milestone bị bỏ vẫn hiện kèm lý do.
- Không lặp lại điều `spec-first`, `quality-docs`, hay `docs/rules.md` đã nói. Một luật, một nhà.
