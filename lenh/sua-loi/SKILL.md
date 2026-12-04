---
name: sua-loi
description: Sửa bug theo nguyên nhân gốc. Tái hiện lỗi, tìm nguyên nhân, viết test hồi quy cho đỏ, sửa một chỗ cho xanh, kiểm tra toàn bộ. Dùng khi có lỗi, test hỏng hoặc exception; không dùng để thêm tính năng.
argument-hint: "<mô tả lỗi, log hoặc issue>"
---

# /sua-loi

Lỗi: $ARGUMENTS
Nếu trống thì hỏi người dùng: lỗi gì, các bước gặp lại, kết quả mong đợi, kết quả thực tế.

Chưa tìm ra nguyên nhân gốc thì chưa sửa.

1. **Ghi nhận và chuẩn bị**
   - Ghi lại triệu chứng, kết quả mong đợi, kết quả thực tế. Tìm lỗi tương tự trong `docs/bai-hoc/`.
   - Nếu bản sửa chắc chắn phải đổi thiết kế, API công khai hoặc cơ sở dữ liệu: chuyển sang `/de-xuat`.
   - Đang ở `main` thì tạo nhánh `fix/<ten>` **trước khi sửa gì**.
2. **Tái hiện** lỗi với ít bước nhất. Không tái hiện được thì không sửa đoán: xin thêm log, dữ liệu hoặc các bước, hoặc tự thêm log.
3. **Tìm nguyên nhân gốc**
   - Đọc lỗi và stack trace.
   - Lần ngược tới nơi giá trị sai xuất hiện đầu tiên.
   - So sánh với trường hợp đang chạy đúng, xem `git log -p` của các file liên quan.
   - Mỗi lần chỉ kiểm chứng một giả thuyết.
   - Kết thúc bước này phải viết được: *"Lỗi xảy ra vì … tại `file:dòng`."*
4. **Test hồi quy:** viết test tái hiện đúng lỗi, đặt tên theo hành vi. Chạy và thấy đỏ đúng lý do.
5. **Sửa**
   - Sửa tại nguyên nhân gốc, với thay đổi nhỏ nhất. Không sửa kèm việc khác.
   - Chạy test hồi quy thấy xanh, rồi chạy toàn bộ test.
   - Chỗ nào có cùng kiểu lỗi thì báo lại. Chỉ sửa luôn nếu cùng một nguyên nhân.
6. **Sau 3 lần sửa vẫn chưa xong:** dừng lại. Báo các giả thuyết đã thử, nghi ngờ thiết kế, rồi đề nghị `/de-xuat`.
7. **Kết thúc**
   - Chạy các bước của `/kiem-tra`: build, typecheck, lint, test, quét bí mật.
   - Báo cáo: nguyên nhân gốc, cách sửa, test đã thêm, bằng chứng.
   - Lỗi lặp lại hoặc là một cái bẫy đáng nhớ: viết `docs/bai-hoc/<YYYY-MM-DD>-<ten>.md` theo `docs/quy-trinh/mau/bai-hoc.md`, và đề xuất một dòng cho AGENTS.md §9 nếu cần.
   - Commit `fix(<phạm vi>): <mô tả>` trên nhánh `fix/<ten>`.

**Bước tiếp:** gợi ý `/danh-gia` nếu bản sửa đụng logic quan trọng hoặc bảo mật, rồi `/hoan-tat` để merge qua Cổng 2.
