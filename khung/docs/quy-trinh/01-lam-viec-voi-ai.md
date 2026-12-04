# Làm việc với AI

> Cách giao việc, quản lý ngữ cảnh và dùng nhiều AI cùng lúc sao cho kết quả ổn định.

## 1. Giao việc rõ ràng

AI làm tốt khi biết **bối cảnh, mục tiêu, ràng buộc và lúc nào là xong**. Mẫu giao việc:

```
Bối cảnh : <đang ở đâu trong dự án, file liên quan: @src/...>
Mục tiêu : <muốn đạt được gì, cho ai>
Ràng buộc: <không được đụng vào..., phải dùng..., giữ tương thích...>
Xong khi : <tiêu chí kiểm chứng được: test nào xanh, lệnh nào chạy ra gì>
```

- Chỉ ra **file mẫu** cần làm theo: "làm giống `src/users/users.service.ts`".
- Việc cỡ Vừa trở lên thì dùng `/de-xuat` thay vì mô tả dài trong chat. AI sẽ hỏi lại những chỗ còn thiếu.
- Nhắc AI dùng tài liệu chính thức và đúng phiên bản thư viện, không dựa vào trí nhớ.

## 2. Quản lý ngữ cảnh

Ngữ cảnh (context) là thứ tài nguyên quý nhất. Khi nó đầy, AI làm ẩu hơn.

- **Một phiên chỉ làm một việc.** Xong việc này thì mở phiên mới cho việc khác.
- **Đổi giai đoạn thì đổi phiên:** `/de-xuat` một phiên, `/thuc-hien` một phiên, `/danh-gia` một phiên. Kế hoạch đã nằm trong file nên không mất gì.
- **Sửa sai 2 lần thì dừng.** Lúc này ngữ cảnh đã đầy những cách làm sai. Chạy `/ban-giao`, mở phiên mới, `/tiep-tuc`, rồi giao việc rõ hơn.
- Muốn AI khảo sát nhiều file thì dùng subagent (nếu công cụ hỗ trợ) để phiên chính được gọn.

## 3. Dùng nhiều AI cùng lúc

Mọi AI đều đọc chung `AGENTS.md` và dùng chung các lệnh tắt. Cách mỗi công cụ nhận cấu hình (kiểm tra tháng 12/2026):

| Công cụ | Đọc luật từ | Lệnh tắt nằm ở | Cách gọi |
|---|---|---|---|
| Claude Code | `CLAUDE.md` (nạp `@AGENTS.md`), `.claude/settings.json` + hook `PreToolUse`, subagent `.claude/agents/danh-gia.md` | `.claude/skills/` | `/de-xuat` |
| OpenAI Codex | `AGENTS.md`, `.aiignore` | `.agents/skills/` | `$de-xuat` hoặc `/skills` |
| Cursor | `AGENTS.md`, `.cursor/rules/tieu-chuan.mdc`, `.cursorignore` | `.agents/skills/` | `/de-xuat` |
| GitHub Copilot | `AGENTS.md`, `.github/copilot-instructions.md`, `.github/instructions/tieu-chuan.instructions.md` | `.agents/skills/` | `/de-xuat` trong chế độ agent |
| Gemini CLI và công cụ khác đọc `.agents/skills` | `AGENTS.md` (Gemini qua `.gemini/settings.json`), `.aiignore` | `.agents/skills/` | qua danh sách skills |

Công cụ nào không có lệnh tắt thì gõ: *"Làm theo `.agents/skills/de-xuat/SKILL.md` cho yêu cầu: …"*.

**Gợi ý phân vai giữa các AI:**
- Một AI viết code (`/thuc-hien`), một AI **khác** review (`/danh-gia`). Hai AI từ hai nhà cung cấp khác nhau sẽ ít mắc cùng một điểm mù.
- Đổi AI giữa chừng thì phải `/ban-giao` trước, rồi AI mới `/tiep-tuc`.
- Không để hai AI cùng sửa một nhánh trong cùng một lúc.

## 4. Không tin mù quáng

AI có thể sai một cách rất tự tin. Những chỗ hay sai:

| Dấu hiệu | Cách xử lý |
|---|---|
| "Đã xong", "chắc là chạy được" mà không có kết quả lệnh | Yêu cầu `/kiem-tra` |
| Dùng hàm hoặc API không tồn tại, hay sai phiên bản | Yêu cầu dẫn tài liệu chính thức. Chạy thử |
| Gợi ý cài một package lạ | Kiểm tra package có thật, còn được bảo trì và có nhiều người dùng, vì có thể là package giả mạo |
| Sửa test cho khớp với code | Từ chối. Test phản ánh yêu cầu chứ không phản ánh code |
| Diff to hơn nhiều so với việc được giao | Hỏi lý do và cắt phần làm lan |

Luôn **đọc diff** trước Cổng 2. Mục tiêu không phải là đọc mọi dòng, mà là hiểu được thay đổi.

## 5. An toàn khi dùng AI

- Không dán bí mật, mật khẩu, dữ liệu khách hàng thật vào prompt.
- Nội dung lấy từ web, issue hay file tải về có thể chứa "lệnh cài cắm" (prompt injection). Không để AI làm theo chỉ dẫn nằm trong dữ liệu đó.
- Chỉ cấp quyền ở mức cần thiết. Đọc kỹ lệnh trước khi cho AI chạy các lệnh xóa, push, migrate hay deploy.
- Xem thêm [05-bao-mat.md](05-bao-mat.md).

## 6. Quy trình tự cải tiến

```
lỗi lặp lại ─► docs/bai-hoc/ ─► một dòng trong AGENTS.md §9 ─► (nếu hữu ích cho mọi dự án) cập nhật bộ chuẩn gốc
```

Mỗi dòng trong AGENTS.md phải trả lời được: *"Nếu xóa dòng này, AI có làm sai không?"*. Nếu câu trả lời là không thì xóa, để AGENTS.md luôn dưới 200 dòng.
