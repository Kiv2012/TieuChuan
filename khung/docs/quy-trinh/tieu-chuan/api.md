# Tiêu chuẩn: Thiết kế API REST/HTTP

> Áp dụng cho: mọi API HTTP/JSON do dự án cung cấp, bất kể stack. Đọc kèm [chung.md](chung.md) và [co-so-du-lieu.md](co-so-du-lieu.md). Nguồn tham khảo: RFC 9110 (HTTP Semantics), RFC 9457 (Problem Details), OpenAPI 3.1, OWASP API Security Top 10.

## 1. OpenAPI là hợp đồng

- Spec OpenAPI 3.1 là hợp đồng giữa backend, frontend, mobile và đối tác. File `openapi.yaml` nằm trong repo (viết tay, hoặc sinh từ code rồi commit kết quả) và được review như code.
- API công khai hoặc dùng chung giữa nhiều team: viết spec trước (contract-first), duyệt xong mới code.
- CI lint spec (Spectral hoặc Redocly CLI) và chặn thay đổi phá vỡ tương thích (oasdiff). Client/SDK sinh từ spec, không viết tay.
- Mỗi endpoint có mô tả, schema request/response, ví dụ, các mã lỗi có thể trả về và yêu cầu xác thực.

## 2. Tài nguyên và URL

- Danh từ số nhiều, chữ thường, `kebab-case`: `/api/v1/order-items`. Không có động từ trong URL (`/getUsers`).
- Quan hệ sở hữu dùng tài nguyên con, tối đa 2 cấp: `/users/{id}/orders`.
- Hành động không phải CRUD thì dùng tiết kiệm: `POST /orders/{id}/cancel`.
- Lọc, sắp xếp, chọn trường bằng query: `?status=paid&sort=-createdAt&fields=id,total`.
- Trường JSON dùng `camelCase` cho dự án mới; dự án đã dùng `snake_case` thì giữ nguyên. Không trộn hai kiểu.
- Thời gian theo ISO 8601 có múi giờ, trả về UTC (`2026-01-15T10:30:00Z`). ID trả dạng chuỗi. Tiền là số nguyên theo đơn vị nhỏ nhất hoặc chuỗi decimal, kèm mã tiền tệ; không dùng số thực.

## 3. Phương thức và mã trạng thái

| Phương thức | Dùng cho | Thành công |
|---|---|---|
| `GET` | Đọc, không có tác dụng phụ | `200` |
| `POST` | Tạo mới, kích hoạt hành động | `201` + header `Location`; `202` nếu xử lý nền |
| `PUT` | Thay thế toàn bộ (idempotent) | `200` hoặc `204` |
| `PATCH` | Cập nhật một phần | `200` |
| `DELETE` | Xóa (idempotent) | `204` |

Mã lỗi: `400` request sai định dạng hoặc không qua validation · `401` chưa xác thực · `403` đã xác thực nhưng không đủ quyền · `404` không tồn tại (hoặc không được phép biết là tồn tại) · `409` trùng lặp, xung đột trạng thái · `412` sai phiên bản khi dùng `If-Match` · `422` dữ liệu đúng hình thức nhưng vi phạm quy tắc nghiệp vụ · `429` vượt giới hạn, kèm `Retry-After` · `500` lỗi không lường trước · `503` tạm ngưng.

Framework có mặc định khác (FastAPI trả `422` cho lỗi validation) thì chọn một quy ước, ghi vào OpenAPI và dùng thống nhất trong dự án. Không trả `200` kèm `"success": false`.

## 4. Định dạng phản hồi và lỗi

- Một tài nguyên: trả object trực tiếp. Danh sách: `{ "data": [...], "meta": {...} }`.
- Mọi lỗi dùng một envelope chung theo RFC 9457 (`Content-Type: application/problem+json`), gồm `type`, `title`, `status`, `code`, `detail`, `traceId` và `errors: [{ field, code, message }]` (mẫu JSON đầy đủ tại [tham-khao/mau-code-theo-stack.md](tham-khao/mau-code-theo-stack.md) §1).

- `type` là URI tuyệt đối định danh loại lỗi (mỗi `code` một `type`), nên trỏ tới trang mô tả lỗi. Không dùng `about:blank` khi có trường mở rộng như `code`, `errors`: theo RFC 9457 §4.2.1, giá trị này nghĩa là lỗi không có gì thêm ngoài mã HTTP.
- `code` là hằng số `UPPER_SNAKE_CASE`, không đổi khi sửa câu chữ của `title`/`detail`. Client dựa vào `code`, không phân tích câu thông báo.
- Không lộ stack trace, câu SQL, đường dẫn file, tên bảng trong lỗi. Lỗi `500` chỉ trả thông báo chung và `traceId`.

## 5. Phân trang, lọc, sắp xếp

- Mọi endpoint danh sách phải phân trang; `limit` mặc định 20, tối đa 100.
- Ưu tiên phân trang bằng cursor (`?cursor=...&limit=20`, trả `meta.nextCursor`) cho dữ liệu lớn, feed, cuộn vô hạn; cursor là chuỗi mờ (opaque, ví dụ base64 của khóa sắp xếp), client không tự tạo. Offset (`?page=2&pageSize=20`, trả `meta.total`) chỉ dùng cho bảng quản trị cần nhảy trang.
- Chỉ cho lọc và sắp xếp theo danh sách trường được phép (whitelist), và các trường đó phải có index.

## 6. Phiên bản và tương thích

- Phiên bản major nằm trên URL: `/api/v1/...`. Chỉ tăng khi có thay đổi phá vỡ.
- Không phá vỡ: thêm endpoint, thêm trường vào response, thêm tham số tùy chọn. Client phải bỏ qua trường lạ.
- Phá vỡ: đổi tên hoặc xóa trường, đổi kiểu, thêm trường bắt buộc vào request, đổi ý nghĩa mã lỗi.
- Phiên bản cũ được duy trì theo thời hạn đã công bố (ví dụ 6 tháng); báo trước bằng header `Deprecation` và `Sunset`.

## 7. Idempotency và đồng thời

- `GET`, `PUT`, `DELETE` phải idempotent. `POST` tạo tài nguyên quan trọng (đơn hàng, thanh toán) nhận header `Idempotency-Key` (UUID do client sinh).
- Server ghi key trước khi xử lý (trạng thái `processing`, ràng buộc `UNIQUE` để hai request không cùng chiếm key) và lưu kết quả khi xong (ví dụ 24 giờ). Gửi lại cùng key trả đúng kết quả cũ; body khác trả `422`; request trước cùng key chưa xong thì trả `409`.
- Chống ghi đè lẫn nhau bằng `ETag` + `If-Match` (sai thì `412`) hoặc cột `version` (xem [co-so-du-lieu.md](co-so-du-lieu.md)).

## 8. Validate tại ranh giới

- Validate path, query, header, body bằng schema ngay ở lớp HTTP, trước khi vào service (Zod/class-validator, Pydantic, Bean Validation, validator của Go).
- Từ chối hoặc loại bỏ tường minh các trường không khai báo; không bind thẳng body vào entity DB (mass assignment).
- Giới hạn kích thước body, độ dài chuỗi, số phần tử mảng, kiểu và dung lượng file upload.

## 9. Bảo mật và vận hành

- Xác thực bằng `Authorization: Bearer <token>`; không đặt token hay mật khẩu trong URL. Chỉ phục vụ qua HTTPS.
- Kiểm tra quyền trên từng đối tượng: người dùng A không được đọc `/orders/{id}` của B (lỗi số 1 của OWASP API Top 10).
- Rate limit theo người dùng/IP, chặt hơn cho đăng nhập, đăng ký, gửi OTP.
- CORS chỉ cho các origin đã biết; không dùng `*` khi có cookie/credentials.
- Đặt timeout cho mọi lời gọi ra ngoài; chỉ retry thao tác idempotent, có backoff.
- Nhận và trả `X-Request-Id` (hoặc `traceparent`) để lần vết. Có `/healthz` (còn sống) và `/readyz` (sẵn sàng nhận tải).

## Không được làm

- Động từ trong URL; `200` cho mọi kết quả; lỗi trả về dạng chuỗi tự do.
- Trả entity DB trực tiếp (lộ `passwordHash`, trường nội bộ) thay vì response schema/DTO.
- Đổi hợp đồng mà không cập nhật OpenAPI, hoặc phá vỡ tương thích trong cùng một phiên bản.
- Endpoint danh sách không phân trang, hoặc chấp nhận `limit=100000`.
