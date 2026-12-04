---
name: danh-gia
description: Review code. Đối chiếu diff với đề xuất, tiêu chuẩn và OWASP, phân mức NGHIÊM TRỌNG, CAO, TRUNG BÌNH, THẤP kèm file:dòng và tình huống gây lỗi. Không sửa code; không dùng để chạy test thay cho /kiem-tra.
allowed-tools: Read Grep Glob Edit Write Bash(git diff*) Bash(git log*) Bash(git status*)
argument-hint: "[tên thay đổi | nhánh | số PR]"
---

# /danh-gia

Đối tượng: $ARGUMENTS. Để trống thì review `git diff main...HEAD` cộng với phần chưa commit.

Lệnh này **không sửa code**. Để có góc nhìn độc lập, nên chạy trong phiên mới, ủy quyền cho subagent chỉ đọc (Claude Code có sẵn `.claude/agents/danh-gia.md`), hoặc chạy bằng một AI khác.

## 1. Ngữ cảnh

- Đọc toàn bộ các file bị đổi, không chỉ đọc mấy dòng trong diff.
- Đọc `de-xuat.md` và `nhiem-vu.md` của thay đổi (nếu có).
- Đọc file `docs/quy-trinh/tieu-chuan/` của stack và các ADR liên quan.

## 2. Soi theo 7 tiêu chí (bỏ qua style)

1. **Đúng yêu cầu (Spec-Verify):** từng mã yêu cầu `YC-xx` và tiêu chí chấp nhận trong `de-xuat.md` đã được làm đủ và có test chưa? Có phần nào làm thừa so với phạm vi không?
2. **Thiết kế:** đặt đúng chỗ, hợp với kiến trúc và ADR chưa? Có phức tạp quá mức không?
3. **Tính đúng:** trường hợp biên (rỗng, null, giá trị lớn, trùng lặp, chạy đồng thời), lỗi có bị nuốt không, đầu vào có được kiểm tra ở biên không.
4. **Bảo mật:** theo `docs/quy-trinh/05-bao-mat.md`.
5. **Test:** khi code sai thì test có đỏ không? Đã phủ trường hợp biên chưa?
6. **Dễ hiểu:** tên gọi, độ dài hàm, độ sâu lồng nhau, comment có giải thích "vì sao" không.
7. **Tài liệu:** cần cập nhật đặc tả, kiến trúc, ADR không?

## 3. Mức độ

| Mức | Ý nghĩa | Hành động |
|---|---|---|
| NGHIÊM TRỌNG | lỗ hổng bảo mật, mất dữ liệu, sai yêu cầu chính | chặn |
| CAO | lỗi logic có thể xảy ra, thiếu test cho luồng chính, vi phạm kiến trúc | sửa trước `/hoan-tat` |
| TRUNG BÌNH | khó bảo trì, thiếu trường hợp biên phụ | sửa nếu rẻ, không thì ghi lại |
| THẤP | gợi ý | tùy |

Với mỗi phát hiện ở mức NGHIÊM TRỌNG hoặc CAO, đọc lại code và thử chứng minh là mình sai. Không chắc thì ghi "cần xác minh".

## 4. Báo cáo

```
ĐÁNH GIÁ: <YYYY-MM-DD HH:mm>, commit <hash>, người review: <tên hoặc AI>
KẾT LUẬN: ĐẠT | CẦN SỬA (<n> NGHIÊM TRỌNG, <m> CAO)
[MỨC] file:dòng: <vấn đề>
  Tình huống gây lỗi: <đầu vào hoặc trạng thái> → <kết quả sai>
  Đề xuất: <cách sửa>
  Đã xử lý: chưa
Điểm làm tốt: <1–3 ý>
```

- **Chạy trong phiên chính:** ghi báo cáo lên đầu mục "Đánh giá" của `docs/thay-doi/<ten>/bao-cao.md`. Nếu chưa có file thì tạo theo `docs/quy-trinh/mau/bao-cao.md`.
- **Chạy trong subagent chỉ đọc:** trả nguyên khối báo cáo về để phiên chính ghi.

Hỏi chủ dự án có muốn sửa các mục NGHIÊM TRỌNG và CAO không.

**Bước tiếp:** ĐẠT → gợi ý `/hoan-tat`. CẦN SỬA → sửa từng mục; sửa xong mục nào thì đổi `Đã xử lý: chưa` thành `rồi (commit <hash>)` trong `bao-cao.md`; rồi chạy lại `/kiem-tra` và `/danh-gia`.
