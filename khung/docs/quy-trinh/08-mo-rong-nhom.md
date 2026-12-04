# Mở rộng ra team

> Quy trình được thiết kế cho một người làm cùng AI trước, rồi mở rộng mà không phải làm lại. Tài liệu này liệt kê những gì cần thêm khi dự án có thêm người.

## 1. Việc cần làm khi có người thứ hai

- [ ] **Xác định chủ dự án và người duyệt.** Cổng 1 và Cổng 2 có thể giao cho người phụ trách từng phần.
  - Ghi rõ người duyệt trong AGENTS.md §9.
- [ ] **CODEOWNERS:** cài lại bộ chuẩn với tham số `-GitHub <tên-github>`, hoặc tự sửa `.github/CODEOWNERS` để giao từng thư mục cho người phụ trách.
- [ ] **Bảo vệ nhánh `main` trên GitHub:**
  - bắt buộc qua PR, có ít nhất 1 người duyệt, và bật "Require review from Code Owners";
  - CI phải xanh (cài bằng `-TuDongHoa`, xem [02-git-va-commit.md](02-git-va-commit.md) §5);
  - cấm force-push.
- [ ] **Bàn giao theo từng người:** mỗi người một file `docs/ban-giao/<ten>.md`. Lệnh `/ban-giao <ten>` và `/tiep-tuc <ten>` đã hỗ trợ sẵn.
- [ ] **Phân công:** mỗi thay đổi trong `docs/lo-trinh.md` có cột người phụ trách. Có thể chuyển sang dùng GitHub Issues hoặc Projects khi team lớn hơn 3 người.

## 2. Người mới vào dự án

Thứ tự đọc, khoảng 30 phút:

1. `AGENTS.md`: luật làm việc.
2. `docs/quy-trinh/00-tong-quan.md`: vòng đời và lý do.
3. `docs/san-pham.md` và `docs/kien-truc.md`: dự án làm gì, chạy thế nào.
4. Các file `docs/quy-trinh/tieu-chuan/` của stack mình phụ trách.
5. Chạy được dự án theo AGENTS.md §2, rồi nhận một việc cỡ Nhỏ để làm quen.

## 3. Định nghĩa Sẵn sàng (tùy chọn)

Một việc **sẵn sàng để nhận** khi:
- có đề xuất đã qua Cổng 1, hoặc là việc cỡ Nhỏ có mô tả và tiêu chí chấp nhận rõ;
- không còn phụ thuộc vào việc chưa xong;
- người nhận hiểu được mà không cần hỏi thêm.

Định nghĩa Hoàn thành (DoD) giữ nguyên như AGENTS.md §7.

## 4. Rút kinh nghiệm sau mỗi mốc

Sau mỗi mốc trong lộ trình, họp 30 phút, hoặc tự viết nếu làm một mình, trả lời 3 câu:

1. Điều gì đã làm tốt và nên giữ lại?
2. Điều gì làm chậm hoặc gây lỗi?
3. Cần thay đổi gì trong quy trình, AGENTS.md hay tiêu chuẩn?

Ghi kết quả vào `docs/bai-hoc/`. Nếu cải tiến có ích cho mọi dự án thì cập nhật luôn bộ chuẩn gốc.

## 5. Nhiều người cùng dùng AI

- Mỗi người làm trên nhánh của riêng mình. Không để hai người, hoặc hai AI, cùng sửa một nhánh trong cùng một lúc.
- Phần chung như `AGENTS.md`, tiêu chuẩn và lệnh tắt được commit vào repo. Cấu hình riêng như `CLAUDE.local.md` hay `AGENTS.local.md` thì không commit.
- Review chéo: người A viết thì người B, hoặc AI của người B, chạy `/danh-gia`.

## 6. Cài cho thành viên mới

- Windows: `powershell -ExecutionPolicy Bypass -File "<bộ chuẩn>\cai-dat.ps1" …`. macOS/Linux: chạy trực tiếp `sh "<bộ chuẩn>/cai-dat.sh" …` (hoặc dùng `pwsh -File "<bộ chuẩn>/cai-dat.ps1" …`).
- Mỗi người chạy `cai-dat.ps1 -ToanCuc -ThucHien` (macOS/Linux: `sh cai-dat.sh --toan-cuc --thuc-hien`) một lần để dùng `/khoi-tao` ở mọi thư mục.
- Dự án có `-TuDongHoa`: mỗi người chạy `pre-commit install --hook-type pre-commit --hook-type commit-msg`.
