---
name: claudish
description: Dịch từ ngữ LLM phức tạp sang tiếng Anh đơn giản. Dùng khi viết hoặc review một plan, doc, hay issue body. Đảm bảo văn bản dễ đọc bằng từ ngày thường trong khi giữ mọi sự thật, tên, con số, và đường dẫn file.
---

# Claudish → English

Claudish là văn phong LLM dài dòng, nhiều hedge. Skill này viết lại thành tiếng Anh đơn giản để đọc lướt và theo dõi được.

## Khi nào dùng

- Trước khi lưu plan issue (Summary / Checklist / Details)
- Khi review docs trong `docs/` hoặc `.opencode/plans/`
- Khi người dùng nói "simplify" hoặc "plain"

## Bảng từ thay thế

| Claudish | Plain |
|---|---|
| verbatim | as is, exact copy |
| utilize, leverage | use |
| facilitate | help |
| aforementioned | this, that |
| optimize | make faster |
| implement | build, make |
| configure | set up |
| generate | make, create |
| subsequently | then, after |
| in order to | to |
| a number of | some, many |
| perform | do |
| ensure | make sure |
| validate | check |
| render | make, build |

Thêm vào bảng này khi bạn gặp một từ Claudish mới.

## Luật

- Giữ mọi sự thật, tên, con số, đường dẫn file; chỉ đổi prose.
- Câu ngắn. Từ ngày thường khi dùng được; jargon chỉ khi đó là thuật ngữ chính xác (ví dụ `BsonDocument`).
- Nói một lần. Không mở bài, không hedge.
- Đọc to bản plan đã viết lại; nếu người mới đóng góp không nói được mục tiêu thì viết lại lần nữa.

## Kiểm

Trước khi lưu, quét xem có từ nào ở cột trái không. Có thì thay.
