---
name: thuc-hien
description: Làm một thay đổi đã qua Cổng 1 theo nhiem-vu.md. Mỗi nhiệm vụ đi theo vòng test đỏ, code, test xanh, tick ô, commit trên nhánh tính năng. Đề xuất chưa được duyệt thì dùng /de-xuat.
argument-hint: "<tên thư mục trong docs/thay-doi/>"
---

# /thuc-hien

Thay đổi: $ARGUMENTS. Nếu trống thì lấy thư mục trong `docs/thay-doi/` (bỏ qua `luu-tru/`) có trạng thái "Đã duyệt" hoặc "Đang làm". Có nhiều thì hỏi.

## 0. Bắt đầu

- Trạng thái trong `de-xuat.md` phải là "Đã duyệt" hoặc "Đang làm". Nếu không, dừng lại và gợi ý `/de-xuat`.
- Đọc `de-xuat.md`, `nhiem-vu.md`, `thiet-ke.md` (nếu có) và file `docs/quy-trinh/tieu-chuan/` của stack.
- Chuyển sang nhánh `<loai>/<ten>` đã tạo ở `/de-xuat`. Nếu chưa có nhánh thì tạo từ `main` mới nhất.
- Nếu đang có thay đổi chưa commit không liên quan: hỏi người dùng trước khi làm tiếp.
- Chạy toàn bộ test. Nếu đã đỏ từ trước thì báo ngay, không ôm luôn việc sửa.
- Đặt trạng thái `Đang làm` trong `de-xuat.md` và trong `docs/lo-trinh.md`.

## 1. Vòng lặp cho từng nhiệm vụ, theo thứ tự

1. **Bước đầu tiên tùy loại việc:**
   - **Tính năng mới:** viết test mới rồi chạy, thấy đỏ đúng lý do.
   - **Thay đổi:** sửa test cũ theo hành vi mới rồi chạy, thấy đỏ.
   - **Tái cấu trúc:** chạy test thấy xanh, và giữ xanh suốt quá trình.
   - Nhiệm vụ không có logic nghiệp vụ (cấu hình, giao diện thuần): kiểm chứng bằng lệnh kiểm tra của nhiệm vụ hoặc bằng test tầng cao hơn (xem `docs/quy-trinh/03-kiem-thu.md`).
2. Viết lượng code ít nhất để test xanh, theo mẫu đã có trong repo. Tái cấu trúc nếu cần, sau đó test vẫn phải xanh.
3. Chạy lệnh kiểm tra của nhiệm vụ và so với kết quả mong đợi.
4. Tick `[x]` cho nhiệm vụ trong `nhiem-vu.md`.
5. Commit các file của nhiệm vụ cùng `nhiem-vu.md`: `<loại>(<phạm vi>): <mô tả>`.

## 2. Khi thực tế khác kế hoạch

- Ghi vào mục "Lệch kế hoạch" của `nhiem-vu.md`.
- Phạm vi thay đổi (yêu cầu, API hay thư viện mới): dừng và hỏi chủ dự án. Đổi phạm vi thì quay lại Cổng 1.
- Khi bế tắc: theo AGENTS.md §8.

## 3. Tùy chọn: làm cô lập hoặc song song

Dùng khi có nhiều nhiệm vụ độc lập, đánh dấu `[song song]`. Cách này tốn token hơn.

- **Worktree:** mỗi nhiệm vụ song song làm trên một nhánh con, trong thư mục riêng:
  1. Tạo: `git worktree add -b <nhanh>-nv<n> ../<repo>-nv<n> <nhanh>`.
  2. Làm xong và đã review: quay về thư mục chính, chạy `git merge --ff-only <nhanh>-nv<n>`. Nếu không fast-forward được thì dùng `git merge`.
  3. Dọn dẹp: `git worktree remove ../<repo>-nv<n>`, rồi `git branch -d <nhanh>-nv<n>`.
- **Subagent:** mỗi subagent nhận một nhiệm vụ, kèm `de-xuat.md` và đúng nhiệm vụ đó. Phiên chính review kết quả theo hai bước, trước khi tick và commit:
  1. đúng đề xuất chưa;
  2. chất lượng code.

## 4. Kết thúc

1. Chạy toàn bộ build, lint, typecheck và test.
2. Đặt trạng thái `Đã làm` trong `de-xuat.md` và `docs/lo-trinh.md`, rồi commit.
3. Báo cáo: số nhiệm vụ đã làm, các commit, chỗ lệch kế hoạch, tóm tắt kết quả kiểm tra.

**Bước tiếp:** gợi ý `/kiem-tra`, rồi `/danh-gia` (ở phiên mới hoặc bằng AI khác), rồi `/hoan-tat`.
