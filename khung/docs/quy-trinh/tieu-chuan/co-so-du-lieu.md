# Tiêu chuẩn: Cơ sở dữ liệu

> Áp dụng cho: PostgreSQL (mặc định cho dự án mới), MySQL 8+, MongoDB 7+, mọi ORM và query builder. Đọc kèm [chung.md](chung.md) và [api.md](api.md). Nguồn tham khảo: PostgreSQL documentation, Use The Index, Luke!, MongoDB Data Modeling docs, ECC database-migrations / postgres-patterns (MIT).

## 1. Thiết kế schema

- Bảng và cột `snake_case`; tên bảng số nhiều (`users`, `order_items`); khóa ngoại `<số ít>_id` (`user_id`).
- Khóa chính: `bigint` identity cho dữ liệu nội bộ; UUIDv7 (sắp theo thời gian) khi ID lộ ra ngoài hoặc sinh ở nhiều nơi. Tránh UUIDv4 làm khóa chính cho bảng lớn.
- Mọi bảng có `created_at`, `updated_at` kiểu có múi giờ, lưu UTC.
- Mặc định `NOT NULL`; chỉ cho phép `NULL` khi "không có giá trị" mang ý nghĩa nghiệp vụ.
- Ràng buộc nằm trong DB chứ không chỉ trong code: `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `CHECK`.
- Tiền dùng `numeric`/`DECIMAL` hoặc số nguyên theo đơn vị nhỏ nhất; không dùng `float`/`double`.
- Chuẩn hóa đến 3NF trước; chỉ phi chuẩn hóa khi đã đo được vấn đề hiệu năng, và ghi lại lý do.
- Soft delete (`deleted_at`) chỉ khi nghiệp vụ cần khôi phục hoặc kiểm toán; khi đã dùng thì index và truy vấn phải loại bản ghi đã xóa.

## 2. Migration

- Mọi thay đổi schema đi qua file migration trong repo, chạy bằng công cụ của stack (Prisma/Drizzle/TypeORM, Alembic, Django migrations, golang-migrate/goose, Flyway/Liquibase). Không sửa tay DB production.
- Không bao giờ sửa migration đã chạy ở môi trường dùng chung (staging, production). Muốn thay đổi thì viết migration mới.
- Production chỉ đi tiến (forward-only): muốn quay lại thì viết migration mới đảo ngược. Mỗi migration phải có đường lùi: phần `down` nếu công cụ hỗ trợ; nếu không (Prisma Migrate không có down, Flyway Community không có undo) thì chuẩn bị migration bù, hoặc dùng expand–contract để bản code trước vẫn chạy được. Thay đổi không đảo ngược được (xóa dữ liệu) thì ghi rõ lý do và sao lưu trước.
- Tách migration schema (DDL) khỏi migration dữ liệu (backfill). Backfill bảng lớn chạy theo lô, không khóa cả bảng.
- Thay đổi phá vỡ dùng expand–contract: thêm cột mới → code ghi cả hai → backfill → code đọc cột mới → xóa cột cũ ở lần deploy sau. Không xóa hay đổi tên cột khi phiên bản code đang chạy còn dùng nó.
- Thêm cột `NOT NULL` vào bảng lớn: thêm cột nullable (hoặc có default) → backfill → thêm ràng buộc.
- Chạy thử migration trên bản sao dữ liệu cỡ production trước; đặt `lock_timeout` để không treo bảng khi chờ khóa.

## 3. Index và truy vấn

- Index mọi cột khóa ngoại và các cột hay dùng để lọc, sắp xếp. Index ghép: cột so sánh bằng đứng trước, cột so sánh khoảng đứng sau (`(status, created_at)`).
- Dùng partial index (`WHERE deleted_at IS NULL`) và covering index (`INCLUDE`) khi phù hợp. Không index tràn lan: mỗi index làm chậm thao tác ghi.
- Truy vấn mới chạy trên bảng lớn phải xem `EXPLAIN (ANALYZE, BUFFERS)` trước khi merge.
- Chỉ `SELECT` các cột cần dùng, không `SELECT *` trong code production. Truy vấn danh sách luôn có `LIMIT`; trang sâu dùng keyset (`WHERE id > :last_id`).
- Tránh N+1: không query trong vòng lặp. Dùng `JOIN`, `IN (...)` theo lô, hoặc eager loading của ORM (`include`, `selectinload`, `select_related`/`prefetch_related`, `JOIN FETCH`/`@EntityGraph`). Test tích hợp nên khẳng định số câu query.

## 4. Giao dịch và đồng thời

- Các thao tác phải cùng thành công hoặc cùng thất bại thì nằm trong một transaction. Transaction ngắn: không gọi HTTP, gửi email hay chờ người dùng bên trong.
- Chống mất cập nhật (lost update) bằng khóa lạc quan (cột `version`), hoặc `SELECT ... FOR UPDATE` khi thật sự cần khóa.
- Sự kiện gửi ra ngoài chỉ phát sau khi commit; dùng outbox pattern nếu cần đảm bảo không mất sự kiện.
- Dùng connection pool có giới hạn và timeout; đặt `statement_timeout` (hoặc tương đương) cho truy vấn.

## 5. Bảo mật

- Luôn dùng truy vấn tham số hóa (placeholder của driver hoặc ORM), kể cả trong raw query. Tên cột/bảng động (ví dụ trong `ORDER BY`) chỉ được lấy từ whitelist trong code.

```ts
// Sai: ghép input vào SQL
db.query(`SELECT * FROM users WHERE email = '${email}'`);
// Đúng: tham số hóa, chỉ lấy cột cần dùng
db.query('SELECT id, email FROM users WHERE email = $1', [email]);
```

- Tài khoản DB của ứng dụng chỉ có quyền tối thiểu, không phải superuser hay owner; tài khoản chạy migration tách riêng.
- Kết nối DB qua TLS. Mã hóa dữ liệu nhạy cảm khi lưu; mật khẩu chỉ lưu dạng băm (argon2id/bcrypt).
- Không chép dữ liệu production về máy cá nhân; seed và test dùng dữ liệu giả.

## 6. Sao lưu và khôi phục

- Production có sao lưu tự động hằng ngày và point-in-time recovery (WAL/binlog); bản sao lưu được mã hóa và lưu ở vùng hoặc tài khoản khác.
- Ghi rõ thời gian lưu giữ (ví dụ 7 ngày PITR, 30 ngày bản hằng ngày) và mục tiêu RPO/RTO.
- Diễn tập khôi phục ít nhất mỗi quý; bản sao lưu chưa từng khôi phục thử thì coi như không có.
- Sao lưu thủ công trước mọi migration rủi ro cao.

## 7. Ghi chú theo hệ quản trị

**PostgreSQL**

- `timestamptz` thay `timestamp`, `text` thay `varchar(255)`, `jsonb` + index GIN cho dữ liệu bán cấu trúc. Bật `pg_stat_statements`.
- `CREATE INDEX CONCURRENTLY` cho bảng đang chạy (không đặt trong transaction). Nếu lệnh lỗi, index bị bỏ lại ở trạng thái `INVALID` (không dùng để đọc nhưng vẫn tốn chi phí ghi): `DROP INDEX CONCURRENTLY` rồi tạo lại.
- Row Level Security cho hệ thống nhiều tenant: thêm `ALTER TABLE ... FORCE ROW LEVEL SECURITY` vì owner của bảng mặc định bỏ qua policy; superuser và role `BYPASSRLS` luôn bỏ qua, nên ứng dụng không kết nối bằng các role này.
- Qua PgBouncer ở chế độ transaction pooling: không dùng tính năng gắn với session (`SET` thay bằng `SET LOCAL`, `LISTEN`, advisory lock cấp session, cursor `WITH HOLD`); prepared statement của driver cần `max_prepared_statements` > 0, nếu không thì tắt ở driver.

**MySQL**: InnoDB, `utf8mb4` + collation `utf8mb4_0900_ai_ci`, `sql_mode` strict. Dùng `DATETIME` và tự lưu UTC thay vì `TIMESTAMP` (giới hạn năm 2038). Bảng lớn đổi schema bằng online DDL (`ALGORITHM=INSTANT` hoặc `INPLACE, LOCK=NONE`) hoặc gh-ost/pt-online-schema-change.

**MongoDB**: thiết kế theo mẫu truy cập (embed khi luôn đọc cùng nhau, reference khi lớn hoặc độc lập); không để mảng tăng không giới hạn. Bật validation `$jsonSchema`. Index theo quy tắc ESR (Equality → Sort → Range). Chặn operator injection: ép kiểu input, từ chối key do người dùng gửi bắt đầu bằng `$` hoặc chứa `.`. Transaction cần replica set. Migration bằng migrate-mongo hoặc script có đánh số phiên bản.

## Không được làm

- Sửa migration đã chạy; sửa tay schema production; dùng `db push`, `synchronize: true`, `ddl-auto=update` ngoài môi trường dev.
- Ghép chuỗi tạo câu SQL; ứng dụng kết nối bằng tài khoản superuser.
- Query trong vòng lặp; truy vấn danh sách không có `LIMIT`.
- Lưu tiền bằng số thực, lưu thời gian không có múi giờ.
- Xóa cột trong cùng lần deploy với việc ngừng dùng cột đó.
