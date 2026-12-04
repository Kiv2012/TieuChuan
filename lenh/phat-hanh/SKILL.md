---
name: phat-hanh
description: Ra phiên bản mới. Tính SemVer từ commit, chốt CHANGELOG, cập nhật số phiên bản trong manifest và lockfile, commit, gắn tag, hỏi trước khi push. Không dùng khi thay đổi còn chưa qua /hoan-tat.
argument-hint: "[major | minor | patch | X.Y.Z]"
disable-model-invocation: true
---

# /phat-hanh

Yêu cầu: $ARGUMENTS

1. **Điều kiện**
   - Đang ở `main` (hoặc nhánh `hotfix/*` khi sửa gấp, xem `docs/quy-trinh/09-van-hanh.md` §4), cây làm việc sạch, đã đồng bộ với remote.
   - Chạy các bước của `/kiem-tra`, kết quả phải là SẴN SÀNG.
2. **Tính phiên bản**
   - Chạy script xác định đi kèm (`scripts/tinh-semver.ps1` hoặc `sh scripts/tinh-semver.sh`) để đối chiếu kết quả tính tự động từ `git describe --tags --abbrev=0` và lịch sử commit (`0.1.0` nếu chưa có tag và chưa khai báo trong manifest).
   - Liệt kê commit kể từ đó: `git log <tag>..HEAD --oneline`.
   - Quy tắc tăng, nếu người dùng chưa chỉ định:
     - có `!` hoặc `BREAKING CHANGE`: tăng MAJOR (đang ở `0.x` thì tăng MINOR);
     - có `feat`: tăng MINOR;
     - còn lại: tăng PATCH.
   - Nêu lý do chọn phiên bản.
   - Monorepo có nhiều gói mang phiên bản riêng: hỏi người dùng gói nào được phát hành.
3. **CHANGELOG**
   - Đổi `## [Chưa phát hành]` thành `## [X.Y.Z] - YYYY-MM-DD`.
   - Thêm một mục `## [Chưa phát hành]` mới, để trống, ở trên cùng.
   - Bổ sung những mục quan trọng còn thiếu.
4. **Số phiên bản:** cập nhật thống nhất trong các manifest có mặt (`package.json`, `pyproject.toml`, `pubspec.yaml`, `build.gradle*`, `pom.xml`, `*.csproj`, `composer.json`, `Cargo.toml`) và lockfile đi kèm (`npm install --package-lock-only`, `uv lock`, …).
5. **Xác nhận:** cho chủ dự án xem phiên bản mới, đoạn CHANGELOG và danh sách file sẽ đổi, rồi hỏi.
6. **Sau khi được xác nhận**
   - Nếu `main` cho commit trực tiếp: commit `chore(release): vX.Y.Z` và tạo tag `git tag -a vX.Y.Z -m "vX.Y.Z"`.
   - Nếu `main` được bảo vệ: tạo nhánh `release/vX.Y.Z` và mở PR. Chỉ gắn tag sau khi PR đã merge.
   - **Hỏi riêng** trước khi chạy `git push`, rồi `git push origin vX.Y.Z`. Lỗi trước khi push thì `git tag -d vX.Y.Z` rồi sửa.
   - Nếu người dùng muốn: `gh release create vX.Y.Z --notes "<đoạn CHANGELOG>"`.
7. **Báo cáo:** tag, commit, link release.

**Bước tiếp:** gợi ý `/de-xuat <mốc tiếp theo trong docs/lo-trinh.md>`.
