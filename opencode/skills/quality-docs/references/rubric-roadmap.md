---
serve-purpose: Nội dung tối thiểu một roadmap phải có.
---

# Rubric: roadmap

Một roadmap tồn tại để trả lời "project đi qua những giai đoạn nào, và ở mỗi giai đoạn ta có gì", cho người đọc không cần hỏi người viết. Nó sở hữu thứ tự và cổng thoát của milestone. Nó không sở hữu acceptance criteria, business rule, hay task list: những thứ đó sống ở feature spec và `docs/rules.md`.

## Phải có

| # | Mục | Câu hỏi phải trả lời được | Ví dụ đạt |
| --- | --- | --- | --- |
| 1 | Mục đích | Project tồn tại để làm gì, cho ai | một đoạn văn, không phải danh sách tính năng |
| 2 | MVP | Milestone đầu tiên chứng minh giá trị lõi là milestone nào, cổng thoát của nó chứng minh điều gì cho người dùng đích nào | "`MS-1`: người mới đăng ký và lưu được khoản chi đầu tiên trong một phút; cổng thoát trỏ tới `AC-1` đến `AC-4` của spec đăng ký" |
| 3 | Ngoài MVP | Việc gì cố ý chưa làm trong MVP | "chưa nhập bằng email tự động; chưa gắn ngân sách theo tháng" |
| 4 | Thứ tự milestone | Các `MS-n` xếp theo thứ tự nào, mỗi milestone có kết quả một câu ở thì hiện tại | "`MS-2`: người dùng quay lại hàng ngày bằng dữ liệu thật của chính họ" |
| 5 | Nội dung từng milestone | Milestone này có gì (link spec), cố ý không làm gì, phụ thuộc `MS-n` nào, còn câu hỏi mở nào | "có `docs/specs/import.md`; ngoài: đồng bộ hai chiều; phụ thuộc `MS-1`; mở: giới hạn số dòng mỗi lần nhập" |
| 6 | Cổng thoát | Điều kiện kiểm được để đóng mỗi milestone, và nó trỏ tới bằng chứng nào | "đóng khi `ImportTest#resume` pass và spec nhập đã qua `/verify`" |
| 7 | Diagram | Khối Mermaid khớp thứ tự và tên trong bảng; `timeline` khi chưa có ngày, `gantt` chỉ khi có deadline đã chốt | "`timeline` chỉ gồm `MS-n` và một câu kết quả ngắn mỗi mốc" |
| 8 | Trạng thái | Trạng thái nằm ở header của roadmap và checkbox của milestone. Không chép trạng thái của spec vào đây | "`draft`; `MS-1` chưa tick; spec liên quan tự khai `implemented` ở header của nó" |

## Lỗi hay gặp

- Roadmap thành wishlist: milestone không có cổng thoát, hoặc cổng thoát không kiểm được ("chạy ổn định", "nhiều người dùng").
- Chép `AC-n`, `BR-n`, hay task list từ spec vào roadmap. Hai bản sao sẽ lệch nhau lặng lẽ.
- Mọi milestone đều chi tiết như nhau. Milestone xa chỉ nên có một dòng kết quả.
- Gantt không có deadline đã chốt: vẽ lịch trình chưa ai cam kết.
- Diagram lệch thứ tự với bảng, hoặc xuất PNG không sửa chữ được, không diff được.
- Xoá milestone đã bỏ thay vì đánh dấu `dropped` kèm lý do. Xoá là xoá lịch sử quyết định.
- Ngày tháng mặc định cho từng milestone. Ngày trôi qua mà roadmap không đổi thì roadmap là lời nói dối.
- Roadmap tự nhận là phê duyệt để code. Phê duyệt code thuộc về `spec-first`.

## Kiểm nhanh

Đọc mục 2 và mục 6 của milestone kế tiếp. Cổng thoát không kiểm được, hoặc MVP không có danh sách ngoài, thì roadmap chưa đạt.
