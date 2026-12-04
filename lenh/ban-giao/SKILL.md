---
name: ban-giao
description: Lưu trạng thái phiên vào docs/ban-giao/<người>.md: việc đang làm, đã chạy và chưa chạy được, quyết định đã chốt, bước tiếp theo, để phiên, máy hoặc AI khác làm tiếp. Dùng cuối phiên hoặc khi ngữ cảnh sắp đầy; không dùng đầu phiên (dùng /tiep-tuc).
argument-hint: "[tên người]"
---

# /ban-giao

Người bàn giao: $ARGUMENTS. Để trống thì lấy từ `git config user.name`.
Ghi vào `docs/ban-giao/<ten-khong-dau>.md`, ví dụ `nguyen-van-a.md`.

1. **Thu thập**
   - Chạy `git status -sb`, `git log --oneline -10`, `git diff --stat` và `git stash list`.
   - Tìm trong `docs/thay-doi/` (bỏ qua `luu-tru/`) những thay đổi chưa "Xong" và các ô chưa tick.
   - Xem lại phiên này: đã thử gì, cái gì chạy được, cái gì không, vì sao.
2. **Viết** theo `docs/quy-trinh/mau/ban-giao.md`, dài khoảng 30–60 dòng.
   - Trung thực: chưa chạy thì ghi "chưa kiểm chứng".
   - Mục quan trọng nhất là **"Đã thử nhưng không được"**. Nếu file cũ có mục này mà chưa được commit, gộp nội dung cũ vào chứ không xóa.
   - "Bước tiếp theo" phải làm được ngay. Ví dụ: `/thuc-hien 2026-12-04-dang-nhap-google`, từ nhiệm vụ 3.
   - Không chép code, chỉ ghi đường dẫn và số dòng.
3. **Kết thúc**
   - Hiển thị nội dung vừa ghi.
   - Hỏi có commit không. Nếu có: `docs(ban-giao): cập nhật trạng thái <ngày>`.
   - Nhắc rằng phiên sau bắt đầu bằng `/tiep-tuc`.
