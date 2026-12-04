# Tiêu chuẩn: TypeScript / Node.js

> Áp dụng cho: Node.js LTS (≥ 22), TypeScript ở chế độ `strict`, NestJS 10+, Express 4/5. Đọc kèm [chung.md](chung.md), [api.md](api.md), [co-so-du-lieu.md](co-so-du-lieu.md). Nguồn tham khảo: goldbergyoni/nodebestpractices, NestJS documentation, typescript-eslint, ECC rules (MIT).

## 1. Cấu trúc thư mục

```text
src/
├── main.ts                     # khởi động: đọc + validate config, dựng app
├── config/                     # schema biến môi trường (Zod/Joi)
├── common/                     # error handler, logger, guard, middleware dùng chung
└── modules/orders/             # một thư mục cho mỗi thành phần nghiệp vụ
    ├── orders.controller.ts    # lớp web: nhận request, gọi service, trả DTO
    ├── orders.service.ts       # nghiệp vụ, không biết req/res
    ├── orders.repository.ts    # truy cập dữ liệu
    ├── dto/                    # schema request/response
    └── orders.service.spec.ts
```

- Không truyền `req`, `res`, `ExecutionContext` hay object của framework web xuống service; service nhận tham số thuần.
- NestJS: mỗi tính năng một `Module`, provider đăng ký qua DI, không tự `new` service. Express: tách `app.ts` (tạo app, middleware) khỏi `server.ts` (`listen`) để test bằng supertest.
- Chỉ import module khác qua phần public của nó (`index.ts` hoặc `exports` của Nest module), không import sâu vào file nội bộ.

## 2. Đặt tên và phong cách

- `tsconfig`: `strict`, `noUncheckedIndexedAccess`, `noImplicitOverride`. ESM hoặc CommonJS thống nhất trong toàn repo.
- File `kebab-case` (NestJS: `orders.service.ts`); biến, hàm `camelCase`; class, interface, type `PascalCase`; hằng số cấp module `UPPER_SNAKE_CASE`.
- Không dùng `any`. Dữ liệu từ bên ngoài là `unknown`, parse bằng schema rồi mới dùng. Hàm export khai báo rõ kiểu tham số và kiểu trả về.
- `interface` cho hình dạng object, `type` cho union/intersection; ưu tiên union chuỗi (`'paid' | 'refunded'`) thay vì `enum`. Bất biến bằng `const`, `readonly`, `Readonly<T>`, spread.
- ESLint (typescript-eslint, flat config) + Prettier; bật `@typescript-eslint/no-floating-promises` (mẫu cấu hình tại [tham-khao/cau-hinh-linter-mau.md](tham-khao/cau-hinh-linter-mau.md) §1).

## 3. Xử lý lỗi và log

- Lớp lỗi riêng kế thừa `Error` như mẫu dưới: gán `this.name` để log và stack hiện đúng tên lớp con, nhận `{ cause }` khi bọc lỗi gốc. Chỉ `throw` object `Error`, không throw chuỗi.
- Một error handler tập trung: middleware `(err, req, res, next)` của Express hoặc `ExceptionFilter` toàn cục của NestJS, chuyển lỗi thành envelope trong [api.md](api.md).
- Bắt `unhandledRejection`/`uncaughtException` để log rồi thoát. Nhận `SIGTERM` thì tắt êm: ngừng nhận request, đóng DB và hàng đợi rồi mới thoát (NestJS: `app.enableShutdownHooks()`; Express: `server.close()`).
- Logger pino (NestJS: `nestjs-pino`), redact `authorization` và `cookie`. Request id lưu trong `AsyncLocalStorage`, không truyền tay qua từng hàm. Mẫu lớp `AppError` (giữ `this.name = new.target.name` và `options?: ErrorOptions` cho `{ cause }`): xem [tham-khao/mau-code-theo-stack.md](tham-khao/mau-code-theo-stack.md) §2.

## 4. Kiểm thử

- Vitest cho dự án mới (Jest nếu repo NestJS đã dùng sẵn); file `*.spec.ts` hoặc `*.test.ts` đặt cạnh code; test API bằng supertest; E2E có giao diện dùng Playwright.
- NestJS + Vitest: build test bằng SWC (`unplugin-swc`). esbuild mặc định của Vitest không hỗ trợ `emitDecoratorMetadata`, thiếu nó DI qua constructor bị hỏng trong test.
- Unit test service với repository giả, tiêm qua DI: `Test.createTestingModule` + `overrideProvider`, không dựng cả app cho unit test.
- Test tích hợp chạy với DB thật bằng Testcontainers hoặc docker compose; không thay PostgreSQL bằng SQLite. Quy trình: [03-kiem-thu.md](../03-kiem-thu.md).

## 5. Bảo mật

- Validate input ở biên: Zod cho Express; NestJS dùng `ValidationPipe({ whitelist: true, forbidNonWhitelisted: true, transform: true })` với class-validator.
- Biến môi trường validate bằng Zod hoặc `@nestjs/config` + Joi; chỉ module config được đọc `process.env`.
- `helmet`, CORS theo danh sách origin, rate limit (`express-rate-limit`, `@nestjs/throttler`), giới hạn kích thước body.
- Không `eval`, `new Function`, `child_process.exec` với dữ liệu từ người dùng (dùng `execFile` với mảng tham số); không deep-merge object từ request vào object có sẵn (prototype pollution).
- CI chạy `pnpm audit --prod`; bật Dependabot hoặc Renovate. Chi tiết: [05-bao-mat.md](../05-bao-mat.md).

## 6. Hiệu năng

- Không chặn event loop: không dùng API `*Sync` (`readFileSync`, `bcrypt.hashSync`) trong luồng xử lý request. Việc nặng CPU đưa sang worker thread hoặc hàng đợi (BullMQ).
- Chạy song song các lời gọi độc lập bằng `Promise.all`; số lượng lớn thì giới hạn đồng thời (`p-limit`).
- Dùng stream cho file và payload lớn, không đọc toàn bộ vào bộ nhớ.
- Tái sử dụng connection pool và HTTP keep-alive; mọi lời gọi ra ngoài có timeout (`AbortSignal.timeout`).

## 7. Lệnh chuẩn

Mặc định dùng pnpm; repo đã dùng npm hoặc yarn thì giữ nguyên. Tên script trong `package.json` đặt đúng như bảng.

| Việc | Lệnh |
|---|---|
| Cài đặt | `pnpm install` (CI: `pnpm install --frozen-lockfile`; npm: `npm ci`) |
| Chạy dev | `pnpm dev` (NestJS: `nest start --watch`) |
| Build | `pnpm build` |
| Lint | `pnpm lint` (`eslint .`) |
| Format | `pnpm format` (`prettier --write .`) |
| Typecheck | `pnpm typecheck` (`tsc --noEmit`) |
| Test | `pnpm test` (`vitest run`) |
| Test + độ phủ | `pnpm test:coverage` (`vitest run --coverage --coverage.thresholds.lines=80`, hoặc đặt `coverage.thresholds` trong `vitest.config.ts`; Jest: `coverageThreshold`), lỗi khi dưới 80% |

## 8. Không được làm

- `any`, `@ts-ignore`, `as unknown as T` để ép kiểu cho qua; khi thật cần thì dùng `@ts-expect-error` kèm lý do.
- Promise không được `await`; truyền hàm `async` vào `forEach`.
- Đọc `process.env` rải rác thay vì qua module config đã validate.
- Truyền `req`/`res` xuống service; đặt logic nghiệp vụ trong controller hoặc middleware.
