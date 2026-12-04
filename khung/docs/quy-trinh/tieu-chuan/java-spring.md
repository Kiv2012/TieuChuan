# Tiêu chuẩn: Java / Spring Boot

> Áp dụng cho: Java 21+ (LTS), Spring Boot 3.x trở lên (Web, Data JPA, Security, Validation), Maven hoặc Gradle; Kotlin trên Spring có ghi chú riêng. Đọc kèm [chung.md](chung.md), [api.md](api.md), [co-so-du-lieu.md](co-so-du-lieu.md). Nguồn tham khảo: Google Java Style Guide, Spring Boot Reference Documentation, Effective Java (J. Bloch), JaCoCo documentation, ECC rules (MIT).

## 1. Cấu trúc thư mục

```text
src/main/java/com/company/app/
├── Application.java
├── common/                    # exception handler, cấu hình security, tiện ích chung
└── order/                     # package theo tính năng
    ├── OrderController.java   # REST: nhận và trả DTO
    ├── OrderService.java      # nghiệp vụ, ranh giới transaction
    ├── OrderRepository.java   # Spring Data
    ├── Order.java             # entity JPA
    └── dto/                   # record request/response
src/main/resources/db/migration/   # Flyway: V1__create_orders.sql
```

- Lớp không cần dùng ngoài package thì để package-private.
- Luồng gọi Controller → Service → Repository; controller không gọi repository trực tiếp, không chứa nghiệp vụ và chỉ làm việc với DTO; entity không ra khỏi tầng service.

## 2. Đặt tên và phong cách

- google-java-format qua Spotless (CI chạy `spotless:check`), hoặc Checkstyle theo cấu hình repo; mỗi file một kiểu public cấp cao nhất.
- `PascalCase` cho class/record/enum, `camelCase` cho method và field, `UPPER_SNAKE_CASE` cho `static final`, package viết thường.
- `record` cho DTO và value object; field `final` mặc định; trả `List.copyOf(...)` thay vì lộ collection nội bộ. Dùng `sealed`, switch expression, pattern matching khi chúng làm code rõ hơn.
- Constructor injection với field `private final` (Lombok `@RequiredArgsConstructor` nếu repo đã dùng Lombok).
- `Optional` chỉ làm kiểu trả về của hàm tìm kiếm; không làm field hay tham số; không gọi `get()` khi chưa kiểm tra.
- Cấu hình gom vào `@ConfigurationProperties` có `@Validated`, không rải `@Value` khắp nơi.
- Kotlin: `data class` cho DTO, `val` mặc định, dùng null-safety thay `Optional`, không dùng `!!`; ktlint + detekt; bật plugin `kotlin-spring` và `kotlin-jpa`.

## 3. Xử lý lỗi và log

- Exception nghiệp vụ kế thừa `RuntimeException` (`OrderNotFoundException`), message có ngữ cảnh (id, trạng thái).
- Một `@RestControllerAdvice` toàn cục chuyển exception thành `ProblemDetail` (RFC 9457) đúng envelope trong [api.md](api.md): đặt `type` là URI của loại lỗi và thuộc tính `code`; bật `spring.mvc.problemdetails.enabled=true` để lỗi của chính Spring MVC cũng theo định dạng này.
- Không `catch (Exception e)` ngoài handler cấp cao nhất; không `e.printStackTrace()`, `System.out.println`.
- SLF4J với placeholder (`log.info("Order {} paid", id)`), không nối chuỗi; log JSON ở production; `traceId` nằm trong MDC. Mẫu `@RestControllerAdvice` trả `ProblemDetail`: xem [tham-khao/mau-code-theo-stack.md](tham-khao/mau-code-theo-stack.md) §5.

## 4. Kiểm thử

- JUnit 5 + AssertJ + Mockito (Kotlin: Kotest/MockK nếu repo đã chọn).
- Unit test service không cần Spring context. Test lát cắt: `@WebMvcTest` cho controller, `@DataJpaTest` cho repository. `@SpringBootTest` chỉ cho vài luồng đầu-cuối quan trọng.
- Test tích hợp với DB thật bằng Testcontainers (`@ServiceConnection`); không thay PostgreSQL/MySQL bằng H2.
- Độ phủ: Maven khai báo goal `check` của JaCoCo (chạy ở phase `verify`); Gradle dùng task `jacocoTestCoverageVerification` (không tự chạy theo `check`, phải nối vào); luật `minimum` 0.80 để build lỗi khi dưới 80%. Kotlin: Kover `koverVerify`. Quy trình: [03-kiem-thu.md](../03-kiem-thu.md).

## 5. Bảo mật

- Spring Security: bean `SecurityFilterChain`, mặc định `anyRequest().authenticated()`; phân quyền bằng `@PreAuthorize` và kiểm tra quyền sở hữu đối tượng trong service. Actuator chỉ mở `health` và `info` ra ngoài.
- `@Valid` trên `@RequestBody` với Jakarta Bean Validation (`@NotBlank`, `@Size`, `@Email`).
- JPQL/SQL dùng tham số (`:name`), không nối chuỗi; truy vấn động dùng Specification hoặc Criteria API.
- Mật khẩu qua `PasswordEncoder` (BCrypt hoặc Argon2). Chỉ tắt CSRF cho API stateless dùng Bearer token; ứng dụng dùng cookie session phải giữ CSRF.
- CI quét dependency (OWASP Dependency-Check hoặc Dependabot). Chi tiết: [05-bao-mat.md](../05-bao-mat.md).

## 6. Hiệu năng

- `@Transactional` đặt ở service, `readOnly = true` cho truy vấn đọc.
- `spring.jpa.open-in-view=false`. Quan hệ dùng `FetchType.LAZY`; tránh N+1 bằng `JOIN FETCH` hoặc `@EntityGraph`; truy vấn chỉ đọc trả projection/DTO. Danh sách dùng `Pageable`, không `findAll()` không giới hạn.
- Cấu hình HikariCP (kích thước pool, timeout); đặt timeout cho `RestClient`/`WebClient`. Theo dõi bằng Micrometer + Actuator.
- Tải nhiều I/O: bật virtual threads (`spring.threads.virtual.enabled=true`, Boot 3.2+) thay vì tự tăng thread pool. Trên JDK 21–23, chờ I/O bên trong `synchronized` sẽ ghim (pin) carrier thread: dùng `ReentrantLock` ở đoạn đó; JDK 24+ đã sửa (JEP 491).

## 7. Lệnh chuẩn

Dùng wrapper có trong repo (`./mvnw`, `./gradlew`; trên Windows là `mvnw.cmd`, `gradlew.bat`). Mỗi ô ghi lệnh Maven trước, Gradle sau.

| Việc | Lệnh |
|---|---|
| Cài đặt | `./mvnw dependency:go-offline` · `./gradlew dependencies` |
| Chạy dev | `./mvnw spring-boot:run` · `./gradlew bootRun` |
| Build | `./mvnw package` · `./gradlew build` |
| Lint | `./mvnw spotless:check checkstyle:check` · `./gradlew spotlessCheck checkstyleMain` (bỏ phần repo không dùng; Kotlin: `./gradlew detekt`) |
| Format | `./mvnw spotless:apply` · `./gradlew spotlessApply` |
| Typecheck | `./mvnw compile` · `./gradlew compileJava` |
| Test | `./mvnw test` · `./gradlew test` |
| Test + độ phủ | `./mvnw verify` (JaCoCo `check`, lỗi khi dưới 80%) · `./gradlew test jacocoTestCoverageVerification` (Kotlin: `koverVerify`) |

## 8. Không được làm

- `@Autowired` trên field; service giữ trạng thái thay đổi dùng chung giữa các request.
- Nối chuỗi trong JPQL/SQL; `permitAll()` rộng cho "chạy được".
- Gọi method `@Transactional` từ chính class đó (self-invocation) mà tưởng transaction có hiệu lực.
- Kotlin: dùng `!!`, hoặc `lateinit var` cho dependency thay vì constructor injection.
