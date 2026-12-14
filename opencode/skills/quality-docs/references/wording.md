---
serve-purpose: Cách viết câu trong docs để giải thích, không phải để khoe thuật ngữ.
---

# Câu và giọng

Một câu đúng khi người không biết hệ thống đọc xong không phải hỏi "cái gì", "ở đâu", "khi nào", "ai làm", "kiểm thế nào".

## Chín quy tắc

1. **Gọi tên thực thể.** Mỗi "nó", "cái này", "hệ thống", "file này", "dữ liệu" đổi thành thứ có tên: bảng hay cột, route, hàm, file, người. Không xác định được tham chiếu nghĩa là câu chưa xong.
2. **Khung hành vi đủ.** Mỗi khẳng định nêu ai hoặc cái gì, kích hoạt là gì, trạng thái trước và sau, và ghi ở đâu nếu có. Thiếu một ô là chỗ để đoán.
3. **Một từ, một nghĩa.** Định nghĩa thuật ngữ nội bộ ở lần dùng đầu, không đổi sang từ gần nghĩa. "Submission" không phải "file"; "item" không phải "row"; "approve" không phải "apply".
4. **Thực tế trước ý định.** Thân bài viết hành vi đã chốt thành câu khẳng định theo đúng phạm vi doc tuyên bố. Không gắn nhãn "đã quyết", "chưa triển khai" hay "đã kiểm chứng" vào từng câu. Ba trạng thái nằm ở header hoặc frontmatter: quyết định đã `accepted` chưa, code đã chạy ở môi trường nào với cờ hay migration nào, và lệnh kiểm nào đã chạy với kết quả nào vào ngày nào. `accepted` không có nghĩa là đã triển khai. `implemented` không có nghĩa là đã kiểm chứng. `status: implemented` không thay cho bằng chứng triển khai và kiểm chứng đó.
5. **Số phải tái lập được.** Mỗi con số đi kèm lệnh hoặc query sinh ra nó. Không chép tay, không "khoảng".
6. **Viết để kiểm được, không phải để đọc hay.** Người mở file hoặc chạy lệnh phải khẳng định hoặc bác bỏ được câu đó. Cái không kiểm được là ý kiến, và ý kiến không thuộc docs.
7. **Một danh sách, một file.** Một bảng, một danh sách trường, hay một danh sách bước nằm ở file sở hữu nó; file khác link tới mục đó thay vì chép lại. Bản chép thứ hai sẽ lệch, và bản cũ là bản người đọc tin.
8. **Chỉ nêu sản phẩm ngoài khi người đọc phải chạm vào nó.** Nêu tên khi phải cài đặt, vận hành, trả tiền, gỡ lỗi hoặc tuân thủ nó, hoặc khi nó là nguồn có trích dẫn của một lesson được mang sang. Không nêu tên chỉ để so sánh. Ranh giới viết theo mục đích và việc loại trừ: thành phần này sở hữu việc gì, không sở hữu việc gì. ADR được nêu lựa chọn bị loại vì lựa chọn là chủ thể của ADR, không phải narrative. Quyết định về một repo khác không đổi dependency, ranh giới hay tính tương thích của sản phẩm này thuộc working notes, không thuộc decision log của sản phẩm. Lesson không nêu tên sản phẩm tiền nhiệm. Viết bài học, hệ quả nếu thiếu và vì sao. Tên tiền nhiệm chỉ xuất hiện trong decision record khi chủ thể của quyết định là chính nó.
9. **Nhiều thông tin độc lập thì bullet.** Một đoạn một ý chưa đủ khi đoạn chứa nhiều quan hệ độc lập. Tách mỗi quan hệ thành một bullet.
   Sai: "Một project có nhiều brief. Một brief có nhiều run. Một run thuộc một brief."
   Đúng:
   - Một project có nhiều brief.
   - Một brief có nhiều run.
   - Một run thuộc một brief.

Phép thử một câu: đưa câu đó cho người không biết hệ thống. Nếu họ phải hỏi "cái gì?", "ở đâu?", "khi nào?", "ai làm?", "kiểm thế nào?", câu đó chưa xong.

Từ không đứng một mình: "giữ lại", "xử lý", "hệ thống", "file", "dữ liệu", "có thể", "một số", "nhanh", "ổn định". Chỉ dùng khi câu bên cạnh đã trả lời đủ; không thì thay bằng một danh từ, một con số, hoặc một điều kiện cụ thể.

## Ba kỹ thuật giọng

Quy tắc trên nói câu phải có gì. Ba kỹ thuật này nói đặt nó ở đâu.

1. **Ví dụ cụ thể trước quy tắc.** Người đọc hiểu một trường hợp thật nhanh hơn một định nghĩa trừu tượng. Đưa ví dụ lên trước, câu khái quát theo sau.
2. **Mỗi khẳng định có điều kiện sai.** Nêu khi nào nó không đúng. Câu không có điều kiện sai thường là câu chưa nghĩ xong.

   > Sai: Retry đảm bảo job không mất.
   > Đúng: Retry 3 lần trong 14 giây; job mất nếu process chết giữa lần ghi và lần ack.

3. **Câu cuối là việc làm được.** Nếu đoạn văn không dẫn tới hành động hay một câu kiểm được, nó là trang trí.

## Từ mơ hồ tiếng Việt

| Mơ hồ | Vì sao không kiểm được | Thay bằng |
|---|---|---|
| "hệ thống sẽ xử lý" | ai xử lý, ghi ở đâu | tên worker, hàm, bảng |
| "được thực hiện", "được xử lý" | mất chủ thể | chủ thể + động từ chủ động |
| "nhằm mục đích", "với mục đích" | danh từ hoá, thêm chữ không thêm nghĩa | "để", hoặc bỏ |
| "có thể" | điều kiện nào | "khi <điều kiện>" |
| "một số", "nhiều", "vài" | bao nhiêu | con số + lệnh đếm ra nó |
| "nhanh", "ổn định", "hiệu quả" | ngưỡng nào | số + đơn vị + cách đo |
| "đảm bảo" | bằng cơ chế gì | unique index, lock, transaction, retry |
| "tương ứng" | ánh xạ thế nào | cặp cụ thể hai vế |
| "linh hoạt", "dễ mở rộng" | mở rộng theo trục nào | trục cụ thể và giá phải trả |
| "v.v.", "..." | danh sách hở | liệt kê đủ, hoặc nói rõ đây là ví dụ |
| "cần lưu ý rằng" | không mang thông tin | bỏ, nói thẳng mệnh đề sau |
| "trong trường hợp này" | trường hợp nào | điều kiện cụ thể |

## ELI5 dùng đúng chỗ

ELI5 dành cho phần **vì sao**. Không dành cho phần **làm thế nào**.

- Runbook không dùng ẩn dụ. Người trực cần lệnh chính xác.
- Ẩn dụ phải mang nghĩa. Thử bỏ ẩn dụ đi; nghĩa không đổi thì nó là trang trí, xoá.
- Một ẩn dụ cho một khái niệm, dùng hết doc. Đổi ẩn dụ giữa bài làm người đọc dựng lại hai mô hình.
- Không hạ giọng quá mức: "giống như bưu điện" giải thích queue, nhưng câu sau vẫn phải nói `ack`, `visibility timeout`, `dead letter`.

## Giọng

- Xưng "bạn" khi hướng dẫn, "chúng ta" khi cùng quyết định.
- Không xưng "tôi" trong docs. Docs không có tác giả; git có.
- Một đoạn một ý. Câu dưới 25 từ. Chủ đề ở đầu câu.
- Thì hiện tại cho hành vi hiện tại. Tương lai chỉ khi đó là kế hoạch có ngày.

## Ranh giới

`claudish` xử lý từ tiếng Anh kiểu LLM ("utilize", "leverage", "facilitate"). File này xử lý cấu trúc câu và mơ hồ tiếng Việt. Không chép bảng của nhau.
