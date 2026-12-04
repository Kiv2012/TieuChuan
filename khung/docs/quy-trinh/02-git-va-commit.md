# Git và commit

> Dựa trên GitHub Flow / trunk-based development, Conventional Commits 1.0 và hướng dẫn review của Google.

## 1. Nhánh

- `main` **lúc nào cũng chạy được** và luôn sẵn sàng để phát hành.
- Mọi việc làm trên nhánh **ngắn ngày**, cố gắng merge trong 1–3 ngày. Nhánh sống càng lâu thì càng dễ xung đột.
- Đặt tên nhánh: `<loại>/<ten-ngan-khong-dau>`.

| Loại nhánh | Dùng cho | Ví dụ |
|---|---|---|
| `feat/` | Tính năng mới | `feat/dang-nhap-google` |
| `fix/` | Sửa lỗi | `fix/tinh-sai-thue` |
| `refactor/` | Tái cấu trúc | `refactor/tach-module-don-hang` |
| `docs/` | Tài liệu | `docs/cap-nhat-kien-truc` |
| `chore/` | Cấu hình, công cụ, thư viện | `chore/nang-cap-node-22` |

- Luồng: tạo nhánh → commit → PR hoặc tự review → merge (squash) → xóa nhánh.

## 2. Commit theo Conventional Commits

```
<loại>(<phạm vi>)<!>: <mô tả ngắn bằng tiếng Việt, không viết hoa đầu câu, không có dấu chấm cuối>

<thân, nếu cần: vì sao thay đổi, không phải thay đổi gì>

<chân, nếu cần: BREAKING CHANGE: ..., Closes #12>
```

| Loại | Khi nào | Ảnh hưởng phiên bản |
|---|---|---|
| `feat` | Thêm tính năng cho người dùng | MINOR |
| `fix` | Sửa lỗi | PATCH |
| `perf` | Tăng hiệu năng | PATCH |
| `refactor` | Đổi cấu trúc, giữ nguyên hành vi | không |
| `test` | Thêm hoặc sửa test | không |
| `docs` | Tài liệu | không |
| `build`, `ci` | Hệ thống build, CI | không |
| `chore` | Việc lặt vặt khác | không |
| `style` | Định dạng, không đổi logic | không |
| `!` hoặc `BREAKING CHANGE:` | Phá vỡ tương thích | MAJOR |

Ví dụ:

```
feat(auth): thêm đăng nhập bằng Google
fix(don-hang): không cho đặt hàng khi số lượng âm
refactor(api)!: đổi /users thành /v2/users

BREAKING CHANGE: client cũ phải chuyển sang /v2/users
```

**Quy tắc:**
- Mỗi commit chỉ chứa **một ý** và vẫn build được, test vẫn xanh.
- Không commit file `.env`, file build, `node_modules`, hay dữ liệu thật.
- Không `--force` lên `main`. Không sửa lịch sử đã push lên nhánh chung.

## 3. Pull request

- Dùng mẫu `.github/pull_request_template.md` và luôn có phần **bằng chứng kiểm tra**.
- **Kích thước:** khoảng 100 dòng là lý tưởng, dưới 400 dòng là tốt, trên 1000 dòng thì phải tách. PR nhỏ được review kỹ hơn và nhanh hơn.
- Không trộn tái cấu trúc với tính năng. Hãy làm thành hai PR.
- Test đi **chung PR** với code mà nó kiểm tra.
- Merge bằng **squash**. Thông điệp squash phải theo Conventional Commits.

## 4. Khi làm một mình

Vẫn theo quy trình nhánh và PR (hoặc tự review diff) vì:
- lịch sử sạch giúp `/phat-hanh` tự tính được phiên bản và viết CHANGELOG;
- khi có lỗi, quay lui theo từng nhánh dễ hơn nhiều;
- khi có thêm người thì không phải đổi thói quen.

## 5. Tự động hóa (tùy chọn)

Cài bằng `cai-dat.ps1 -TuDongHoa`:

| File | Làm gì |
|---|---|
| `.pre-commit-config.yaml` | Trước mỗi commit: quét bí mật (gitleaks), chặn khóa riêng, file quá lớn, dấu xung đột merge; kiểm tra định dạng commit message |
| `.github/workflows/kiem-tra.yml` | Cho mỗi PR: chạy pre-commit, quét bí mật toàn bộ lịch sử bằng gitleaks, chạy lệnh kiểm tra của dự án |

Kích hoạt một lần trên mỗi máy: `pre-commit install --hook-type pre-commit --hook-type commit-msg`. Sau đó bật bảo vệ nhánh `main` để bắt buộc CI xanh (xem [08-mo-rong-nhom.md](08-mo-rong-nhom.md)).
