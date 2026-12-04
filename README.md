# Bộ quy trình chuẩn làm dự án cùng AI

**Tác giả:** Triệu Tấn Kiệt. **Phiên bản:** xem [CHANGELOG.md](CHANGELOG.md). **Giấy phép:** [MIT](LICENSE).

Một bộ quy trình và tiêu chuẩn chung cho mọi dự án và mọi AI (Claude Code, Codex, Cursor, Copilot, Gemini). Cài bằng một lệnh. Viết bằng tiếng Việt.

```
quy trình chuẩn code/
├── khung/             chép vào dự án
├── lenh/              10 lệnh tắt (SKILL.md + scripts/ kiểm chứng)
├── toan-cuc/          khối cấu hình cho cả máy (tùy chọn)
├── cai-dat.ps1        cài vào dự án (Windows PowerShell 5.1 / pwsh)
├── cai-dat.sh         cài vào dự án (macOS / Linux shell thuần)
├── kiem-tra-kit.ps1   tự kiểm tra nội dung và chạy 4 phép thử cài đặt thật
├── CHANGELOG.md
└── README.md
```

## Cài vào dự án

Clone bộ chuẩn về máy (hoặc đặt biến môi trường `QUY_TRINH_CHUAN_KIT` trỏ tới thư mục vừa clone để AI tự tìm thấy khi cài từ dự án):

```bash
git clone https://github.com/Kiv2012/TieuChuan.git
```

```powershell
# Windows (PowerShell 5.1 hoặc pwsh):
powershell -ExecutionPolicy Bypass -File "<bộ chuẩn>\cai-dat.ps1" -DuAn "<dự án>"            # chạy thử
powershell -ExecutionPolicy Bypass -File "<bộ chuẩn>\cai-dat.ps1" -DuAn "<dự án>" -ThucHien  # ghi thật
```

```bash
# macOS / Linux (không cần cài PowerShell):
sh "<bộ chuẩn>/cai-dat.sh" --du-an "<dự án>"              # chạy thử
sh "<bộ chuẩn>/cai-dat.sh" --du-an "<dự án>" --thuc-hien  # ghi thật
```

| Tham số | Tác dụng |
|---|---|
| `-CongCu claude,codex,cursor,copilot,gemini` | Chọn công cụ AI. Mặc định chọn cả năm. Chỉ cài file của công cụ được chọn |
| `-GitHub <tên>` | Tạo `.github/CODEOWNERS` |
| `-TuDongHoa` | Thêm CI (`.github/workflows/kiem-tra.yml`) và pre-commit: quét bí mật, kiểm tra commit message |
| `-ToanCuc` | Cài `/khoi-tao` cho cả máy, gọi được ở mọi thư mục (Claude Code, Codex, Gemini và công cụ đọc `~/.agents/skills`). Không cần `-DuAn` |

**An toàn khi cài:**
- Mặc định chỉ chạy thử.
- File thuộc bộ chuẩn (`docs/quy-trinh/`, lệnh tắt, adapter) được cập nhật khi cài lại.
- File của dự án đã có thì giữ nguyên. `.gitignore` chỉ được thêm những dòng còn thiếu. `CLAUDE.md` được chèn `@AGENTS.md` lên đầu.
- Trước khi sửa luôn lưu `.bak`; bản `.bak` cũ không bị ghi đè.
- Hook `.claude/hooks/bao-ve.cjs` (cài khi chọn Claude) cần Node.js (`node`); nếu máy không cài Node.js, hãy bỏ khối `hooks` trong `.claude/settings.json` (vẫn còn lớp chặn `permissions.deny`).

**Dự án sau khi cài:**
```
AGENTS.md  CLAUDE.md  CHANGELOG.md  .gitignore  .env.example  .editorconfig  .gitattributes
.claude/ (skills + scripts/, settings.json, hooks/bao-ve.cjs, agents/danh-gia.md)   .agents/skills/
.cursor/rules/ + .cursorignore   .github/ (copilot-instructions.md, instructions/, PR & issue templates)
.gemini/settings.json   .aiignore                                                   (theo công cụ được chọn)
docs/
├── cau-hinh.yaml  san-pham.md  kien-truc.md  lo-trinh.md   thông tin & cấu hình dự án
├── quyet-dinh/                                             ADR
├── quy-trinh/  (tieu-chuan/ + tham-khao/, mau/)            từ bộ chuẩn, không sửa tay
└── thay-doi/  dac-ta/  bai-hoc/  ban-giao/                 lệnh tạo khi cần
```

## Dùng hằng ngày

```
Đầu phiên  ─► /tiep-tuc
Việc mới   ─► phân loại ─┬─ Nhỏ xíu / Nhỏ ─► làm ─► /kiem-tra ─► commit
                         └─ Vừa / Lớn ─► /de-xuat ─► [CỔNG 1] ─► /thuc-hien
                              ─► /kiem-tra ─► /danh-gia ─► /hoan-tat [CỔNG 2]
Có lỗi     ─► /sua-loi ─► /kiem-tra ─► /hoan-tat
Cuối phiên ─► /ban-giao          Đủ tính năng ─► /phat-hanh
```

| Lệnh | Khi nào |
|---|---|
| `/khoi-tao` | Dự án mới, hoặc dự án cũ chưa áp dụng bộ chuẩn |
| `/de-xuat <mô tả>` | Tính năng hoặc thay đổi cỡ Vừa/Lớn. Dừng ở Cổng 1 |
| `/thuc-hien <tên>` | Đề xuất đã được duyệt |
| `/sua-loi <mô tả>` | Có lỗi |
| `/kiem-tra` | Trước khi báo xong hoặc commit |
| `/danh-gia` | Review code trước khi hoàn tất |
| `/hoan-tat` | Đóng thay đổi (Cổng 2) |
| `/phat-hanh` | Ra phiên bản mới |
| `/ban-giao` · `/tiep-tuc` | Cuối phiên · đầu phiên |

Trong Codex gõ `$ten-lenh`. Công cụ không có lệnh tắt thì gõ: *"làm theo `.agents/skills/<ten>/SKILL.md`"*. AI tự nhắc lệnh phù hợp khi đến lúc. Luật chi tiết nằm ở `khung/AGENTS.md`, lý do của từng bước ở `khung/docs/quy-trinh/00-tong-quan.md`.

## Cập nhật bộ chuẩn

1. Sửa trong thư mục này. Không sửa bản đã cài trong dự án.
2. Chạy `kiem-tra-kit.ps1`. Kết quả phải là **DAT**.
3. Thêm mục phiên bản mới vào `CHANGELOG.md`. Script đọc số phiên bản từ đây.
4. Chạy lại `cai-dat.ps1 -ThucHien` ở từng dự án. `AGENTS.md` của dự án không bị đụng tới; muốn lấy luật mới thì tự gộp từ `khung/AGENTS.md`.

## Nguồn tham khảo

Chỉ chuyển thể ý tưởng và viết lại bằng tiếng Việt, không chép nguyên văn.

| Nguồn | Lấy gì |
|---|---|
| obra/superpowers, github/spec-kit, Fission-AI/OpenSpec, bmad-code-org/BMAD-METHOD | Làm rõ trước khi code, cổng duyệt, nhiệm vụ nhỏ có lệnh kiểm tra, đặc tả sống THÊM/SỬA/BỎ, chia việc theo độ lớn, worktree và subagent |
| ECC (everything-claude-code, MIT) | Phân loại kích cỡ, báo cáo SẴN SÀNG/CHƯA SẴN SÀNG, mẫu bàn giao, luật theo ngôn ngữ |
| Claude Code docs, agents.md, agentskills.io, github/awesome-copilot | AGENTS.md dùng chung, SKILL.md, `permissions.deny`, rule theo loại file cho Cursor và Copilot |
| Conventional Commits, SemVer, Keep a Changelog, google/eng-practices, MADR, Diátaxis, 12-Factor | Commit, phiên bản, CHANGELOG, review, ADR, tài liệu, cấu hình |
| OWASP Top 10:2025, OWASP LLM Top 10, gitleaks, pre-commit | Bảo mật, quét bí mật |
| nodebestpractices, fastapi-best-practices, bulletproof-react, uber-go/guide, google/styleguide | Tiêu chuẩn theo stack |
