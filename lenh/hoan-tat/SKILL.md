---
name: hoan-tat
description: Đóng một thay đổi qua Cổng 2. Kiểm điều kiện, xin chủ dự án xác nhận, rồi mới cập nhật đặc tả, CHANGELOG, lộ trình, lưu trữ thư mục thay đổi và merge hoặc tạo PR. Không dùng khi chưa qua /kiem-tra và /danh-gia.
argument-hint: "<tên thư mục thay đổi>"
disable-model-invocation: true
---

# /hoan-tat (Cổng 2)

Thay đổi: $ARGUMENTS. Nếu trống thì lấy thư mục có trạng thái "Đã làm" trong `docs/thay-doi/`; có nhiều thì hỏi.
Nếu là bản sửa lỗi không có thư mục thay đổi: bỏ qua các phần đặc tả, lộ trình và lưu trữ, nhưng vẫn ghi CHANGELOG (nhóm Sửa lỗi) và vẫn phải qua Cổng 2.

## 1. Điều kiện (chỉ đọc)

Chạy script kiểm chứng đi kèm lệnh này (`scripts/kiem-dieu-kien.ps1 "<thư mục thay đổi>"` hoặc `sh scripts/kiem-dieu-kien.sh "<thư mục thay đổi>"`), đồng thời rà đủ 5 điều kiện:

- [ ] Mọi ô trong `nhiem-vu.md` đã được tick. Ô nào chưa tick thì phải có lý do ghi ở mục "Lệch kế hoạch".
- [ ] Không còn thay đổi chưa commit, ngoại trừ `bao-cao.md` (sẽ được commit cùng tài liệu ở bước 3.7).
- [ ] Lần `/kiem-tra` gần nhất là SẴN SÀNG và chạy **sau** commit code cuối cùng.
- [ ] `/danh-gia` không còn mục NGHIÊM TRỌNG hoặc CAO chưa xử lý.
- [ ] Nhánh không bị tụt sau nhánh chính: nếu có remote thì chạy `git fetch origin main` rồi kiểm tra `git log --oneline HEAD..origin/main`; nếu không có remote thì kiểm tra `git log --oneline HEAD..main`. Nếu có kết quả thì nhánh đang tụt sau.

Thiếu điều kiện nào thì dừng và nói rõ cách xử lý. Ví dụ, nhánh tụt sau `origin/main` (hoặc `main`) thì: merge `origin/main` (hoặc `main`) vào nhánh tính năng, chạy lại `/kiem-tra`, rồi chạy lại `/hoan-tat`. **Bước này không sửa file nào.**

## 2. Cổng 2

Trình bày:
- Tóm tắt thay đổi trong 3–5 dòng.
- Khối BÁO CÁO KIỂM TRA mới nhất và kết luận review.
- `git log --oneline main..HEAD` và `git diff --stat main...HEAD`.
- Những tài liệu sẽ cập nhật: đặc tả, kiến trúc, CHANGELOG, bài học.
- Phương án, chọn một:
  - (a) squash merge vào `main`;
  - (b) push rồi tạo PR theo `.github/pull_request_template.md`;
  - (c) chỉ commit trên nhánh, để chủ dự án tự merge.

Hỏi **"Xác nhận hoàn tất theo phương án nào?"** rồi dừng.
Bị từ chối: không đụng tới file nào, ghi lại góp ý.

## 3. Sau khi được xác nhận (làm trên nhánh tính năng)

1. **Đặc tả** (nếu `dac_ta_song: true` trong `docs/cau-hinh.yaml`): gộp các phần THÊM / SỬA / BỎ (giữ nguyên mã `YC-xx`) của `de-xuat.md` vào `docs/dac-ta/<mien>/dac-ta.md`. Nếu chưa có file thì tạo theo `docs/quy-trinh/mau/dac-ta.md`.
2. **Kiến trúc:** cập nhật `docs/kien-truc.md` nếu cấu trúc hoặc luồng dữ liệu thay đổi.
3. **CHANGELOG:** ghi vào mục `## [Chưa phát hành]` của `CHANGELOG.md`, dùng các nhóm Thêm / Thay đổi / Ngừng hỗ trợ / Gỡ bỏ / Sửa lỗi / Bảo mật.
4. **Bài học:** nếu có lỗi bị sửa sai 2 lần hoặc một cái bẫy bất ngờ, viết vào `docs/bai-hoc/` theo mẫu. Nếu nên thành luật thì đề xuất thêm một dòng cho AGENTS.md §9.
5. **Trạng thái:**
   - Đặt `Xong (xác nhận <YYYY-MM-DD>)` ở dòng trạng thái của `de-xuat.md`.
   - Trong dòng tương ứng của `docs/lo-trinh.md`: đặt trạng thái `Xong` và đổi cột "Thư mục" thành `docs/thay-doi/luu-tru/<ten>`.
6. **Lưu trữ:**
   - Tạo `docs/thay-doi/luu-tru/` nếu chưa có.
   - Chuyển thư mục `docs/thay-doi/<ten>` vào đó bằng lệnh di chuyển thường của hệ điều hành, không dùng `git mv`.
   - Nếu đây là thay đổi con cuối cùng của một việc Lớn thì chuyển luôn thư mục cha.
7. **Commit tài liệu:** `git add -A docs CHANGELOG.md`, rồi `git commit -m "docs(<phạm vi>): hoàn tất <ten>"`.
8. **Làm theo phương án đã chọn:**
   - (a) `git switch main`, rồi `git pull --ff-only` nếu có remote, rồi `git merge --squash <nhanh>` và `git commit -m "<loại>(<phạm vi>): <mô tả>"`. Gặp xung đột thì dừng và báo, không tự giải quyết.
   - (b) `git push -u origin <nhanh>`, sau đó tạo PR (`gh pr create` nếu có). Phần "Bằng chứng" của PR dán khối kiểm tra.
   - (c) dừng ở đây.
9. **Báo cáo:** commit hoặc link PR. Hỏi chủ dự án có xóa nhánh đã merge không.

**Bước tiếp:** gợi ý `/de-xuat <mốc tiếp theo trong docs/lo-trinh.md>`. Nếu mục "Chưa phát hành" đã đủ cho một bản thì gợi ý `/phat-hanh`.
