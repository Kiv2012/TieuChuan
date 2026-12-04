# Phát hành

> Dựa trên SemVer 2.0, Keep a Changelog 1.1 và Conventional Commits. Các bước làm nằm trong lệnh `/phat-hanh`.

## 1. Số phiên bản (SemVer)

`MAJOR.MINOR.PATCH`, ví dụ `2.4.1`.

| Tăng | Khi | Commit tương ứng |
|---|---|---|
| MAJOR | Phá vỡ tương thích: đổi API, bỏ tính năng | `!` hoặc `BREAKING CHANGE:` |
| MINOR | Thêm tính năng, vẫn tương thích ngược | `feat` |
| PATCH | Sửa lỗi, tăng hiệu năng | `fix`, `perf` |

- `0.x.y` là giai đoạn đầu, API còn có thể thay đổi. Khi có thay đổi phá vỡ tương thích thì chỉ tăng MINOR.
- Lên `1.0.0` khi đã có người dùng thật và API đã ổn định.
- Tag có dạng `vX.Y.Z` và là tag có chú thích (`git tag -a`).

## 2. CHANGELOG.md

Viết **cho người dùng đọc**, không phải bản sao của `git log`. Mục mới nhất ở trên cùng.

```markdown
# Nhật ký thay đổi

## [Chưa phát hành]

## [1.2.0] - 2026-12-04
### Thêm
- Đăng nhập bằng Google.
### Sửa lỗi
- Không còn cho đặt hàng với số lượng âm.
```

Các nhóm dùng: **Thêm** (Added), **Thay đổi** (Changed), **Ngừng hỗ trợ** (Deprecated), **Gỡ bỏ** (Removed), **Sửa lỗi** (Fixed), **Bảo mật** (Security).

- `/hoan-tat` ghi dần vào mục `[Chưa phát hành]`.
- `/phat-hanh` đổi mục đó thành `[X.Y.Z] - ngày`.

## 3. Trước khi phát hành

- [ ] `main` sạch, không có thay đổi chưa commit, và `/kiem-tra` cho kết quả SẴN SÀNG.
- [ ] CHANGELOG đầy đủ, có ghi rõ các thay đổi phá vỡ tương thích kèm hướng dẫn chuyển đổi.
- [ ] Số phiên bản trong mọi manifest đều khớp nhau.
- [ ] Migration cơ sở dữ liệu, nếu có, đã thử trên bản sao dữ liệu và có cách quay lui.

## 4. Quay lui

- Mỗi lần phát hành phải biết cách quay về bản trước: deploy lại tag cũ, và có migration ngược hoặc migration chỉ tiến nhưng vẫn tương thích ngược.
- Gặp sự cố thì quay lui trước, sửa sau. Bản sửa đi theo quy trình `/sua-loi` rồi ra một bản PATCH.

## 5. Hotfix và tự động hóa

- Sửa gấp bản đang chạy khi `main` đã có thay đổi chưa phát hành: xem [09-van-hanh.md](09-van-hanh.md) §4.
- Khi phát hành thường xuyên, có thể dùng release-please (GitHub Action). Nó mở sẵn PR phát hành, cập nhật CHANGELOG và số phiên bản từ commit; merge PR đó thì tag được tạo.
