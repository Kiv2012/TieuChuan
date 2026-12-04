# Thiết kế: <Tên thay đổi>

> Chỉ cần viết khi việc thuộc mức Lớn hoặc khi có thay đổi kiến trúc. Đề xuất: [de-xuat.md](de-xuat.md).

## Bối cảnh hiện tại

<!-- Phần hệ thống liên quan đang hoạt động thế nào. Dẫn tới docs/kien-truc.md. -->

## Thiết kế đề xuất

### Thành phần

| Thành phần | Trách nhiệm | Vị trí trong code |
|---|---|---|
| | | |

### Luồng dữ liệu

```
<người dùng> → <thành phần A> → <thành phần B> → <lưu trữ>
```

### Giao diện và hợp đồng

<!-- API (method, đường dẫn, request, response, mã lỗi), sự kiện, kiểu dữ liệu công khai. -->

### Dữ liệu

<!-- Bảng hoặc collection mới hay đổi, migration, chỉ mục, cách xử lý dữ liệu cũ. -->

## Yêu cầu phi chức năng

- Hiệu năng:
- Bảo mật:
- Khả năng mở rộng:
- Theo dõi (log, metric):

## Triển khai và quay lui

<!-- Thứ tự triển khai, feature flag, cách quay lại nếu có sự cố. -->

## Quyết định cần ghi ADR

- [ ] `docs/quyet-dinh/NNNN-<ten>.md`: <quyết định>

## Tách thành các thay đổi cỡ Vừa

1. <thay đổi 1>: phụ thuộc: không
2. <thay đổi 2>: phụ thuộc: 1
