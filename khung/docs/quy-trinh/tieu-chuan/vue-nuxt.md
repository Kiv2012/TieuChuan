# Tiêu chuẩn: Vue 3 + Nuxt

> Áp dụng cho: Vue 3.4+ (Composition API, `<script setup lang="ts">`), Pinia, Vue Router, Nuxt 3/4, Vite. Đọc kèm [chung.md](chung.md) và [api.md](api.md). Nguồn tham khảo: Vue Style Guide chính thức, tài liệu Nuxt 4, eslint-plugin-vue, Pinia.

## 1. Cấu trúc thư mục

```text
app/                      # srcDir của Nuxt 4 (Vue SPA: src/)
├── pages/  layouts/  middleware/  plugins/
├── components/           # dùng chung, không biết nghiệp vụ (BaseButton.vue)
├── composables/          # useXxx dùng chung (auto-import)
├── features/orders/{components,composables,api,stores,types.ts}
└── app.config.ts         # cấu hình public, không chứa secret
server/
├── api/orders/[id].get.ts
└── utils/
nuxt.config.ts
```

- Import một chiều: shared → `features` → `pages`/`layouts`; feature không import feature khác. Ép bằng ESLint `import/no-restricted-paths`, mỗi feature một zone (mẫu tại [tham-khao/cau-hinh-linter-mau.md](tham-khao/cau-hinh-linter-mau.md) §1).
- `pages/` chỉ mỏng: lấy params, gọi composable của feature, render. `features/` không tự auto-import: khai báo thêm trong `components.dirs`/`imports.dirs` hoặc import tường minh.
- Code chỉ chạy server (DB, secret, gọi dịch vụ bên thứ ba) nằm trong `server/`; `app/` không import từ `server/`. Đọc `nuxt.config.ts` (`srcDir`, `dir.*`, alias) trước khi giả định đường dẫn.

## 2. Đặt tên và phong cách

- Chỉ `<script setup lang="ts">` + Composition API; không Options API, mixin trong code mới. Thứ tự block: `<script setup>`, `<template>`, `<style scoped>`; một component mỗi file.
- Theo Vue Style Guide: tên component nhiều từ, `PascalCase` (`OrderCard.vue`); component cơ sở tiền tố `Base`, component chỉ dùng một lần tiền tố `The`; composable `useXxx`; store `useXxxStore`.
- Props `defineProps<Props>()`, emit dạng tuple `defineEmits<{ cancel: [id: string] }>()`, `v-model` dùng `defineModel`. Không sửa trực tiếp prop. `v-for` luôn có `:key` ổn định (id, không index); không đặt `v-if` cùng phần tử với `v-for`.
- Reactivity: `ref` là mặc định; `reactive` chỉ cho object nhóm và không gán lại cả object. Destructure `reactive`/store phải qua `toRefs`/`storeToRefs`. `computed` phải thuần (không side effect, không async). Dọn timer/listener trong `onUnmounted`.
- State: `ref` cục bộ → `provide`/`inject` với `InjectionKey` cho cây con → Pinia (setup store) cho state client dùng rộng. Dữ liệu server: Nuxt dùng `useFetch`/`useAsyncData`, Vue SPA dùng `@tanstack/vue-query`; không chép vào Pinia. Nuxt: state chia sẻ dùng `useState('key')` hoặc Pinia.
- a11y: thẻ ngữ nghĩa, `<label for>` cho mọi input, `aria-label` cho nút chỉ có icon, `alt` cho ảnh; không `@click` trên `div`. Tương phản chữ ≥ 4.5:1; vùng bấm ≥ 24×24px (WCAG 2.2 AA), khuyến nghị 44×44px; focus luôn nhìn thấy. Bật `eslint-plugin-vuejs-accessibility`. Mẫu `<script setup lang="ts">` với `useFetch`: xem [tham-khao/mau-code-theo-stack.md](tham-khao/mau-code-theo-stack.md) §11.

## 3. Xử lý lỗi và log

- Server route báo lỗi bằng `throw createError({ status: 404, statusText: '...' })`; từ Nuxt 4.3 `statusCode`/`statusMessage` đã deprecated. Trang lỗi chung `error.vue`; `<NuxtErrorBoundary>` cho khu vực có thể hỏng riêng. Vue SPA: `app.config.errorHandler` gửi lỗi về Sentry, `onErrorCaptured` cho boundary cục bộ.
- Màn hình có dữ liệu xử lý đủ loading / error / empty / success (dựa vào `status`).
- `$fetch` trong handler sự kiện có try/catch và thông báo cho người dùng (`role="alert"`). Log bằng `consola` (có sẵn trong Nuxt), lỗi client gửi về Sentry.

## 4. Kiểm thử

- Vitest + `@vue/test-utils` (hoặc `@testing-library/vue`); Nuxt dùng `@nuxt/test-utils` (`mountSuspended`, `mockNuxtImport`, `registerEndpoint`). E2E bằng Playwright cho luồng chính, chạy trên bản build.
- Test qua giao diện công khai: props, emit, slot, DOM hiển thị. `await` mọi `trigger`/`setValue`; dùng `flushPromises` cho promise.
- Pinia: `createTestingPinia({ createSpy: vi.fn })` khi test component; `setActivePinia(createPinia())` trước mỗi test store.
- Composable chỉ dùng reactivity thì gọi trực tiếp; composable có lifecycle/`inject` thì test qua component host.

## 5. Bảo mật

- `v-html` chỉ với nội dung tin cậy; nội dung người dùng phải sanitize bằng DOMPurify trước. Không biên dịch template từ input; không để người dùng điều khiển `:is`.
- `:href`/`:src` không chặn `javascript:`: chỉ cho phép `http`, `https`, `mailto`. Không bind chuỗi người dùng vào `:style` hay thuộc tính sự kiện.
- Secret chỉ đặt ở root `runtimeConfig` (server). `runtimeConfig.public`, `app.config.ts`, `VITE_*`, `useState` và kết quả `useFetch` đều lộ ra client.
- Server route validate input bằng `readValidatedBody`/`getValidatedQuery`/`getValidatedRouterParams` + Zod, và kiểm quyền trên từng bản ghi. Chống SSRF: không đưa input người dùng vào URL `$fetch` phía server; allowlist host.
- SSR gọi backend thì chuyển cookie bằng `useRequestFetch()`. Session trong cookie `httpOnly`; không lưu token trong `localStorage` hay store được persist. `pnpm audit` trong CI; chi tiết: [05-bao-mat.md](../05-bao-mat.md).

## 6. Hiệu năng

- Mục tiêu Core Web Vitals: LCP < 2.5s, INP < 200ms, CLS < 0.1.
- Dữ liệu hiển thị lần đầu dùng `useFetch`/`useAsyncData` (không fetch lại khi hydrate); `$fetch` chỉ cho hành động người dùng. Thu gọn payload bằng `pick`/`transform`.
- Request độc lập chạy song song. `await useFetch` chặn điều hướng đến khi có dữ liệu; dữ liệu không quan trọng dùng `lazy: true` (không chặn, phải xử lý `status === 'pending'`). Dùng `routeRules` cho prerender/SWR theo route.
- Component nặng dùng tiền tố `Lazy` (Nuxt) hoặc `defineAsyncComponent`; route lazy-load bằng `import()`. Ảnh qua `<NuxtImg>` có kích thước; object lớn dùng `shallowRef`; danh sách dài cần ảo hoá.
- Ưu tiên `computed` thay cho `watch` + gán state; tránh `deep: true` trên object lớn.

## 7. Lệnh chuẩn

| Việc | Lệnh |
|---|---|
| Cài đặt | `pnpm install --frozen-lockfile` (Nuxt tự chạy `nuxt prepare` ở postinstall) |
| Chạy dev | `pnpm dev` (`nuxt dev` hoặc `vite`) |
| Build | `pnpm build` (`nuxt build` hoặc `vite build`); trang tĩnh: `pnpm generate` (`nuxt generate`) |
| Lint, format | `pnpm lint` (`eslint .` với `@nuxt/eslint` hoặc `eslint-plugin-vue`), `pnpm format` (`prettier --write .`); CI: `prettier --check .` |
| Typecheck | `pnpm typecheck` (`nuxt typecheck` hoặc `vue-tsc --noEmit`) |
| Test, độ phủ | `pnpm test` (`vitest run`); `pnpm test:coverage` (`vitest run --coverage.enabled --coverage.thresholds.lines=80`, fail khi dưới 80%) |
| E2E | `pnpm exec playwright test` |

## 8. Không được làm

- Options API, mixin, `this.$parent` trong code mới; import chéo giữa feature; import thủ công composable Nuxt đã auto-import; tự gọi `createApp`/`createRouter` trong Nuxt.
- `v-if` cùng phần tử với `v-for`; thiếu `:key` hoặc `:key` bằng index; sửa trực tiếp prop; destructure store/`reactive` làm mất reactivity.
- `export const x = ref()` ở phạm vi module trong Nuxt (rò state giữa các request SSR); `$fetch` cho dữ liệu render lần đầu (fetch hai lần).
- Secret trong `runtimeConfig.public`, `app.config.ts` hoặc `VITE_*`; `v-html` với nội dung người dùng chưa sanitize.
- Chỉ dựa vào snapshot test.
