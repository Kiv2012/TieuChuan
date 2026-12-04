---
name: de-xuat
description: Làm rõ yêu cầu, viết de-xuat.md và nhiem-vu.md cho tính năng mới, thay đổi hành vi hoặc tái cấu trúc cỡ Vừa hay Lớn, rồi dừng ở Cổng 1. Không viết code; không dùng cho việc Nhỏ.
argument-hint: "<mô tả tính năng hoặc thay đổi>"
---

# /de-xuat (kết thúc ở Cổng 1)

Yêu cầu: $ARGUMENTS. Nếu trống thì hỏi người dùng.

Trước Cổng 1 chỉ được tạo hoặc sửa file trong `docs/`. Không sửa code, không cài thư viện.

## 1. Ngữ cảnh

- Đọc phần liên quan trong `docs/san-pham.md`, `docs/kien-truc.md`, `docs/dac-ta/`, `docs/quyet-dinh/` và `docs/bai-hoc/`.
- Tìm code liên quan (chỉ đọc) và các mẫu có thể dùng lại.

## 2. Phân loại

- Ghi dòng phân loại theo AGENTS.md §5.
- Nếu là Nhỏ xíu hoặc Nhỏ: nêu kế hoạch ngắn trong chat rồi dừng.
- Xác định loại việc: `tính năng mới`, `thay đổi` hoặc `tái cấu trúc`.

## 3. Làm rõ

- Hỏi lần lượt, mỗi lần một câu. Ưu tiên câu có sẵn lựa chọn, kèm lựa chọn khuyến nghị. Thường 3–7 câu là đủ.
- Dừng khi đã viết được tiêu chí chấp nhận dạng `KHI … THÌ …`.
- Khi có lựa chọn thiết kế thật sự: đưa 2–3 phương án (ưu, nhược, chi phí) và nêu khuyến nghị.
- Chỗ chưa rõ mà không hỏi được thì ghi `[CẦN LÀM RÕ: …]`.

## 4. Viết tài liệu

Tạo thư mục `docs/thay-doi/<YYYY-MM-DD>-<ten-khong-dau>/`, trong đó:

1. **`de-xuat.md`** theo `docs/quy-trinh/mau/de-xuat.md`.
   - Ghi rõ miền đặc tả bị ảnh hưởng.
   - Yêu cầu chia THÊM / SỬA / BỎ, gắn mã ổn định (`YC-01`, `YC-02`…). Mỗi yêu cầu có một câu "PHẢI" và kịch bản CHO / KHI / THÌ.
2. **`nhiem-vu.md`** theo `docs/quy-trinh/mau/nhiem-vu.md`.
   - Mỗi nhiệm vụ làm trong 15–60 phút, ghi rõ file, test, lệnh kiểm tra, kết quả mong đợi và điền bảng đối chiếu `YC-xx` → Nhiệm vụ → Test.
   - Không chép code vào kế hoạch.
3. **Nếu là việc Lớn hoặc đổi kiến trúc:**
   - viết thêm `thiet-ke.md` và ADR;
   - tách việc thành các thay đổi cỡ Vừa;
   - ghi tất cả vào `docs/lo-trinh.md`.
   - Thư mục của việc Lớn chỉ giữ `thiet-ke.md` và danh sách thay đổi con. Lưu trữ thư mục này khi mọi thay đổi con đã Xong.

## 5. Thẩm định đặc tả (Spec-Verify)

- [ ] Mọi mã yêu cầu `YC-xx` trong `de-xuat.md` đều ánh xạ sang ít nhất một nhiệm vụ và một test cụ thể trong bảng đối chiếu của `nhiem-vu.md`.
- [ ] Phần SỬA / BỎ khớp với đặc tả hiện có trong `docs/dac-ta/<mien>/dac-ta.md` (không mâu thuẫn ngầm với yêu cầu cũ chưa bị sửa/bỏ).
- [ ] Không có nhiệm vụ nào nằm ngoài phạm vi "Làm" của `de-xuat.md`.
- [ ] Không còn `[CẦN LÀM RÕ]`, hoặc phần còn lại được nêu rõ ở Cổng 1.
- [ ] Không trái với AGENTS.md §4, tiêu chuẩn code và các ADR.
- [ ] Mọi thư viện mới đều có lý do.

## 6. Cổng 1

Trình bày:
- tóm tắt trong 3–5 dòng;
- phạm vi làm và không làm;
- số nhiệm vụ;
- rủi ro;
- câu hỏi còn mở;
- đường dẫn tới các file vừa viết.

Hỏi **"Duyệt đề xuất này chứ?"** rồi dừng.

- **Được duyệt:**
  1. Đặt `Trạng thái: Đã duyệt (<YYYY-MM-DD>)` trong `de-xuat.md`.
  2. Thêm một dòng vào bảng "Thay đổi" của `docs/lo-trinh.md`, trạng thái `Đã duyệt`.
  3. Nếu repo dùng git: tạo nhánh `<loai>/<ten>` từ `main` mới nhất, rồi chạy `git add docs`, sau đó `git commit -m "docs(<phạm vi>): đề xuất <ten>"`.
  4. Gợi ý mở phiên mới, chạy `/thuc-hien <ten>`.
- **Chưa được duyệt:** sửa theo góp ý, rồi quay lại bước 5.
