# Vận hành sau phát hành

> Những gì cần có để biết hệ thống đang chạy đúng, phát hành an toàn và xử lý khi có sự cố.

## 1. Quan sát được

- Log có cấu trúc (JSON), có mức log và mã yêu cầu (request ID) xuyên suốt các dịch vụ. Không log dữ liệu nhạy cảm.
- Hai endpoint kiểm tra sức khỏe: `/healthz` (tiến trình còn sống) và `/readyz` (sẵn sàng nhận yêu cầu, đã kết nối được DB và các phụ thuộc).
- Metric tối thiểu theo RED: số yêu cầu, tỷ lệ lỗi, độ trễ. Nhiều dịch vụ thì dùng OpenTelemetry.
- Dịch vụ quan trọng có SLO (ví dụ 99,5% yêu cầu thành công mỗi tháng) và cảnh báo khi sắp vượt ngưỡng. Cảnh báo nào cũng phải có việc cụ thể để làm.

## 2. Phát hành an toàn

- Tính năng rủi ro đặt sau feature flag, để tắt được mà không cần deploy lại.
- Nền tảng hỗ trợ thì phát hành dần (canary): một phần nhỏ người dùng trước.
- Đổi cơ sở dữ liệu theo expand–contract: thêm cấu trúc mới → chuyển code sang dùng → bỏ cấu trúc cũ ở bản sau (xem `tieu-chuan/co-so-du-lieu.md`).
- Trước khi deploy phải biết cách quay lui (xem [06-phat-hanh.md](06-phat-hanh.md) §4).

## 3. Xử lý sự cố

| Mức | Ví dụ | Phản ứng |
|---|---|---|
| SEV1 | Sập toàn bộ, mất hoặc lộ dữ liệu | Xử lý ngay, dừng mọi việc khác |
| SEV2 | Tính năng chính hỏng với nhiều người | Trong vài giờ |
| SEV3 | Lỗi có cách tránh | Trong tuần |
| SEV4 | Lỗi nhỏ | Xếp lịch bình thường |

Thứ tự xử lý:
1. Ghi mốc thời gian.
2. **Giảm thiệt hại trước, tìm nguyên nhân sau**: quay lui, tắt flag, chặn tính năng.
3. Thông báo cho người bị ảnh hưởng.
4. Sửa bằng `/sua-loi`.
5. Viết postmortem cho SEV1 và SEV2.

## 4. Hotfix

Khi bản đang chạy có lỗi gấp mà `main` đã có thay đổi chưa phát hành:

1. Tạo nhánh `hotfix/<ten>` từ tag đang chạy.
2. Sửa bằng `/sua-loi`.
3. Ra bản PATCH bằng `/phat-hanh` trên nhánh hotfix.
4. Merge nhánh hotfix trở lại `main`.

## 5. Postmortem (không đổ lỗi)

Ghi vào `docs/bai-hoc/`, gồm:
- diễn biến theo thời gian;
- nguyên nhân gốc;
- vì sao không phát hiện sớm hơn;
- các việc phòng ngừa, mỗi việc có người làm và có hạn.

Mục tiêu là sửa hệ thống, không phải tìm người có lỗi.
