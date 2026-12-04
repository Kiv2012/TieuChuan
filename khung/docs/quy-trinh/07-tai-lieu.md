# Tài liệu

> Tài liệu là bộ nhớ dài hạn của dự án, cho cả người lẫn AI. Viết ít nhưng đúng chỗ.

## 1. Mỗi thông tin một file chủ

Bảng đầy đủ xem ở [00-tong-quan.md](00-tong-quan.md).

| Vai trò | Câu hỏi | File |
|---|---|---|
| Hiến pháp | Làm việc theo luật nào? | `AGENTS.md`, `docs/cau-hinh.yaml` |
| Bản đồ | Hệ thống hiện tại ra sao? | `san-pham.md`, `kien-truc.md`, `dac-ta/` |
| Trạng thái | Đang làm gì, tới đâu? | `lo-trinh.md`, `thay-doi/`, `ban-giao/` |
| Lịch sử | Vì sao lại thành thế này? | `quyet-dinh/`, `bai-hoc/`, `thay-doi/luu-tru/`, `CHANGELOG.md` |
| Hướng dẫn | Làm thế nào cho đúng chuẩn? | `quy-trinh/` (cùng `tieu-chuan/`, `mau/`), lấy từ bộ chuẩn |

Khi một thông tin xuất hiện ở hai nơi, sớm muộn hai nơi sẽ ghi khác nhau. Vì vậy chỉ viết ở file chủ, những chỗ khác đặt link.

## 2. Viết cho AI đọc

- `AGENTS.md` **dưới 200 dòng**. AI đọc file này ở mọi phiên, nên mỗi dòng thừa đều làm loãng các dòng quan trọng.
- Chỉ ghi những gì **AI không tự suy ra được từ code**: lệnh chạy, quy ước ngầm, chỗ dễ hiểu nhầm, quyết định nằm ngoài repo.
- Viết câu khẳng định, cụ thể: "Dùng `pnpm`, không dùng `npm`". Không viết "nên cân nhắc dùng pnpm".
- Không dùng chữ IN HOA hay nhiều dấu chấm than để nhấn mạnh. Hãy viết rõ ràng và giải thích lý do.
- Monorepo thì đặt thêm một `AGENTS.md` trong từng app con. File gần nhất với file đang sửa sẽ được ưu tiên.

## 3. Khi nào viết ADR

Viết ADR trong `docs/quyet-dinh/` khi quyết định **khó đảo ngược** hoặc **người sau sẽ thắc mắc "sao lại làm thế này?"**:

- chọn ngôn ngữ, framework, cơ sở dữ liệu, dịch vụ đám mây;
- chọn kiến trúc (monolith hay microservice, REST hay GraphQL);
- chọn cách xác thực hay cách lưu trữ dữ liệu nhạy cảm;
- quyết định **không** làm một việc mà ai cũng nghĩ là nên làm.

Quy tắc:
- Đánh số tăng dần: `0002-chon-postgresql.md`.
- **Không sửa nội dung ADR đã chấp nhận.** Muốn đổi thì viết ADR mới; ở ADR cũ chỉ đổi dòng trạng thái thành "thay bởi NNNN".
- Dùng mẫu [mau/adr.md](mau/adr.md), theo MADR 4.0.

## 4. Đặc tả sống

- `docs/dac-ta/<mien>/dac-ta.md` mô tả hệ thống **hiện tại**, chia theo miền nghiệp vụ như `xac-thuc` hay `don-hang`.
- Mỗi yêu cầu gắn một mã ổn định (`YC-01`, `YC-02`…), có một câu "PHẢI" và các kịch bản CHO / KHI / THÌ. Kịch bản viết tốt có thể chuyển gần như nguyên văn thành test và đối chiếu 1–1 từ đề xuất sang nhiệm vụ.
- Không sửa đặc tả trực tiếp. Đề xuất ghi phần THÊM, SỬA, BỎ, và `/hoan-tat` gộp vào sau khi code đã xong. Nhờ vậy đặc tả luôn khớp với code.
- Dự án nhỏ, ít nghiệp vụ thì có thể bỏ đặc tả sống, chỉ cần đề xuất và test.

## 5. Bốn loại tài liệu cho người đọc (Diátaxis)

Khi viết tài liệu cho người dùng hoặc cho người mới vào dự án, mỗi trang chỉ nên làm **một** việc:

| Loại | Mục đích | Ví dụ |
|---|---|---|
| Nhập môn | Học bằng cách làm theo | "Chạy dự án lần đầu trong 10 phút" |
| Cách làm | Giải quyết một việc cụ thể | "Cách thêm một endpoint mới" |
| Tra cứu | Tra thông tin chính xác | Danh sách API, biến môi trường |
| Giải thích | Hiểu vì sao | `kien-truc.md`, các file trong `quy-trinh/` |

## 6. Giữ tài liệu cùng nhịp với code

- Tài liệu được cập nhật **trong cùng PR** với code. `/hoan-tat` có bước kiểm tra việc này.
- Thấy tài liệu sai thì sửa ngay, hoặc ghi vào nợ kỹ thuật.
- Một tháng một lần, đọc lại `AGENTS.md` và xóa những dòng không còn đúng hoặc không còn cần.
