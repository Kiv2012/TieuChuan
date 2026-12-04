# Tiêu chuẩn: Chung cho mọi stack

> Áp dụng cho: mọi dự án, mọi ngôn ngữ, cho cả người lẫn AI agent. File tiêu chuẩn của từng stack chỉ bổ sung hoặc ghi đè phần mà ngôn ngữ đó có quy ước riêng. Làm backend thì đọc thêm [api.md](api.md) và [co-so-du-lieu.md](co-so-du-lieu.md). Nguồn tham khảo: The Twelve-Factor App, OWASP Top 10:2025, Google Style Guides, ECC rules (MIT).

## 1. Thứ tự ưu tiên

1. Bảo mật và tính đúng đắn.
2. Quy ước đang có trong repo: đọc code xung quanh và làm theo pattern sẵn có trước khi nghĩ ra cách mới.
3. File tiêu chuẩn của stack, sau đó đến file này.

Nếu quy ước của repo mâu thuẫn với tiêu chuẩn: giữ quy ước của repo trong thay đổi hiện tại, đề xuất sửa trong một thay đổi riêng. Không trộn refactor lớn vào commit sửa lỗi hay thêm tính năng.

## 2. Nguyên tắc thiết kế

- **KISS**: chọn cách đơn giản nhất mà chạy đúng; dễ đọc quan trọng hơn khéo léo.
- **DRY**: gom logic lặp lại thành hàm dùng chung, nhưng chỉ khi sự lặp lại là thật, không phải hai đoạn code tình cờ giống nhau.
- **YAGNI**: không viết tính năng, tham số, lớp trừu tượng "để sau dùng".
- **Bất biến**: tạo object mới thay vì sửa object được truyền vào. Chỉ dùng trạng thái thay đổi được khi có lý do rõ (hiệu năng đã đo, thư viện yêu cầu).
- Logic nghiệp vụ viết thành hàm thuần; đẩy I/O (DB, HTTP, file, thời gian, số ngẫu nhiên) ra rìa để dễ test.

## 3. Cấu trúc và kích thước code

- Tổ chức theo tính năng/miền nghiệp vụ (`orders/`, `billing/`), không theo loại file (`controllers/`, `services/` ở cấp gốc).
- Nhiều file nhỏ, gắn kết cao: thường 200–400 dòng, trần mềm 800 dòng. File test và file sinh tự động được phép dài hơn.
- Hàm dưới 50 dòng, một trách nhiệm; ngoại lệ hợp lý là hàm test và phần markup giao diện (JSX, template), miễn vẫn dễ đọc. Lồng nhau tối đa 4 cấp; dùng early return / guard clause thay vì `if` lồng.
- Không có số hoặc chuỗi "ma thuật": đặt hằng số có tên (`MAX_LOGIN_ATTEMPTS = 5`) hoặc đưa vào cấu hình.
- Hàm có hơn 3–4 tham số thì gom thành một object/struct.

## 4. Đặt tên

- Tên nói rõ biến chứa gì, hàm làm gì, không cần comment giải thích.
- Hàm là động từ (`calculateTotal`), biến và kiểu là danh từ (`invoice`), boolean đọc như mệnh đề (`isActive`, `hasPermission`, `canRetry`).
- Không viết tắt tối nghĩa (`usrMgr`, `tmp2`); viết tắt phổ biến thì được (`id`, `url`, `db`).
- Ghi đơn vị trong tên khi kiểu dữ liệu không thể hiện: `timeoutMs`, `sizeBytes`, `priceVnd`.
- Identifier và tên file bằng tiếng Anh, không dùng tiếng Việt không dấu (`tinhTien`). Kiểu chữ (camelCase, snake_case...) theo file stack.

## 5. Comment và code chết

- Comment giải thích *tại sao* (ràng buộc nghiệp vụ, workaround, lý do chọn cách này), không lặp lại *cái gì* mà code đã nói rõ.
- API public (hàm export, endpoint, lớp dùng chung) có docstring/JSDoc/Javadoc ngắn.
- Không để code bị comment-out, hàm/biến/import không dùng, feature flag đã chết. Lịch sử đã có Git lưu.
- `TODO` phải kèm mã issue: `// TODO(#123): bỏ khi API v1 ngừng hỗ trợ`.
- Comment viết tiếng Việt hoặc tiếng Anh đều được, nhưng thống nhất trong một repo.

## 6. Xử lý lỗi, validate và log

- Validate mọi dữ liệu đi vào tại ranh giới hệ thống (request HTTP, message queue, file, biến môi trường, phản hồi từ dịch vụ bên ngoài) bằng schema. Bên trong lõi được phép tin dữ liệu đã validate.
- Fail fast với thông báo rõ ràng. Không bao giờ nuốt lỗi im lặng (`catch {}` rỗng, `except: pass`, bỏ qua `err`): hoặc xử lý thật, hoặc thêm ngữ cảnh rồi ném tiếp.
- Chuyển lỗi thành phản hồi tại một chỗ tập trung (error handler/middleware). Phân biệt lỗi nghiệp vụ dự kiến với lỗi lập trình.
- Người dùng nhận thông báo dễ hiểu, không có stack trace hay chi tiết nội bộ; log phía server đủ ngữ cảnh để điều tra.
- Log có cấu trúc (JSON), đúng level, kèm request/correlation id. Không log mật khẩu, token, số thẻ, dữ liệu cá nhân nhạy cảm.
- Không dùng `print`/`console.log` thay logger trong code production.

## 7. Cấu hình và bí mật

- Cấu hình đọc từ biến môi trường (Twelve-Factor); cùng một bản build chạy được ở mọi môi trường.
- Validate cấu hình khi khởi động; thiếu biến bắt buộc thì dừng ngay, không chạy nửa vời.
- Không hardcode secret. Commit `.env.example` (chỉ tên biến, giá trị giả), không commit `.env`. Production dùng secret manager.
- Secret đã lộ (commit, log, chat) phải thu hồi và tạo mới; chỉ xóa khỏi lịch sử Git là chưa đủ.

## 8. Thư viện phụ thuộc

- Hỏi trước khi thêm dependency mới (AI agent phải hỏi người phụ trách), nêu lý do, giấy phép, mức độ bảo trì.
- Ưu tiên thư viện đang được bảo trì tích cực, phổ biến, giấy phép tương thích (MIT, Apache-2.0, BSD); kiểm tra lỗ hổng đã biết.
- Không thêm thư viện cho việc vài dòng code làm được; cũng không tự viết lại thứ đã có thư viện chuẩn (crypto, xử lý ngày giờ, validate).
- Commit lockfile; CI cài đúng theo lockfile (`npm ci`, `uv sync --locked`, `go mod download`). Cập nhật dependency định kỳ và chạy audit.

## 9. Kiểm thử

- Độ phủ ≥ 80% cho code mới. Logic nghiệp vụ viết theo TDD: test đỏ → code tối thiểu cho xanh → refactor.
- Mỗi bug fix kèm một test hồi quy tái hiện đúng lỗi; test đó phải fail trước khi sửa.
- Test theo hành vi, cấu trúc Arrange–Act–Assert (Chuẩn bị – Thực hiện – Kiểm tra), tên test mô tả hành vi; test độc lập, không phụ thuộc thứ tự chạy.
- Sửa code chứ không sửa test cho xanh, trừ khi chính test sai. Chi tiết: [03-kiem-thu.md](../03-kiem-thu.md).

## 10. Bảo mật

Mọi thay đổi phải được xét theo OWASP Top 10:2025; quy trình đầy đủ ở [05-bao-mat.md](../05-bao-mat.md). Tối thiểu:

- Kiểm tra quyền ở server cho từng request và từng đối tượng, mặc định từ chối (A01 Broken Access Control).
- Cấu hình an toàn: tắt debug ở production, header bảo mật, CORS hẹp (A02); quét lỗ hổng dependency (A03).
- Băm mật khẩu bằng argon2id/bcrypt, TLS ở mọi nơi, không tự chế thuật toán mã hóa (A04).
- Truy vấn tham số hóa, không ghép input vào SQL, shell, HTML (A05).
- Lỗi và tình huống bất thường phải xử lý theo hướng an toàn: lỗi thì từ chối, không cho qua (A10); log sự kiện bảo mật và có cảnh báo (A09).

## Không được làm

- Tắt lint, bỏ qua test, hạ ngưỡng độ phủ để "cho qua" CI.
- Nuốt lỗi, để code chết hoặc code bị comment-out, để lại log debug.
- Hardcode secret, URL môi trường, số ma thuật.
- Thêm dependency khi chưa được đồng ý; tạo pattern mới khi repo đã có pattern tương đương.
- Sửa lan sang phần không liên quan đến nhiệm vụ đang làm.
