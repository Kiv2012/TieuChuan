# Tiêu chuẩn: Flutter / Dart

> Áp dụng cho: Flutter 3.x, Dart 3.x (null safety, sealed class, pattern matching), Android và iOS (web/desktop nếu có). Đọc kèm [chung.md](chung.md) và [api.md](api.md). Nguồn tham khảo: Effective Dart, hướng dẫn kiến trúc ứng dụng của Flutter (docs.flutter.dev), very_good_analysis, OWASP MASVS.

## 1. Cấu trúc thư mục

```text
lib/
├── main.dart            # khởi tạo DI, chọn môi trường
├── app/                 # MaterialApp, router (go_router), theme
├── core/                # dùng chung: network, error, logger, widgets
└── features/
    └── orders/
        ├── data/        # DTO, datasource, repository implementation
        ├── domain/      # entity, repository interface, use case (Dart thuần)
        └── presentation/  # screen, widget, Cubit/Notifier
test/  integration_test/  # test/ có cấu trúc giống lib/
```

- Trong mỗi feature chia lớp `data / domain / presentation`; `domain` không import Flutter hay package hạ tầng. Feature không import phần nội bộ của feature khác; thứ dùng chung đưa xuống `core/`. Dùng `package:` import, không dùng `../` xuyên feature.
- File sinh tự động (`*.g.dart`, `*.freezed.dart`) không sửa tay; cả dự án thống nhất một cách: commit hoặc gitignore.

## 2. Đặt tên và phong cách

- Theo Effective Dart: `UpperCamelCase` cho class, enum, typedef, extension; `lowerCamelCase` cho biến, hàm, hằng (kể cả `const`); `snake_case` cho file, thư mục, package; thành viên private bắt đầu bằng `_`.
- `final` là mặc định; `const` constructor ở mọi chỗ có thể; state bất biến, cập nhật qua `copyWith` (freezed).
- Null safety: tránh `!` và `late` khi không chắc chắn; dùng `?.`, `??`, pattern matching. Trạng thái màn hình mô hình bằng `sealed class` + `switch` đầy đủ, không nhánh `_`.
- Widget: tách thành class `StatelessWidget` nhỏ thay vì hàm `_buildXxx()`; `build()` thuần, không gọi API, không tạo controller trong `build()`. `analysis_options.yaml` dùng `very_good_analysis` hoặc `flutter_lints` (mẫu tại [tham-khao/cau-hinh-linter-mau.md](tham-khao/cau-hinh-linter-mau.md) §5); merge khi không còn warning.
- State: `setState` cho state cục bộ của một widget; Riverpod hoặc BLoC/Cubit cho state dùng chung, chọn một cho cả dự án. Repository là nguồn dữ liệu duy nhất; widget không gọi HTTP trực tiếp.
- a11y: nút icon có `tooltip` hoặc `Semantics(label: ...)`; vùng chạm ≥ 48×48 dp; tương phản chữ ≥ 4.5:1; hỗ trợ cỡ chữ hệ thống (không cố định chiều cao khối chứa chữ, thử với `textScaler` 2.0); không truyền đạt thông tin chỉ bằng màu. Mẫu `sealed class` + `switch` đầy đủ trong `build()`: xem [tham-khao/mau-code-theo-stack.md](tham-khao/mau-code-theo-stack.md) §8.

## 3. Xử lý lỗi và log

- Bắt lỗi theo kiểu cụ thể (`on DioException catch (e)`), không `catch (e)` chung chung; không bắt `Error` (đó là lỗi lập trình). Tầng data chuyển exception hạ tầng thành lỗi miền (`Failure` hoặc `Result` sealed); presentation chỉ thấy trạng thái, không thấy `DioException`.
- Mọi Future phải `await` hoặc bọc `unawaited()`. Sau `await`, kiểm `context.mounted` trước khi dùng `BuildContext`.
- Bắt lỗi toàn cục qua `FlutterError.onError` và `PlatformDispatcher.instance.onError`, gửi về Crashlytics hoặc Sentry. Log bằng `package:logging` hoặc `logger` thay cho `print`; tắt log chi tiết ở bản release.
- Màn hình có dữ liệu luôn có đủ loading / error (kèm nút thử lại) / empty / data.

## 4. Kiểm thử

- Unit test (`package:test`) cho domain, repository, Cubit/Notifier; widget test (`flutter_test`) cho widget có hành vi; golden test cho UI quan trọng về thiết kế; `integration_test` cho luồng chính trên thiết bị hoặc emulator.
- Mock bằng `mocktail`; ưu tiên fake viết tay cho repository. `bloc_test` cho BLoC; `ProviderContainer` với `overrides` cho Riverpod. Timer và thời gian dùng `fake_async`, không chờ `Future.delayed` thật.
- Widget test kiểm cả a11y: `meetsGuideline(androidTapTargetGuideline)`, `labeledTapTargetGuideline`, `textContrastGuideline`.

## 5. Bảo mật

- APK/IPA dịch ngược được: không hardcode API key hay secret trong code Dart. `--dart-define-from-file` chỉ dành cho cấu hình không bí mật; secret thật để ở backend.
- Token và PII lưu bằng `flutter_secure_storage`, không dùng `SharedPreferences` hay file thường; xoá sạch khi đăng xuất.
- Chỉ HTTPS: chặn cleartext (`network_security_config.xml` trên Android, ATS trên iOS); HTTP client có timeout; cân nhắc certificate pinning cho app rủi ro cao.
- Validate deep link (scheme, host, path) trước khi điều hướng; SQL cục bộ dùng tham số (`whereArgs`, drift). WebView: tắt JavaScript nếu không cần; chặn điều hướng ra ngoài domain tin cậy bằng `NavigationDelegate`.
- Xin quyền tối thiểu, đúng lúc cần; `android:exported="false"` cho component không cần công khai. Bản release build với `--obfuscate --split-debug-info`; không commit keystore hay `key.properties`. Chi tiết: [05-bao-mat.md](../05-bao-mat.md).

## 6. Hiệu năng

- `const` widget ở mọi chỗ có thể; tách widget nhỏ để mỗi lần rebuild chỉ chạm phần cần; dùng `select`/`buildWhen` để giới hạn rebuild.
- Danh sách dài dùng `ListView.builder`/`SliverList`, không dùng `Column` trong `SingleChildScrollView`.
- Không làm việc nặng trong `build()`; tính toán nặng (parse JSON lớn) chạy bằng `Isolate.run`. `dispose()` mọi controller, `StreamSubscription`, `AnimationController`.
- Ảnh mạng dùng `cached_network_image`, đặt `memCacheWidth`/`memCacheHeight` theo kích thước hiển thị (pixel vật lý = kích thước logic × `devicePixelRatio`).
- Đo bằng DevTools ở profile mode (`flutter run --profile`), không đánh giá hiệu năng ở debug mode; tránh `Opacity`/`saveLayer` không cần thiết trong animation.

## 7. Lệnh chuẩn

| Việc | Lệnh |
|---|---|
| Cài đặt | `flutter pub get` |
| Chạy dev | `flutter run --dart-define-from-file=env/dev.json` |
| Build | `flutter build appbundle --release` / `flutter build ipa --release` |
| Sinh code | `dart run build_runner build --delete-conflicting-outputs` |
| Lint, format | `flutter analyze`; `dart format .`, CI: `dart format --output=none --set-exit-if-changed .` |
| Typecheck | Nằm trong `flutter analyze` |
| Test, độ phủ | `flutter test`; `very_good test --min-coverage 80 --exclude-coverage "**/*.g.dart **/*.freezed.dart"` (very_good_cli, fail khi dưới 80%) |
| E2E | `flutter test integration_test` |

## 8. Không được làm

- Logic nghiệp vụ hoặc gọi HTTP trong widget, nhất là trong `build()`; hàm `_buildXxx()` trả về cây widget lớn thay vì tách class.
- Dùng `!`, `late`, `dynamic` cho tiện; bắt `Error` hoặc `catch (e)` chung chung.
- Dùng `BuildContext` sau `await` mà không kiểm `mounted`; quên `dispose()` controller/subscription.
- Trộn nhiều thư viện state management trong một dự án.
- Secret trong code hoặc `--dart-define`; token trong `SharedPreferences`.
- Nút icon không có nhãn semantics; vùng chạm nhỏ hơn 48 dp.
