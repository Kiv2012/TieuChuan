# Kiểm thử

> Test để chứng minh hệ thống làm đúng yêu cầu, không phải để có con số độ phủ đẹp.

## 1. Chu trình TDD

```
ĐỎ      viết test cho hành vi mong muốn, chạy và thấy fail đúng lý do
XANH    viết lượng code ít nhất để test pass
GỌN     tái cấu trúc code và test, chạy lại và vẫn xanh
```

- Bắt buộc với **logic nghiệp vụ** và **sửa lỗi**, tức là phải có test hồi quy trước khi sửa.
- Không bắt buộc với code giao diện thuần, file cấu hình hay prototype dùng một lần. Nhưng luồng chính vẫn phải có test ở tầng cao hơn.
- "Fail đúng lý do" nghĩa là fail vì thiếu tính năng, không phải vì lỗi cú pháp hay lỗi import.

## 2. Các loại test

| Loại | Kiểm tra gì | Số lượng | Tốc độ |
|---|---|---|---|
| Unit | Một hàm hoặc lớp, logic thuần | Nhiều | Mili giây |
| Integration | Nhiều thành phần cùng lúc: API với DB, service với hàng đợi | Vừa | Giây |
| E2E | Luồng của người dùng thật qua giao diện hoặc API | Ít, chỉ cho luồng chính | Chục giây |

Integration test nên dùng hạ tầng thật chạy trong container (ví dụ Testcontainers) thay vì mock DB.

Khi cần thêm: **contract test** (Pact) cho API dùng giữa nhiều dịch vụ, **mutation test** (Stryker, mutmut) để đo test có thật sự bắt lỗi, **load test** (k6) cho luồng chịu tải trước khi phát hành.

## 3. Viết test tốt

- **Đặt tên theo hành vi:** `tra_ve_loi_khi_email_da_ton_tai`, `should reject expired token`. Không đặt tên kiểu `test1` hay `testCreateUser`.
- **Ba phần:** Chuẩn bị (Arrange), Thực hiện (Act), Kiểm tra (Assert). Mỗi test chỉ kiểm tra một hành vi.
- **Kiểm tra hành vi, không kiểm tra cách cài đặt.** Tái cấu trúc mà không đổi hành vi thì test không được fail.
- **Chỉ mock ở biên hệ thống:** mạng, thời gian, số ngẫu nhiên, dịch vụ ngoài. Không mock chính code đang được test.
- **Độc lập:** các test không phụ thuộc thứ tự chạy, không dùng chung trạng thái, và tự dọn dữ liệu sau khi chạy.
- **Trường hợp biên:** rỗng, null, 0, số âm, giá trị cực lớn, ký tự Unicode (tiếng Việt có dấu), trùng lặp, chạy đồng thời.
- Dữ liệu test dùng builder hoặc factory. Không chép dữ liệu thật của khách hàng.

## 4. Độ phủ

- Mục tiêu: **≥ 80% cho code mới hoặc code bị đổi**. Toàn repo thì tăng dần, không được giảm.
- Độ phủ cao không có nghĩa là test tốt. Tự hỏi: *"Nếu tôi sửa sai dòng này, có test nào đỏ không?"*.
- Phần khó test, như code tích hợp phần cứng hay code sinh tự động, thì loại khỏi phép đo và ghi rõ lý do.

## 5. Khi AI viết test

AI hay mắc những lỗi sau:

| Lỗi | Cách phát hiện |
|---|---|
| Test chỉ gọi hàm mà không kiểm tra kết quả | Đọc phần Assert |
| Test lặp lại logic của code nên luôn xanh | Thử sửa sai code xem test có đỏ không |
| Mock quá nhiều nên không còn gì thật để kiểm tra | Đếm số mock, so với phần code thật |
| Sửa test cho khớp với code sai | Đối chiếu với tiêu chí chấp nhận trong đề xuất |

## 6. Test chập chờn (flaky)

- Không bỏ qua và không chạy lại cho tới khi xanh. Phải tìm nguyên nhân: thời gian, thứ tự chạy, mạng, dữ liệu dùng chung.
- Nếu tạm thời phải tắt một test, đánh dấu nó và ghi vào "Nợ kỹ thuật" trong `docs/lo-trinh.md`, kèm hạn sửa.
