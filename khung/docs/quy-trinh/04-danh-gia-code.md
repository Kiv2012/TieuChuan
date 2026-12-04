# Đánh giá code (review)

> Dựa trên google/eng-practices. Cách review từng bước nằm trong lệnh `/danh-gia`.

## 1. Tiêu chuẩn để duyệt

> Duyệt khi thay đổi **làm sức khỏe tổng thể của code tốt lên**, kể cả khi nó chưa hoàn hảo.

- Không đòi hỏi sự hoàn hảo. Nhưng cũng không chấp nhận thay đổi làm code xấu đi.
- Sự thật kỹ thuật và dữ liệu thắng ý thích cá nhân. Về style thì theo linter và tiêu chuẩn, không theo khẩu vị.
- Góp ý nhỏ, không bắt buộc sửa, thì mở đầu bằng `Nhỏ:`.

## 2. Soi cái gì, theo thứ tự quan trọng

1. **Đúng yêu cầu:** có làm đúng đề xuất không, có thiếu hay thừa gì không.
2. **Thiết kế:** code có đặt đúng chỗ không, có hợp với kiến trúc không, có phức tạp hơn mức cần thiết không.
3. **Tính đúng:** trường hợp biên, xử lý lỗi, chạy đồng thời, dữ liệu xấu.
4. **Bảo mật:** theo [05-bao-mat.md](05-bao-mat.md).
5. **Test:** có kiểm tra hành vi thật không, code sai thì test có đỏ không.
6. **Dễ hiểu:** tên gọi, độ dài hàm, comment giải thích "vì sao".
7. **Tài liệu:** đặc tả, kiến trúc, CHANGELOG.

Xem từng dòng code được giao review, và xem cả ngữ cảnh xung quanh chứ không chỉ mấy dòng trong diff.

## 3. Mức độ

| Mức | Ví dụ | Hành động |
|---|---|---|
| NGHIÊM TRỌNG | SQL injection, lộ bí mật, mất dữ liệu, sai yêu cầu chính | Chặn |
| CAO | Lỗi logic có thể xảy ra, thiếu test cho luồng chính | Sửa trước khi hoàn tất |
| TRUNG BÌNH | Khó bảo trì, thiếu một trường hợp biên phụ | Sửa nếu rẻ, nếu không thì ghi nợ kỹ thuật |
| THẤP | Gợi ý, góp ý nhỏ | Tùy |

## 4. Viết nhận xét

- Nhận xét về **code**, không nhận xét về người viết. Nêu **lý do** và **tình huống gây lỗi cụ thể**.
- Đưa hướng sửa, nhưng để người viết tự quyết cách làm chi tiết.
- Khen những chỗ làm tốt. Điều này giúp giữ lại thói quen tốt.

## 5. Nhịp độ

- Review trong vòng **một ngày làm việc**. Nhận xét đầu tiên càng sớm càng tốt.
- Người viết **tự review diff trước** khi nhờ người khác, hoặc chạy `/danh-gia` trong một phiên mới.
- **Review chéo giữa các AI:** AI A viết thì để AI B (của nhà cung cấp khác) chạy `/danh-gia`. Cách này rẻ mà bắt được nhiều lỗi.
