# Tiêu chuẩn: React + Next.js

> Áp dụng cho: React 19, Next.js 15–16 (App Router, Server/Client Components), Vite + React SPA, TypeScript `strict`. Đọc kèm [chung.md](chung.md) và [api.md](api.md). Nguồn tham khảo: alan2207/bulletproof-react, tài liệu React 19 và Next.js App Router, WCAG 2.2.

## 1. Cấu trúc thư mục

```text
src/
├── app/              # Next: route, layout, page. Vite: router.tsx, provider.tsx, routes/
├── features/
│   └── orders/{api,components,hooks,stores,types.ts}
├── components/ui/    # component dùng chung, không biết nghiệp vụ
├── hooks/  lib/  config/  types/
└── testing/          # test-utils, MSW handlers
```

- Import một chiều: shared (`components`, `hooks`, `lib`, `types`) → `features` → `app`. Feature không import feature khác; ghép chúng ở tầng `app`. Import trực tiếp file, tránh barrel `index.ts` lớn (làm hỏng tree-shaking). Ép ranh giới bằng ESLint `import/no-restricted-paths`, mỗi feature một zone sinh tự động từ danh sách thư mục (mẫu cấu hình đầy đủ tại [tham-khao/cau-hinh-linter-mau.md](tham-khao/cau-hinh-linter-mau.md) §1).

- File route trong `app/` chỉ mỏng: đọc params, gọi hàm của feature, render. Module chỉ chạy ở server (DB, secret) có `import "server-only"`.

## 2. Đặt tên và phong cách

- Component `PascalCase` (`OrderCard.tsx`), hook `useXxx`, props có kiểu tên `XxxProps` (không `React.FC`); handler nội bộ `handleSubmit`, prop nhận vào `onSubmit`. Không `any` (dùng `unknown` rồi thu hẹp).
- Chỉ function component + hooks; `eslint-plugin-react-hooks` bật `rules-of-hooks` và `exhaustive-deps` ở mức error.
- Server Component là mặc định. Chỉ thêm `"use client"` ở dòng 1 khi cần state, effect, event handler hoặc API trình duyệt; đẩy ranh giới client xuống lá sâu nhất có thể.
- State: `useState` cục bộ → nâng lên cha chung → Context (giá trị ít đổi: theme, auth, locale) → Zustand/Redux Toolkit cho state client dùng rộng. Dữ liệu server do RSC hoặc TanStack Query/SWR quản lý, không chép vào store. Bộ lọc, phân trang để trên URL search params. Không lưu state tính ra được.
- Form gửi Server Action: `<form action={formAction}>` + `useActionState` (trả `[state, formAction, isPending]`), lỗi validation nằm trong `state`. Cần validate phức tạp phía client thì thêm React Hook Form, dùng chung schema Zod với server.
- a11y: dùng thẻ ngữ nghĩa (`button`, `nav`, `main`, `label`), không gắn `onClick` vào `div`. Mọi input có `<label htmlFor>`; nút chỉ có icon có `aria-label`; ảnh có `alt` (trang trí: `alt=""`). Tương phản chữ ≥ 4.5:1; vùng bấm ≥ 24×24px (WCAG 2.2 AA), khuyến nghị 44×44px; focus luôn nhìn thấy; tôn trọng `prefers-reduced-motion`. Bật `eslint-plugin-jsx-a11y`. Mẫu Server Component mỏng đọc `await params`: xem [tham-khao/mau-code-theo-stack.md](tham-khao/mau-code-theo-stack.md) §9.

## 3. Xử lý lỗi và log

- Mỗi route segment quan trọng có `error.tsx` và `not-found.tsx`; mỗi `<Suspense>` có Error Boundary (`react-error-boundary`) bọc ngoài. SPA: boundary ở gốc và từng khu vực lớn. UI xử lý đủ loading, error, empty, success.
- Lỗi dự kiến (validation, hết quyền) được Server Action trả về dạng giá trị `{ ok: false, error }` cho `useActionState`; chỉ throw lỗi bất ngờ để boundary bắt.
- `catch (e: unknown)` rồi thu hẹp kiểu; thông báo lỗi trên UI có `role="alert"`. Server log bằng logger có cấu trúc, lỗi client gửi về Sentry.

## 4. Kiểm thử

- Vitest + React Testing Library + `@testing-library/user-event`; mock mạng bằng MSW. Mỗi repo một runner (dự án Next cũ dùng Jest thì giữ Jest). Async Server Component kiểm bằng E2E Playwright; logic của Server Action, hook, util tách ra hàm để unit test.
- Query theo thứ tự `getByRole` → `getByLabelText` → `getByText`; `getByTestId` là cuối cùng. `await` mọi `user.*`, dùng `findBy*`/`waitFor` thay `setTimeout`. Không snapshot test cho component; component quan trọng chạy thêm `vitest-axe`.

## 5. Bảo mật

- Server Action và Route Handler là endpoint công khai: validate input bằng Zod, xác thực và kiểm quyền trên từng bản ghi ngay trong action. Không dựa vào việc ẩn nút ở UI hay vào `proxy.ts` (trước Next 16: `middleware.ts`).
- Biến `NEXT_PUBLIC_*`/`VITE_*` nằm trong bundle client, chỉ chứa giá trị công khai. Không truyền object có trường nhạy cảm từ Server xuống Client Component. Không public source map ở production.
- `dangerouslySetInnerHTML` chỉ khi bắt buộc và sanitize bằng DOMPurify ngay tại chỗ dùng. Kiểm scheme URL trước khi gắn vào `href`/`src` (chỉ `http:`, `https:`, `mailto:`); `target="_blank"` kèm `rel="noopener noreferrer"`.
- Session trong cookie `httpOnly; Secure; SameSite=Lax`, không lưu token trong `localStorage`.
- CSP có `frame-ancestors 'none'`. Nonce (sinh trong `proxy.ts`) cho CSP chặt nhất nhưng buộc mọi trang render động: mất static, ISR, PPR và cache CDN. Trang cần tĩnh thì dùng SRI (`experimental.sri`) hoặc CSP tĩnh trong `next.config` (phải nới `'unsafe-inline'`); ghi lựa chọn vào ADR. `pnpm audit` trong CI; chi tiết: [05-bao-mat.md](../05-bao-mat.md).

## 6. Hiệu năng

- Mục tiêu Core Web Vitals: LCP < 2.5s, INP < 200ms, CLS < 0.1; JS trang ứng dụng ≤ ~300KB gzip.
- Fetch ở server (RSC), chạy song song bằng `Promise.all`, tránh waterfall; `<Suspense>` để stream từng phần. Không fetch trong `useEffect` khi đã có RSC/TanStack Query/SWR.
- Cache khai báo rõ ràng. Next 16 bật `cacheComponents`: đánh dấu `"use cache"` kèm `cacheLife`/`cacheTag`, sau khi ghi gọi `updateTag`/`revalidateTag`. Chưa bật: `fetch` mặc định không cache (từ Next 15), tự đặt `revalidate`/tag.
- `next/image` có `width`/`height`, `preload` (Next 15: `priority`) chỉ cho ảnh LCP; font qua `next/font`. Vite: ảnh WebP/AVIF, `loading="lazy"` dưới màn hình đầu. Thư viện nặng tách bằng `next/dynamic` hoặc `React.lazy`; danh sách dài dùng TanStack Virtual.
- Bật React Compiler (Next 16: `reactCompiler: true`; Vite: `babel-plugin-react-compiler`) thay cho `useMemo`/`useCallback`/`memo` viết tay. Chưa bật thì chỉ memo khi React Profiler cho thấy re-render tốn kém.

## 7. Lệnh chuẩn

| Việc | Lệnh |
|---|---|
| Cài đặt | `pnpm install --frozen-lockfile` |
| Chạy dev | `pnpm dev` (`next dev` hoặc `vite`) |
| Build | `pnpm build` (`next build` hoặc `vite build`) |
| Lint, format | `pnpm lint` (`eslint .`), `pnpm format` (`prettier --write .`); CI: `prettier --check .` |
| Typecheck | `pnpm typecheck` (`tsc --noEmit`) |
| Test, độ phủ | `pnpm test` (`vitest run`); `pnpm test:coverage` (`vitest run --coverage.enabled --coverage.thresholds.lines=80`, fail khi dưới 80%) |
| E2E | `pnpm exec playwright test` |

## 8. Không được làm

- Import chéo giữa feature, import `app/` từ `features/`; `"use client"` ở layout/page gốc cho tiện; import module server-only vào Client Component.
- `any`, `@ts-ignore` không ghi lý do; tắt `react-hooks/exhaustive-deps`; `key={index}` cho danh sách đổi thứ tự.
- Fetch trong `useEffect` hoặc dùng effect để đồng bộ state dẫn xuất; `setState` trong lúc render.
- `dangerouslySetInnerHTML` với dữ liệu chưa sanitize; secret trong `NEXT_PUBLIC_*`/`VITE_*`; token trong `localStorage`; chỉ kiểm quyền ở client.
- `div` có `onClick` thay cho `button`; input không label hoặc dùng placeholder thay label; snapshot test thay cho test hành vi.
