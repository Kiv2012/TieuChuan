# Tiêu chuẩn: C# / ASP.NET Core

> Áp dụng cho: .NET 10 (LTS hiện tại) trở lên, C# 14, ASP.NET Core (Minimal API hoặc Controller), EF Core. Đọc kèm [chung.md](chung.md), [api.md](api.md), [co-so-du-lieu.md](co-so-du-lieu.md). Nguồn tham khảo: Microsoft .NET coding conventions, Framework Design Guidelines, tài liệu ASP.NET Core và EF Core, OWASP Top 10:2025.

## 1. Cấu trúc thư mục

```text
MyApp.sln
Directory.Build.props        # Nullable, TreatWarningsAsErrors, AnalysisLevel dùng chung
src/
├── MyApp.Api/               # Program.cs, endpoint, middleware, đăng ký DI
├── MyApp.Application/       # use case, DTO, validator, interface
├── MyApp.Domain/            # entity, value object, quy tắc nghiệp vụ; không phụ thuộc gì
└── MyApp.Infrastructure/    # DbContext EF Core, repository, client bên ngoài
tests/
├── MyApp.UnitTests/
└── MyApp.IntegrationTests/  # WebApplicationFactory + Testcontainers
```

- Phụ thuộc hướng vào trong: Api → Application → Domain; Infrastructure implement interface của Application. Domain không tham chiếu EF Core hay ASP.NET. Trong Application chia theo feature (`Orders/CreateOrder.cs`).
- Mỗi file một type public chính, tên file trùng tên type; namespace file-scoped khớp thư mục. Dự án nhỏ được gộp một project nhưng vẫn giữ thư mục theo lớp.

## 2. Đặt tên và phong cách

- `PascalCase` cho type, method, property, hằng, namespace; `camelCase` cho tham số và biến local; field private `_camelCase`; interface tiền tố `I`; method async hậu tố `Async`.
- Bật `<Nullable>enable</Nullable>`, `<TreatWarningsAsErrors>true</TreatWarningsAsErrors>`, analyzer (`AnalysisMode` Recommended) trong `Directory.Build.props` (mẫu tại [tham-khao/cau-hinh-linter-mau.md](tham-khao/cau-hinh-linter-mau.md) §4); `.editorconfig` ở gốc repo.
- `var` khi kiểu đã rõ ở vế phải; luôn ghi access modifier; `sealed` cho class không thiết kế để kế thừa. `record` cho DTO và value object bất biến; `class` cho entity có định danh; dùng `init`/`required` thay setter công khai.
- DI qua constructor (được dùng primary constructor). Lifetime có chủ đích: Singleton cho service không state, Scoped cho DbContext và dữ liệu theo request, Transient cho worker nhẹ.
- Cấu hình qua Options pattern (`IOptions<T>` + `ValidateOnStart()`), không đọc `Configuration["..."]` rải rác. Async xuyên suốt; mọi API async công khai nhận và truyền `CancellationToken`. Mẫu Minimal API + validation RFC 9457: xem [tham-khao/mau-code-theo-stack.md](tham-khao/mau-code-theo-stack.md) §6.

`Results.ValidationProblem` mặc định trả `errors` dạng dictionary `{ field: [msg] }`, khác mẫu mảng ở [api.md](api.md). Dựng lỗi trong một helper chung bằng `Results.Problem(..., type: ..., extensions: new Dictionary<string, object?> { ["code"] = ..., ["errors"] = ... })`.

## 3. Xử lý lỗi và log

- Lỗi trả cho client là ProblemDetails (RFC 9457) theo [api.md](api.md). Đăng ký `AddProblemDetails()` + `AddExceptionHandler<T>()` (`IExceptionHandler`), rồi gọi `app.UseExceptionHandler()` và `app.UseStatusCodePages()` trong pipeline; thiếu hai lệnh này thì handler không chạy và response lỗi rỗng (404 route, 401, 403) không có body. Trường mở rộng (`code`, `traceId`) thêm qua `CustomizeProblemDetails`. Developer Exception Page chỉ bật ở Development.
- Lỗi nghiệp vụ dự kiến (không tìm thấy, vi phạm quy tắc) trả về dạng kết quả (`Result<T>`, `TypedResults.NotFound()`); exception cụ thể dành cho tình huống bất thường. Chỉ `catch` khi xử lý được hoặc cần thêm ngữ cảnh, sau đó `throw;` (không `throw ex;`).
- Ghi đồng thời: entity cần chống ghi đè có concurrency token `[Timestamp]` (SQL Server `rowversion`, PostgreSQL `xmin`); bắt `DbUpdateConcurrencyException` và trả `409`/`412` theo [api.md](api.md).
- Log có cấu trúc qua `ILogger<T>` với message template (`"Order {OrderId} created"`), không nội suy chuỗi; Serilog hoặc OpenTelemetry làm sink; gắn trace id. `/healthz` và `/readyz` map bằng `MapHealthChecks`.

## 4. Kiểm thử

- xUnit; assertion bằng Shouldly hoặc AwesomeAssertions; mock bằng NSubstitute.
- Tên test `Method_ExpectedResult_WhenCondition`; `tests/` có cấu trúc giống `src/`.
- Integration test đi qua HTTP bằng `WebApplicationFactory<Program>` để kiểm cả auth, validation, serialization; DB thật qua Testcontainers, không dùng EF Core InMemory để kiểm truy vấn.
- Domain và Application unit test không cần DB.

## 5. Bảo mật

- Secret: User Secrets khi dev, biến môi trường hoặc Key Vault ở production; `appsettings*.json` không chứa credential thật.
- Truy vấn luôn tham số hoá (LINQ, Dapper `@param`, `FromSql($"...")`). Không nối chuỗi input vào `FromSqlRaw`/`ExecuteSqlRaw`; cột sort/filter động phải whitelist.
- Validate DTO ở biên (FluentValidation hoặc DataAnnotations); không bind entity trực tiếp từ request (chống mass assignment).
- Dùng auth handler có sẵn (JWT Bearer, cookie, OpenID Connect). Đặt `FallbackPolicy` yêu cầu xác thực mặc định, endpoint công khai ghi rõ `AllowAnonymous`; kiểm quyền theo từng bản ghi trong handler (chống IDOR).
- HTTPS + HSTS; CORS chỉ cho origin cụ thể; `AddRateLimiter` cho endpoint nhạy cảm; antiforgery cho form dùng cookie. Mật khẩu dùng ASP.NET Core Identity (`PasswordHasher`). Chi tiết: [05-bao-mat.md](../05-bao-mat.md).

## 6. Hiệu năng

- Không chặn thread pool: không `.Result`, `.Wait()`, `async void` (trừ event handler).
- EF Core: `AsNoTracking()` cho truy vấn chỉ đọc; `Select` sang DTO thay vì load cả entity; tránh N+1 bằng `Include` hoặc projection; `AsSplitQuery()` khi include nhiều collection; phân trang mọi danh sách. Giữ `IQueryable` đến khi lọc xong, không `ToList()` sớm.
- `DbContext` không thread-safe: không chạy song song nhiều truy vấn trên cùng một context (`Task.WhenAll`), không dùng chung giữa các thread; việc song song hoặc chạy nền dùng `IDbContextFactory<T>`.
- HTTP client qua `IHttpClientFactory`, có timeout và retry (`Microsoft.Extensions.Http.Resilience`). Cache dữ liệu đọc nhiều bằng `HybridCache`/`IDistributedCache`; output caching cho endpoint công khai.
- Chỉ tối ưu cấp phát (`Span<T>`, pooling) sau khi đo bằng BenchmarkDotNet hoặc `dotnet-counters`.

## 7. Lệnh chuẩn

| Việc | Lệnh |
|---|---|
| Cài đặt | `dotnet restore` và `dotnet tool restore` |
| Chạy dev | `dotnet watch --project src/MyApp.Api` |
| Build | `dotnet build -c Release` |
| Lint, format | `dotnet build -warnaserror` (analyzer chạy trong build); `dotnet format`, CI: `dotnet format --verify-no-changes` |
| Typecheck | Nằm trong `dotnet build` (nullable + analyzer) |
| Test, độ phủ | `dotnet test`; `dotnet test /p:CollectCoverage=true /p:Threshold=80 /p:ThresholdType=line` (gói `coverlet.msbuild`, fail khi dưới 80%) |
| E2E | `dotnet test tests/MyApp.E2ETests` (Playwright for .NET, nếu có giao diện) |
| Migration | Dev: `dotnet ef migrations add <Name>`, `dotnet ef database update`. Production: `dotnet ef migrations bundle` (tự động) hoặc `dotnet ef migrations script --idempotent` (cần review SQL) |
| Kiểm lỗ hổng | `dotnet list package --vulnerable --include-transitive` |

## 8. Không được làm

- `.Result`, `.Wait()`, `async void`; bỏ qua `CancellationToken`; dùng chung một `DbContext` giữa các thread.
- `catch (Exception) { }` hoặc `throw ex;`; log bằng chuỗi nội suy `$"..."`.
- Nối chuỗi input vào SQL hoặc `FromSqlRaw`; trả entity EF trực tiếp ra API; bind entity từ request; `dotnet ef database update` thẳng vào production.
- `new HttpClient()` mỗi request; `new` service thay vì DI; static state có thể thay đổi; inject service Scoped vào Singleton (captive dependency).
- Tắt nullable hoặc rải `!` để im cảnh báo; `dynamic` trong logic nghiệp vụ; field `public`.
