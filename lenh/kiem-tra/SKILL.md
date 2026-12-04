---
name: kiem-tra
description: Chạy cổng chất lượng: build, typecheck, lint, test có ngưỡng độ phủ, quét bí mật và code debug sót, rà diff. Xuất BÁO CÁO KIỂM TRA kết luận SẴN SÀNG hoặc CHƯA SẴN SÀNG, có bằng chứng. Không tự sửa code.
argument-hint: "[tên thay đổi]"
---

# /kiem-tra

Phạm vi: $ARGUMENTS. Để trống thì kiểm tra toàn repo cùng các thay đổi hiện tại.

Lệnh này chỉ kiểm tra và báo cáo, không sửa code trừ khi người dùng yêu cầu. Mọi chữ "ĐẠT" phải đến từ một lệnh đã chạy trong lần này.

## 1. Chạy lần lượt

Lấy lệnh ở `docs/cau-hinh.yaml` hoặc AGENTS.md §2. Nếu còn trống thì tự tìm trong manifest và đề nghị bổ sung. Một bước thất bại vẫn chạy tiếp các bước sau.

1. **Build.**
2. **Typecheck.**
3. **Lint:** đếm số lỗi và cảnh báo.
4. **Test có ngưỡng độ phủ:** code mới phải đạt ≥ 80%. Lệnh test nên tự báo lỗi khi dưới ngưỡng.
5. **Bảo mật:**
   - **Quét bí mật:** ưu tiên chạy `gitleaks git --staged` / `gitleaks dir .` (nếu có `gitleaks`), kết hợp chạy script xác định đi kèm lệnh này (`scripts/quet-nhanh.ps1` trên Windows hoặc `sh scripts/quet-nhanh.sh` trên macOS/Linux) để kiểm tra `.env`/`*.pem`/`*.key` bị git theo dõi, các mẫu khóa (`BEGIN .*PRIVATE KEY`, `AKIA…`, `sk_live_`, `ghp_`, `github_pat_`, `xox[bp]-`, JWT `eyJ…`, chuỗi kết nối kèm mật khẩu) và code debug sót.
   - Chạy `npm audit`, `pip-audit`, `govulncheck`, `composer audit` hoặc `dotnet list package --vulnerable` nếu có sẵn.
6. **Sót debug** trong các file đã đổi (đối chiếu kết quả `[SOT-DEBUG]` của `quet-nhanh` và đọc lại code bị comment bỏ): `console.log`, `debugger`, `print(`/`fmt.Println`/`System.out.println`/`Console.WriteLine`/`dbg!` dùng để debug, `dd(`, `var_dump`.
7. **Diff:**
   - `git diff --stat` so với nhánh gốc.
   - Các file đổi có nằm trong phạm vi `de-xuat.md` không?
   - Có file lạ hoặc file nhị phân không?

Bước nào không áp dụng được thì ghi `BỎ QUA (lý do)`, không được ghi ĐẠT.

## 2. Báo cáo

```
BÁO CÁO KIỂM TRA: <YYYY-MM-DD HH:mm>, nhánh <tên>, commit <hash>
Build      : ĐẠT | KHÔNG ĐẠT | BỎ QUA  (<lệnh>, <tóm tắt>)
Typecheck  : …  (<n> lỗi)
Lint       : …  (<n> lỗi, <m> cảnh báo)
Test       : …  (<qua>/<tổng>, độ phủ <x>%)
Bảo mật    : …  (<n> vấn đề)
Sót debug  : …  (<n> chỗ)
Diff       : <n> file, +<a>/-<b>, trong phạm vi: có | không
KẾT LUẬN   : SẴN SÀNG | CHƯA SẴN SÀNG
Cần xử lý  : 1. <file:dòng> <vấn đề>
```

- **SẴN SÀNG** chỉ khi mọi dòng là ĐẠT hoặc BỎ QUA có lý do chính đáng, và diff nằm trong phạm vi.
- Đang làm trong `docs/thay-doi/<ten>/`: ghi khối báo cáo lên đầu mục "Kiểm tra" của `bao-cao.md`. Nếu chưa có file thì tạo theo `docs/quy-trinh/mau/bao-cao.md`.

**Bước tiếp:** SẴN SÀNG → gợi ý `/danh-gia` (phiên mới hoặc AI khác). CHƯA SẴN SÀNG → sửa các mục cần xử lý rồi chạy lại.
