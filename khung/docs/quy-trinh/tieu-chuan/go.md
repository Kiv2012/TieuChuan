# Tiêu chuẩn: Go

> Áp dụng cho: Go 1.24+ (module mode), dịch vụ HTTP với `net/http` hoặc chi/gin/echo, truy cập DB bằng pgx hoặc sqlc. Đọc kèm [chung.md](chung.md), [api.md](api.md), [co-so-du-lieu.md](co-so-du-lieu.md). Nguồn tham khảo: Effective Go, uber-go/guide, google/styleguide (Go), Go Code Review Comments, Go release notes.

## 1. Cấu trúc thư mục

```text
cmd/api/main.go           # chỉ nối dây: đọc config, tạo dependency, chạy server
internal/
├── order/                # một package cho mỗi miền nghiệp vụ
│   ├── handler.go        # HTTP: decode, validate, gọi service, encode
│   ├── service.go
│   ├── repository.go     # truy cập DB (pgx/sqlc)
│   └── service_test.go
└── platform/             # db, logger, middleware, config dùng chung
migrations/
```

- Code của dự án nằm trong `internal/`, chỉ tạo `pkg/` khi thật sự cho repo khác import. Package đặt theo miền (`order`, `payment`), không theo loại (`models`, `utils`, `helpers`).
- Interface khai báo ở phía sử dụng, nhỏ (1–3 method). Hàm nhận interface, trả struct.
- Không dùng biến toàn cục có thể thay đổi hay `init()` có tác dụng phụ; truyền dependency qua constructor (`NewService(repo, logger)`).
- Router: `http.ServeMux` từ Go 1.22 đã nhận method và tham số đường dẫn (`mux.HandleFunc("GET /orders/{id}", h.get)`, đọc bằng `r.PathValue("id")`); chỉ thêm chi/gin/echo khi cần hơn thế.
- Công cụ dev (sqlc, mockery, stringer) khai báo bằng directive `tool` trong `go.mod` (`go get -tool <path>`, Go 1.24) và chạy bằng `go tool <tên>`, thay cho file `tools.go`.

## 2. Đặt tên và phong cách

- Tên package ngắn, chữ thường, một từ, không gạch dưới. Không lặp tên package trong tên kiểu: `order.Service`, không phải `order.OrderService`.
- `MixedCaps`; từ viết tắt giữ nguyên kiểu chữ (`userID`, `HTTPClient`, `ParseURL`). Tên ngắn cho phạm vi hẹp (`i`, `r`), dài hơn cho phạm vi rộng.
- `ctx context.Context` là tham số đầu tiên của mọi hàm có I/O; không lưu context trong struct.
- Getter không có tiền tố `Get` (`u.Name()`). Interface một method đặt tên đuôi `-er` (`Reader`, `Notifier`).
- Enum bắt đầu từ `iota + 1` để zero value nghĩa là "chưa đặt". Thiết kế kiểu sao cho zero value dùng được.
- ID lộ ra API theo [api.md](api.md) và [co-so-du-lieu.md](co-so-du-lieu.md): UUIDv7 (`uuid.UUID`, `uuid.NewV7()`), không trả `int64` tự tăng.

## 3. Xử lý lỗi và log

- Luôn kiểm tra `err` và chỉ xử lý một lần: hoặc log, hoặc trả về kèm ngữ cảnh (`fmt.Errorf("get order %s: %w", id, err)`), không làm cả hai.
- So sánh lỗi bằng `errors.Is`/`errors.As`, không so chuỗi. Lỗi sentinel: `var ErrNotFound = errors.New("order: not found")`.
- Không `panic` cho lỗi thông thường; chỉ panic khi lỗi lập trình lúc khởi động. Tầng HTTP có middleware `recover`.
- Log có cấu trúc bằng `log/slog` (JSON handler ở production), kèm `request_id`. Mẫu repository dịch `pgx.ErrNoRows` sang lỗi miền: xem [tham-khao/mau-code-theo-stack.md](tham-khao/mau-code-theo-stack.md) §4; mẫu `.golangci.yml` tại [tham-khao/cau-hinh-linter-mau.md](tham-khao/cau-hinh-linter-mau.md) §3.

## 4. Kiểm thử

- `go test -race` với table-driven test và `t.Run`; thêm `t.Parallel()` khi các case độc lập. Test HTTP handler bằng `net/http/httptest`.
- Ưu tiên fake tự viết cho interface nhỏ; cần mock thì dùng code sinh tự động (gomock, mockery).
- Test tích hợp với DB thật qua testcontainers-go, tách bằng build tag `integration`. Fixture để trong `testdata/`; so sánh struct bằng `go-cmp` (`cmp.Diff`). Quy trình: [03-kiem-thu.md](../03-kiem-thu.md).

## 5. Bảo mật

- SQL dùng placeholder (`$1`) qua `database/sql`, pgx hoặc sqlc; không dựng câu SQL bằng `fmt.Sprintf`.
- `http.Server` phải đặt `ReadHeaderTimeout`, `ReadTimeout`, `WriteTimeout`, `IdleTimeout`; giới hạn body bằng `http.MaxBytesReader`.
- Mọi lời gọi ra ngoài có `context.WithTimeout`; `http.Client` tự tạo có `Timeout`, không dùng `http.DefaultClient`.
- Token và secret sinh bằng `crypto/rand`, không dùng `math/rand`. HTML dùng `html/template`. `exec.Command` truyền tham số tách rời, không qua shell.
- CI chạy `govulncheck ./...` và `gosec ./...`. Chi tiết: [05-bao-mat.md](../05-bao-mat.md).

## 6. Hiệu năng

- Đo bằng benchmark (`go test -bench . -benchmem`) và `pprof` trước khi tối ưu. Cấp phát trước khi biết kích thước (`make([]T, 0, n)`); nối chuỗi trong vòng lặp bằng `strings.Builder`.
- Mọi goroutine phải có cách dừng (context, đóng channel) và được chờ kết thúc (`errgroup`, `sync.WaitGroup`). Giới hạn đồng thời bằng `errgroup.SetLimit` hoặc worker pool; channel mặc định không buffer hoặc buffer 1.
- Tắt êm: `main` lấy context từ `signal.NotifyContext(ctx, os.Interrupt, syscall.SIGTERM)`; khi context bị hủy thì gọi `srv.Shutdown` với context có timeout để chờ request đang chạy xong, rồi mới đóng DB.
- Cấu hình pool DB (`MaxConns`/`MaxOpenConns`, thời gian sống kết nối); luôn `defer rows.Close()` và kiểm tra `rows.Err()`.

## 7. Lệnh chuẩn

| Việc | Lệnh |
|---|---|
| Cài đặt | `go mod download` |
| Chạy dev | `go run ./cmd/api` |
| Build | `go build -o bin/api ./cmd/api` |
| Lint | `go vet ./... && golangci-lint run` |
| Format | `gofmt -w . && goimports -w .` |
| Typecheck | `go build ./...` (trình biên dịch kiểm tra kiểu) |
| Test | `go test -race ./...` |
| Test + độ phủ | POSIX/Bash: `go test -race -coverprofile=coverage.out ./... && go tool cover -func=coverage.out \| awk '/^total:/ { print; if ($3+0 < 80) exit 1 }'` · PowerShell: `go test -race -coverprofile=coverage.out ./...; if ([double]((go tool cover -func=coverage.out \| Select-String '^total:') -replace '.*\s([\d.]+)%$','$1') -lt 80) { exit 1 }` |
| Dọn module, quét lỗ hổng | `go mod tidy` · `govulncheck ./...` |

## 8. Không được làm

- Bỏ qua lỗi (`_ = f()`, `v, _ := g()` với hàm có trả lỗi), hoặc vừa log vừa trả lỗi.
- `panic` cho lỗi nghiệp vụ; gọi `log.Fatal` ngoài `main`; `init()` mở kết nối DB.
- Goroutine không có điều kiện dừng; dùng `time.Sleep` để đồng bộ.
- Lưu `context.Context` trong struct; dùng `context.Background()` giữa luồng xử lý request.
