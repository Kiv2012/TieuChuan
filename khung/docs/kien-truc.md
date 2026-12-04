# Kiến trúc: {{TEN_DU_AN}}

> Bản đồ hệ thống **như nó đang tồn tại**. `/khoi-tao` tạo ra bản đầu, `/hoan-tat` cập nhật khi cấu trúc thay đổi.
> Lý do cho từng lựa chọn nằm trong [quyet-dinh/](quyet-dinh/). File này chỉ mô tả, không tranh luận.

## Tổng quan

<!-- 2–3 câu cùng một sơ đồ khối. -->

```
[Người dùng] → [Frontend] → [API] → [Cơ sở dữ liệu]
                              └──→ [Dịch vụ ngoài]
```

## Stack

| Lớp | Công nghệ | Phiên bản | ADR |
|---|---|---|---|
| | | | |

## Cấu trúc thư mục

```
_(chưa điền)_
```

## Các module chính

| Module | Trách nhiệm | Thư mục | Phụ thuộc vào |
|---|---|---|---|
| | | | |

## Luồng dữ liệu chính

<!-- Mô tả 1–3 luồng quan trọng nhất, ví dụ đăng nhập, đặt hàng. -->

## Dữ liệu

<!-- Các thực thể chính và quan hệ giữa chúng. Migration nằm ở đâu. -->

## Tích hợp bên ngoài

| Dịch vụ | Dùng để | Cấu hình (biến môi trường) |
|---|---|---|
| | | |

## Triển khai

- Môi trường: dev, staging, production
- Cách triển khai:
- Theo dõi: log, metric, cảnh báo

## Chỗ dễ hiểu nhầm

<!-- Những điểm code trông như A nhưng thực ra là B. Điều nào AI cần nhớ thì chép thêm một dòng vào AGENTS.md §9. -->
