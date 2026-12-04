# Tiêu chuẩn: React Native / Expo

> Áp dụng cho: React Native 0.76+ (New Architecture, Hermes), Expo SDK 52+ với Expo Router, TypeScript `strict`. Đọc kèm [chung.md](chung.md) và [api.md](api.md). Nguồn tham khảo: tài liệu Expo và React Native, React Native Testing Library, OWASP MASVS.

## 1. Cấu trúc thư mục

```text
app/                     # Expo Router: chỉ file route, mỏng
├── _layout.tsx  +not-found.tsx
├── (tabs)/index.tsx
└── orders/[id].tsx
src/
├── features/orders/{api,components,hooks,screens,types.ts}
├── components/ui/       # Button, Text, Screen dùng chung
├── lib/                 # api client, storage, logger
└── theme/               # token màu, spacing, typography
assets/  app.config.ts  eas.json
```

- File trong `app/` chỉ đọc và validate params rồi render screen trong `features/`. URL không khớp route nào rơi vào `+not-found.tsx`.
- Import một chiều: shared → `features` → `app`; feature không import feature khác. Ép bằng ESLint `import/no-restricted-paths`, mỗi feature một zone (mẫu tại [tham-khao/cau-hinh-linter-mau.md](tham-khao/cau-hinh-linter-mau.md) §1).
- Dùng alias `@/` thay vì `../../..`. Khác biệt nền tảng lớn: tách `X.ios.tsx`/`X.android.tsx`; khác biệt nhỏ: `Platform.select`.

## 2. Đặt tên và phong cách

- Quy ước như React web: component `PascalCase`, hook `useXxx`, props có kiểu đặt tên, không `React.FC`, không class component, không `any`.
- Style: một hệ thống cho cả dự án (`StyleSheet.create` ở module scope hoặc NativeWind). Không tạo object style inline ở chỗ render nhiều; màu và spacing lấy từ `theme/`. Tai thỏ, status bar: dùng `react-native-safe-area-context`, không hardcode offset.
- State: `useState` cục bộ → Zustand/Jotai cho state client dùng chung (giữ tối thiểu) → TanStack Query cho dữ liệu server → params của router cho state điều hướng → React Hook Form + Zod cho form. Không chép dữ liệu server vào store.
- Lưu trữ: token và bí mật dùng `expo-secure-store`; dữ liệu thường dùng MMKV hoặc AsyncStorage.
- a11y: phần tử bấm được có `accessibilityRole` và `accessibilityLabel` (nút chỉ có icon thì không được thiếu); trạng thái qua `accessibilityState`; vùng chạm ≥ 44×44 pt (iOS) / 48×48 dp (Android), dùng `hitSlop` khi cần; hỗ trợ Dynamic Type, không cố định chiều cao khối chứa chữ; tương phản ≥ 4.5:1; tôn trọng Reduce Motion. Kiểm bằng VoiceOver và TalkBack trên máy thật. Mẫu route mỏng validate param từ deep link (render `<NotFoundScreen />` tại chỗ): xem [tham-khao/mau-code-theo-stack.md](tham-khao/mau-code-theo-stack.md) §10.

## 3. Xử lý lỗi và log

- Error Boundary ở gốc và cho từng màn hình (Expo Router: export `ErrorBoundary` từ file route), có nút thử lại.
- UI xử lý đủ loading / error / empty / success; lỗi mạng hiển thị rõ và có retry. Validate response API bằng Zod tại biên; không ép kiểu bằng `as`.
- Bản production gửi crash và lỗi về `@sentry/react-native`, có upload source map. Log qua logger wrapper, tắt log chi tiết ở release.
- Dọn subscription, timer, listener trong cleanup của `useEffect`; bỏ qua kết quả async trả về sau khi đã unmount.

## 4. Kiểm thử

- Jest (preset `jest-expo`) + `@testing-library/react-native`; hook test bằng `renderHook`.
- Query theo role, label, text (`getByRole("button", { name: "Xoá" })`); `testID` là cách cuối cùng.
- Mock module Expo (camera, location, secure-store, notifications) ở biên; mock `expo-router` để render màn hình độc lập; mỗi test dùng một `QueryClient` mới.
- E2E bằng Maestro (hoặc Detox) cho luồng chính: đăng nhập, điều hướng chính, giao dịch; chạy trên bản build thật (EAS Build) trước khi phát hành.

## 5. Bảo mật

- Coi bundle JS là công khai: không đặt secret trong code, `app.config.ts` hay `EXPO_PUBLIC_*`. Thao tác cần quyền đi qua backend; phân quyền làm ở server.
- Token lưu trong `expo-secure-store` (Keychain/Keystore), không lưu trong AsyncStorage, MMKV thường hay store được persist. Chỉ HTTPS; cân nhắc certificate pinning cho app rủi ro cao.
- Validate mọi dữ liệu từ ngoài (response API, deep link, push payload) bằng Zod; không cấp quyền dựa trên param chưa kiểm.
- Xin quyền thiết bị tối thiểu, đúng lúc cần, có giải thích; khai báo quyền riêng tư đúng với App Store/Play Store.
- Secret khi build (signing, token CI) để trong EAS secrets; không commit keystore hay provisioning profile. WebView: `originWhitelist` hẹp; không chèn dữ liệu người dùng vào `injectedJavaScript`.
- `npx expo-doctor` và `pnpm audit` trong CI. Chi tiết: [05-bao-mat.md](../05-bao-mat.md).

## 6. Hiệu năng

- Dùng New Architecture và Hermes (mặc định ở Expo SDK mới); kiểm thư viện native có tương thích trước khi thêm.
- Danh sách dùng `FlatList`/`SectionList`, danh sách lớn dùng `FlashList`; `keyExtractor` ổn định, `renderItem` được memo. Không `.map()` danh sách lớn trong `ScrollView`.
- Animation dùng `react-native-reanimated` (chạy trên UI thread); không animate bằng `setState`. Ảnh dùng `expo-image` có cache, kích thước sát kích thước hiển thị.
- Không tạo object, mảng, hàm inline trong props ở chỗ render nhiều; chỉ thêm `React.memo`/`useCallback` khi Profiler cho thấy re-render thật. Hoãn việc không quan trọng sau lần vẽ đầu; lazy-load màn hình nặng.
- Đo bằng React DevTools Profiler, Hermes profiler, Performance Monitor trên bản release; không đánh giá hiệu năng trên bản dev.

## 7. Lệnh chuẩn

| Việc | Lệnh |
|---|---|
| Cài đặt | `pnpm install --frozen-lockfile`; thư viện native: `npx expo install <pkg>` |
| Chạy dev | `npx expo start` (dev build: `npx expo run:android` / `npx expo run:ios`) |
| Build | `eas build --profile production --platform all` |
| Lint, format | `npx expo lint`; `pnpm format` (`prettier --write .`), CI: `prettier --check .` |
| Typecheck | `pnpm typecheck` (`tsc --noEmit`) |
| Test, độ phủ | `pnpm test` (`jest`); `pnpm test:coverage` (`jest --coverage`, `coverageThreshold.global.lines: 80` trong `jest.config.js`, fail khi dưới 80%) |
| E2E | `maestro test .maestro/` (hoặc `detox test`) |
| Kiểm môi trường | `npx expo-doctor`, `npx expo install --check` |

## 8. Không được làm

- Logic nặng trong file route `app/`; import chéo giữa feature; tin param deep link chưa validate.
- Secret trong bundle hoặc `EXPO_PUBLIC_*`; token trong AsyncStorage.
- `.map()` danh sách lớn trong `ScrollView`; `key` bằng index; object style inline trong item của danh sách dài; hardcode màu, kích thước rải rác.
- Fetch trong `useEffect` khi đã có TanStack Query; chép dữ liệu server vào Zustand.
- Đẩy thay đổi native qua OTA (EAS Update); thay đổi native phải build bản mới. Chỉ thử trên simulator trước khi phát hành.
- Nút chỉ có icon mà thiếu `accessibilityLabel`; vùng chạm nhỏ hơn 44 pt.
