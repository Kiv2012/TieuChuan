---
name: khoi-tao
description: Áp dụng bộ quy trình chuẩn cho dự án. Dự án mới thì phỏng vấn để viết PRD, chọn stack, lập lộ trình. Dự án cũ thì khảo sát code để viết bản đồ kiến trúc. Điền lệnh build/test vào AGENTS.md và docs/cau-hinh.yaml. Không dùng cho việc phát triển tính năng hằng ngày.
argument-hint: "[mô tả ngắn dự án]"
disable-model-invocation: true
---

# /khoi-tao

Mô tả: $ARGUMENTS

## 0. Cài bộ chuẩn nếu chưa có

Nếu `AGENTS.md` chưa chứa chữ `quy-trinh-chuan`:

1. Nguồn bộ chuẩn: {{GOI_Y_KIT}}.
2. Chạy thử:
   - macOS / Linux: `sh "<bộ chuẩn>/cai-dat.sh" --du-an "<thư mục dự án>"` (hoặc `pwsh -File "<bộ chuẩn>/cai-dat.ps1" -DuAn "<thư mục dự án>"`).
   - Windows: `powershell -ExecutionPolicy Bypass -File "<bộ chuẩn>\cai-dat.ps1" -DuAn "<thư mục dự án>"` (hoặc dùng `pwsh`).
3. Cho người dùng xem kết quả. Nếu được đồng ý, chạy lại lệnh đó và thêm `--thuc-hien` (hoặc `-ThucHien`).

## 1. Gộp với cấu hình cũ

- **Có `AGENTS.quy-trinh-chuan.md`:**
  1. Đưa phần riêng của `AGENTS.md` cũ vào §1, §2 và §9 của khung chuẩn.
  2. Cho người dùng xem bản gộp.
  3. Được đồng ý thì ghi vào `AGENTS.md` và xóa file phụ.
- **Có `CLAUDE.md.bak`:** báo rằng `CLAUDE.md` đã được thêm dòng `@AGENTS.md`.

## 2A. Dự án mới (gần như chưa có code)

1. Hỏi lần lượt, mỗi lần một câu, rồi điền `docs/san-pham.md`:
   - vấn đề, người dùng;
   - 3–5 tính năng cốt lõi;
   - ngoài phạm vi;
   - chỉ số thành công;
   - ràng buộc;
   - thuật ngữ.
2. Đưa 2–3 phương án stack có khuyến nghị. Khi người dùng đã chọn, ghi `docs/quyet-dinh/0002-chon-stack.md` theo `docs/quy-trinh/mau/adr.md`.
3. Viết sơ lược `docs/kien-truc.md` và `docs/lo-trinh.md`.
   - Mỗi mốc trong lộ trình là một thay đổi cỡ Vừa.
   - Mốc 1 là "Khung dự án", làm qua `/de-xuat`. Không dựng code ở bước này.

## 2B. Dự án đã có code

1. Khảo sát, chỉ đọc. Dùng subagent nếu có. Cần nắm:
   - stack;
   - cấu trúc thư mục và điểm khởi chạy;
   - các module và luồng dữ liệu;
   - test, CI, quy ước đang dùng.
2. Viết `docs/kien-truc.md` (chỉ những gì có thật) và `docs/san-pham.md`. Chỗ chưa chắc thì đánh dấu `[CẦN XÁC NHẬN]`.
3. Ghi nợ kỹ thuật vào `docs/lo-trinh.md`. Không sửa code.

## 3. Điền AGENTS.md, docs/cau-hinh.yaml và cấu hình

- **§1 & `docs/cau-hinh.yaml`:** mục tiêu, người dùng, `loai_du_an` (`moi` hoặc `co_san`), `dac_ta_song`, `stack`, và **chỉ liệt kê** các file `docs/quy-trinh/tieu-chuan/` đúng với stack (cần cấu hình linter mẫu thì chép từ `docs/quy-trinh/tieu-chuan/tham-khao/`). Không xóa các file tiêu chuẩn khác: chúng chỉ được đọc khi cần và sẽ được cài lại khi cập nhật bộ chuẩn.
- **§2 & `docs/cau-hinh.yaml` (`lenh`):** các lệnh của dự án. Monorepo thì đặt thêm `AGENTS.md` ở từng app, ghi lệnh riêng của app đó.
  - Dự án cũ: chạy thử từng lệnh và chỉ ghi lệnh đã chạy được.
  - Lệnh test phải tự báo lỗi khi độ phủ dưới 80%.
- **§9:** những chỗ dễ hiểu nhầm phát hiện được.
- **Nếu có `.github/workflows/kiem-tra.yml`** (cài bằng `-TuDongHoa`): điền lệnh ở §2 vào bước "Kiểm tra dự án", và nhắc người dùng chạy `pre-commit install --hook-type pre-commit --hook-type commit-msg`.
- **Nếu dự án dùng Claude Code nhưng máy không cài Node.js:** `.claude/hooks/bao-ve.cjs` cần `node`; nếu không cài Node.js thì giữ lại `permissions.deny` và bỏ khối `hooks` trong `.claude/settings.json`.
- Giữ `AGENTS.md` dưới 200 dòng.

## 4. Báo cáo

Không quá 10 dòng, gồm:
- các file đã tạo hoặc sửa;
- các lệnh đã kiểm chứng;
- những gì cần xác nhận;
- bước tiếp theo, thường là `/de-xuat <mốc 1>`.

Không commit. Nếu người dùng muốn commit thì dùng `docs: áp dụng quy trình chuẩn`.
