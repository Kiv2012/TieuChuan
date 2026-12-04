# Tiêu chuẩn: PHP / Laravel

> Áp dụng cho: PHP 8.3+, Laravel 12/13, Eloquent, Pest hoặc PHPUnit. Đọc kèm [chung.md](chung.md), [api.md](api.md), [co-so-du-lieu.md](co-so-du-lieu.md). Nguồn tham khảo: PSR-12 / PER Coding Style, alexeymezenin/laravel-best-practices, tài liệu Laravel, OWASP Top 10:2025.

## 1. Cấu trúc thư mục

```text
app/
├── Actions/Orders/     # mỗi use case một class (CreateOrderAction)
├── Data/Orders/        # DTO, value object (readonly)
├── Http/
│   ├── Controllers/    # mỏng
│   ├── Requests/       # FormRequest: validate + authorize
│   └── Resources/      # API Resource: định dạng response
├── Models/  Policies/  Jobs/  Events/  Listeners/
└── Services/           # điều phối, adapter cho SDK bên thứ ba
database/{migrations,factories,seeders}
routes/{api.php,web.php,console.php}
tests/{Feature,Unit}
```

- Ngoại lệ có chủ đích so với "tổ chức theo feature" của [chung.md](chung.md): cấp `app/` giữ thư mục theo loại của Laravel, vì lệnh `make:*` và auto-discovery dựa vào quy ước này. `Actions/`, `Data/`, `Http/*` nhóm con theo feature (`Actions/Orders/`); `Models/`, `Policies/` để phẳng cho auto-discovery. Dự án lớn chuyển hẳn sang `app/Domain/<Feature>/`; chọn một kiểu, ghi ADR và giữ nhất quán.
- Luồng: Route → Controller → FormRequest → Action/Service → Model, trả về qua API Resource. Controller chỉ lo HTTP; logic nghiệp vụ không nằm trong controller, model event hay Blade.
- SDK bên thứ ba bọc sau interface trong `Services/` và bind trong ServiceProvider.

## 2. Đặt tên và phong cách

- PSR-12/PER-CS qua Laravel Pint; file mới có `declare(strict_types=1);`; khai báo đủ kiểu tham số, kiểu trả về, kiểu property. PHPStan/Larastan level ≥ 6 (hướng tới 8) không lỗi với code mới; baseline chỉ dành cho code cũ.
- Quy ước Laravel: controller số ít (`OrderController`), model số ít `PascalCase` (`Order`), bảng số nhiều `snake_case` (`orders`), bảng pivot theo thứ tự chữ cái (`order_product`), khoá ngoại `order_id`, tên route `orders.show`, biến và method `camelCase`.
- DTO và value object dùng `readonly class` + constructor promotion; enum PHP thay cho hằng chuỗi. DI qua constructor; trong Action/Service không gọi helper toàn cục như `request()`, `auth()`, `app()`.
- Model khai báo `$fillable` (không `$guarded = []`), kiểu thuộc tính trong `casts()`, quan hệ có kiểu trả về; bật `Model::shouldBeStrict()` ngoài production. Mẫu Controller mỏng gọi Action + API Resource: xem [tham-khao/mau-code-theo-stack.md](tham-khao/mau-code-theo-stack.md) §7.

## 3. Xử lý lỗi và log

- Xử lý exception tập trung trong `bootstrap/app.php` (`->withExceptions(...)`): mọi lỗi API render thành `application/problem+json` (RFC 9457) có `code`, `traceId` theo [api.md](api.md); `APP_DEBUG=false` ở production.
- `ValidationException` mặc định trả `422` với `{message, errors}`: render lại theo envelope của api.md, status `400` (hoặc giữ `422` nếu dự án đã chọn và ghi vào OpenAPI). Lỗi 401, 403, 404 (kể cả model không tìm thấy) cũng dùng cùng envelope.
- Lỗi nghiệp vụ là exception riêng (`OrderAlreadyPaidException`), có `render()`/`report()` khi cần; không trả `false`/`null` để báo lỗi. Nhiều bước ghi DB bọc trong `DB::transaction()`.
- Log qua `Log::` kèm context (`Log::warning('Payment failed', ['order_id' => $id])`); kênh `stack` với `daily` hoặc stderr; error tracking (Sentry hoặc Flare). Trường nhạy cảm của model đưa vào `$hidden`.
- Job trong queue đặt `$tries`, `$backoff` và xử lý `failed()`.

## 4. Kiểm thử

- Pest (ưu tiên cho dự án mới) hoặc PHPUnit, mỗi dự án chỉ dùng một. `tests/Feature` kiểm HTTP: status, JSON, validation, auth/policy; `tests/Unit` kiểm Action, Service, value object.
- Feature test chạm DB chạy trên cùng engine và phiên bản với production (MySQL/PostgreSQL qua Docker hoặc service của CI), cấu hình trong `phpunit.xml`/`.env.testing`; SQLite in-memory chỉ dùng cho test không phụ thuộc SQL đặc thù. Dữ liệu tạo bằng `RefreshDatabase` + factory.
- Fake dịch vụ ngoài: `Http::fake()` + `Http::preventStrayRequests()`, `Queue::fake()`, `Mail::fake()`, `Event::fake()`, `Storage::fake()`.
- Kiểm cả trường hợp bị từ chối: chưa đăng nhập 401, không có quyền 403, dữ liệu sai trả đúng mã đã chọn ở mục 3.

## 5. Bảo mật

- Validate mọi input bằng FormRequest; chỉ ghi DB từ `$request->validated()`, không dùng `$request->all()`.
- Phân quyền bằng Policy/Gate cho từng bản ghi (chống IDOR); route model binding lồng nhau dùng `scopeBindings()`.
- `DB::raw`/`whereRaw` chỉ dùng với binding `?`, không nối chuỗi input; cột sort động phải whitelist. Blade `{{ }}` tự escape; `{!! !!}` chỉ cho nội dung tin cậy đã sanitize.
- CSRF bật cho route web; Sanctum cho API; cookie session `secure`, `http_only`, `same_site=lax`; `throttle` cho đăng nhập và endpoint nhạy cảm. Mật khẩu dùng `Hash::make` (bcrypt/argon2id); dữ liệu nhạy cảm dùng cast `encrypted`.
- File upload: validate `mimes`, `max`, lưu ngoài `public/`, tên file ngẫu nhiên. Ngoài thư mục `config/` thì gọi `config()`, không gọi `env()`; `composer audit` trong CI. Chi tiết: [05-bao-mat.md](../05-bao-mat.md).

## 6. Hiệu năng

- Tránh N+1: eager load bằng `with()`; bật `Model::preventLazyLoading()` ngoài production.
- Chỉ lấy cột cần (`select`); phân trang mọi danh sách (`paginate`, `cursorPaginate`); dữ liệu lớn xử lý bằng `chunkById`/`lazyById`. Index cho cột lọc và khoá ngoại khai báo ngay trong migration.
- Việc chậm (gửi mail, gọi API ngoài, xử lý file) đưa vào queue. Dữ liệu đọc nhiều dùng `Cache::remember` với key và TTL rõ ràng; xoá cache khi dữ liệu thay đổi.
- Production: `php artisan optimize`, bật OPcache, `composer install --no-dev --optimize-autoloader`.

## 7. Lệnh chuẩn

| Việc | Lệnh |
|---|---|
| Cài đặt | `composer install`, `cp .env.example .env`, `php artisan key:generate` |
| Chạy dev | `composer run dev` (server + queue + Vite) hoặc `php artisan serve` |
| Build | `composer install --no-dev -o`, `npm run build`, `php artisan optimize` |
| Lint, format | `vendor/bin/phpstan analyse` (Larastan); `vendor/bin/pint`, CI: `vendor/bin/pint --test` |
| Typecheck | Nằm trong PHPStan/Larastan |
| Test, độ phủ | `php artisan test` (hoặc `vendor/bin/pest`); `php artisan test --coverage --min=80` (cần PCOV hoặc Xdebug, fail khi dưới 80%) |
| E2E | `php artisan dusk` (Laravel Dusk) hoặc Playwright, nếu có giao diện |
| Migration | `php artisan migrate` (production: `php artisan migrate --force`) |
| Kiểm lỗ hổng | `composer audit` |

## 8. Không được làm

- Logic nghiệp vụ trong controller, route closure hoặc Blade; gọi API ngoài đồng bộ trong request khi có thể đưa vào queue.
- Đưa `$request->all()` vào `create()`/`update()`; `$guarded = []`; nối chuỗi input vào `DB::raw`/`whereRaw`; `{!! !!}` với dữ liệu người dùng.
- Truy vấn trong vòng lặp (N+1); `Model::all()` trên bảng lớn.
- Gọi `env()` ngoài thư mục `config/`; `APP_DEBUG=true` ở production; sửa migration đã chạy ở môi trường dùng chung (phải tạo migration mới).
- `dd()`, `dump()`, `var_dump()` còn sót; trả `false` thay vì throw.
