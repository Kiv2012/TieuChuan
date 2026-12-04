# Tổng quan quy trình

> Tài liệu này giải thích **vì sao** quy trình được thiết kế như vậy. Các quy tắc mà AI phải theo nằm trong [AGENTS.md](../../AGENTS.md). Các bước chi tiết của từng lệnh nằm trong `SKILL.md` của lệnh đó. Tác giả: Triệu Tấn Kiệt.

## Ý tưởng cốt lõi

1. **Việc to hay nhỏ thì thủ tục to hay nhỏ theo.** Sửa một lỗi chính tả mà phải viết đề xuất thì thừa. Thêm hệ thống thanh toán mà không có thiết kế thì rủi ro. Vì vậy mọi việc đều được phân loại trước khi làm (bảng phân loại ở [AGENTS.md §5](../../AGENTS.md#5-phân-loại-và-luồng)).
2. **Con người giữ hai cổng, AI làm phần còn lại.** AI có thể sai một cách rất tự tin. Có hai thời điểm chi phí sửa sai rẻ nhất: trước khi viết code (Cổng 1) và trước khi code vào nhánh chính (Cổng 2).
3. **Không có bằng chứng thì chưa xong.** AI hay nói "đã xong" khi chưa chạy thử. Quy trình bắt buộc phải chạy lại lệnh và dán kết quả.
4. **Viết ra thay vì nhớ.** Đề xuất, nhiệm vụ, quyết định, bài học và bàn giao đều nằm trong file. Nhờ vậy có thể đổi phiên, đổi máy hay đổi AI mà không mất ngữ cảnh.
5. **Một nguồn cho mọi AI.** Claude, Codex, Cursor, Copilot và Gemini đều đọc cùng `AGENTS.md` và dùng cùng bộ lệnh tắt.

## Vòng đời của một thay đổi cỡ Vừa

```
 Yêu cầu
   │
   ▼
 [Phân loại] ── Nhỏ xíu/Nhỏ ──► làm → /kiem-tra → xin commit
   │ Vừa/Lớn
   ▼
 /de-xuat ──► de-xuat.md + nhiem-vu.md
   │
   ▼
 ══ CỔNG 1: chủ dự án duyệt đề xuất ══   (chưa duyệt thì quay lại sửa đề xuất)
   │
   ▼
 /thuc-hien ──► mỗi nhiệm vụ: test đỏ → code → test xanh → tick ô
   │
   ▼
 /kiem-tra ──► BÁO CÁO KIỂM TRA: SẴN SÀNG ?
 /danh-gia ──► không còn lỗi NGHIÊM TRỌNG/CAO ?
   │
   ▼
 ══ CỔNG 2: chủ dự án xác nhận ══
   │
   ▼
 /hoan-tat ──► commit/PR · cập nhật đặc tả · lưu trữ · ghi bài học · CHANGELOG
   │
   ▼
 (khi đủ tính năng) /phat-hanh ──► vX.Y.Z
```

Thay đổi cỡ **Lớn** đi theo cùng luồng này, nhưng ở bước `/de-xuat` có thêm `thiet-ke.md` và ADR, rồi được tách thành nhiều thay đổi cỡ Vừa, mỗi thay đổi đi qua đủ hai cổng.

**Lỗi** đi luồng riêng bằng `/sua-loi`: tái hiện → nguyên nhân gốc → test đỏ → sửa → test xanh. Nếu bản sửa đụng tới thiết kế, chuyển sang `/de-xuat`.

## Vì sao có từng bước

| Bước | Ngăn chặn điều gì |
|---|---|
| Phân loại | Thủ tục thừa với việc nhỏ, thiếu thiết kế với việc lớn |
| Hỏi từng câu, đưa 2–3 phương án | AI tự đoán ý người dùng rồi làm sai hướng |
| Cổng 1 | Viết xong code mới phát hiện hiểu sai yêu cầu |
| `nhiem-vu.md` có lệnh kiểm tra cho từng nhiệm vụ | Nhiệm vụ mơ hồ, không biết khi nào là xong |
| TDD | Code không có test, hoặc test viết sau chỉ để khớp code |
| `/kiem-tra` có bằng chứng | Báo "xong" khi chưa chạy |
| `/danh-gia` chỉ đọc, đối chiếu đề xuất | Làm thiếu hoặc làm thừa so với yêu cầu, lỗ hổng bảo mật |
| Cổng 2 | Code chưa được người duyệt lọt vào nhánh chính |
| Đặc tả sống, bài học, ADR | Lặp lại lỗi cũ, quên lý do của các quyết định |
| `/ban-giao` và `/tiep-tuc` | Mất ngữ cảnh khi đổi phiên hoặc đổi AI |

## Cấu trúc tài liệu trong dự án

Mỗi file tài liệu giữ một trong năm vai trò. Mỗi thông tin chỉ có một file chủ.

| Vai trò | File | Trả lời câu hỏi |
|---|---|---|
| Hiến pháp | `AGENTS.md`, `docs/cau-hinh.yaml` | Làm việc ở đây theo luật nào? |
| Bản đồ | `docs/san-pham.md`, `docs/kien-truc.md`, `docs/dac-ta/` | Hệ thống hiện tại ra sao? |
| Trạng thái | `docs/lo-trinh.md`, `docs/thay-doi/`, `docs/ban-giao/` | Đang làm gì, tới đâu rồi? |
| Lịch sử | `docs/quyet-dinh/`, `docs/bai-hoc/`, `docs/thay-doi/luu-tru/`, `CHANGELOG.md` | Vì sao lại thành ra thế này? |
| Hướng dẫn | `docs/quy-trinh/` (cùng `tieu-chuan/` và `mau/`) | Làm thế nào cho đúng chuẩn? Phần này lấy từ bộ chuẩn, không sửa tay |

Xem thêm [07-tai-lieu.md](07-tai-lieu.md).

## Các tài liệu quy trình khác

- [01-lam-viec-voi-ai.md](01-lam-viec-voi-ai.md): cách giao việc cho AI, quản lý ngữ cảnh, dùng nhiều AI cùng lúc
- [02-git-va-commit.md](02-git-va-commit.md): nhánh, commit, PR
- [03-kiem-thu.md](03-kiem-thu.md): TDD, các loại test, độ phủ
- [04-danh-gia-code.md](04-danh-gia-code.md): review code cần soi gì
- [05-bao-mat.md](05-bao-mat.md): checklist OWASP Top 10:2025, quản lý bí mật
- [06-phat-hanh.md](06-phat-hanh.md): SemVer, CHANGELOG, tag
- [07-tai-lieu.md](07-tai-lieu.md): viết tài liệu, ADR, đặc tả sống
- [08-mo-rong-nhom.md](08-mo-rong-nhom.md): khi dự án có thêm người
- [09-van-hanh.md](09-van-hanh.md): theo dõi hệ thống, phát hành an toàn, xử lý sự cố, hotfix
