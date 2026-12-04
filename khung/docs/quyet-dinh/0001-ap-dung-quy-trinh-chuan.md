# 0001. Áp dụng bộ quy trình chuẩn làm việc cùng AI

- **Trạng thái:** chấp nhận
- **Ngày:** {{NGAY}}
- **Người quyết định:** chủ dự án

## Bối cảnh và vấn đề

Dự án được làm cùng nhiều trợ lý AI khác nhau (Claude Code, Codex, Cursor, Copilot, Gemini). Nếu không có quy trình chung, mỗi AI và mỗi phiên làm việc sẽ làm theo một kiểu. Hậu quả thường gặp: báo xong khi chưa kiểm tra, làm lan ra ngoài phạm vi, mất ngữ cảnh khi đổi phiên, và quên lý do của các quyết định.

## Yếu tố quyết định

- Chỉ viết một lần mà mọi AI đều đọc được.
- Thủ tục nặng hay nhẹ tùy theo độ lớn của việc. Việc nhỏ không bị bắt viết tài liệu.
- Hiện tại làm một mình, nhưng có thể mở rộng cho cả team mà không phải làm lại.
- Viết bằng tiếng Việt cho dễ đọc.

## Các phương án

1. Bộ quy trình chuẩn riêng: `AGENTS.md`, 10 lệnh tắt theo chuẩn Agent Skills, tài liệu tiếng Việt.
2. Dùng nguyên một framework có sẵn, như spec-kit, BMAD hoặc ECC (everything-claude-code).
3. Không có quy trình, mỗi lần giao việc tự dặn AI.

## Kết quả

**Chọn:** phương án 1. Lý do là cách này gom được điểm mạnh của nhiều framework, bỏ đi phần quá nặng cho một nhóm nhỏ, không bị khóa vào một công cụ duy nhất, và viết bằng tiếng Việt.

### Hệ quả

- Tốt: mọi AI cùng theo một luật. Có hai cổng do người kiểm soát. Có bằng chứng trước khi báo xong. Ngữ cảnh được lưu lại trong file.
- Xấu, chấp nhận được: việc cỡ Vừa phải viết đề xuất trước khi làm. Phải tự cập nhật khi bộ chuẩn có phiên bản mới, bằng cách chạy lại `cai-dat.ps1`.

### Cách xác nhận

Sau mỗi tháng, xem lại `docs/bai-hoc/` và lịch sử commit. Nếu một bước của quy trình liên tục bị bỏ qua thì đơn giản hóa nó. Nếu cùng một lỗi lặp lại thì thêm luật vào AGENTS.md §9.
