# Nhật ký thay đổi

Theo [Keep a Changelog](https://keepachangelog.com) và [SemVer](https://semver.org).

## [Chưa phát hành]

## [1.2.2] - 2026-12-04
### Sửa lỗi
- `quet-nhanh.ps1`: bỏ sót bí mật khi `git diff HEAD` và danh sách đã stage cùng chỉ có một file, vì PowerShell nối hai tên file thành một chuỗi.
- `kiem-dieu-kien.ps1`: lỗi cú pháp trên Windows PowerShell 5.1 (`elseif (lệnh; điều kiện)`).
### Bảo mật
- `bao-ve.cjs`:
  - chặn thêm công cụ PowerShell của Claude Code (`Remove-Item -Recurse -Force`, `Get-Content .env`);
  - chặn đọc `.env` qua `grep`, `sed`, `awk`, `Select-String`, `findstr`, `cp`, `source`;
  - gọi hook qua `$CLAUDE_PROJECT_DIR`.
### Thay đổi
- `kiem-tra-kit.ps1`: phân tích cú pháp mọi file `.ps1`; chạy thử `quet-nhanh.ps1` trên repo đã có commit với đúng một file đã sửa và stage; chạy thử `kiem-dieu-kien.ps1`.
- Agent `danh-gia`: phiên chính phải truyền danh sách file đã đổi và diff, vì agent không chạy được `git`.

## [1.2.1] - 2026-12-04
Khắc phục lỗi mã hóa/xuống dòng PowerShell và hoàn thiện hạ tầng repo GitHub.
### Sửa lỗi
- Khôi phục `UTF-8 BOM + CRLF` cho toàn bộ file `.ps1` (khắc phục lỗi parse tiếng Việt trên Windows PowerShell 5.1); mở rộng `kiem-tra-kit.ps1` kiểm tra BOM/CRLF đệ quy tới cả `lenh/*/scripts/*.ps1`.
- `lenh/kiem-tra/scripts/quet-nhanh.ps1` & `quet-nhanh.sh`: tránh tách từ khi tên file có khoảng trắng và không áp dụng khớp không phân biệt hoa-thường cho tiền tố khóa bí mật (`AKIA`, `eyJ`, `sk_live_`, `ghp_`, ...).
- `lenh/hoan-tat/scripts/kiem-dieu-kien.ps1` & `kiem-dieu-kien.sh`: hỗ trợ tên file có khoảng trắng quanh `bao-cao.md` và tự nhận diện nhánh chính (`origin/HEAD`, `main` hoặc `master`).
- `cai-dat.sh`: tắt `patsub_replacement` khi thay biến đường dẫn và truyền khối toàn cục cho `awk` qua biến môi trường để tránh lỗi ký tự `&` / `\`.
### Thêm
- Thêm `LICENSE` (MIT), `.editorconfig` cho repo gốc và CI `.github/workflows/kiem-tra-kit.yml` chạy kiểm thử trên Windows (`powershell` 5.1 + `pwsh`) và Linux (`cai-dat.sh` + shell scripts).
- Bổ sung `.env.test*`, `*.p12`, `*.pfx`, `id_rsa`, `id_ed25519` vào `permissions.deny` của `.claude/settings.json`; ghi chú yêu cầu Node.js cho hook `bao-ve.cjs` và hướng dẫn clone/`QUY_TRINH_CHUAN_KIT` trong `README.md`.

## [1.2.0] - 2026-12-04
Hoàn thiện toàn diện các điểm còn lại sau đợt kiểm toán v1.1.0.
### Sửa lỗi
- `.claude/settings.json`: bỏ mẫu `Read(.env.*)` từng chặn nhầm `.env.example`; bổ sung chặn `Edit`/`Write`, glob đệ quy `**/.env*` cho monorepo và chặn `git commit --no-verify`.
- `/hoan-tat`: khi có remote thì kiểm tra tụt nhánh bằng `HEAD..origin/main` thay vì `HEAD..main` cục bộ.
- `.github/workflows/kiem-tra.yml`: tải và giải nén `gitleaks` vào `$RUNNER_TEMP/gitleaks` thay vì gốc repo.
- `/khoi-tao`: bản cài vào dự án không còn nhúng đường dẫn máy cá nhân của người cài; xóa dòng lặp ở `07-tai-lieu.md`; bỏ `"GEMINI.md"` thừa trong `.gemini/settings.json`; lưu `.ps1` đúng chuẩn `UTF-8 BOM + CRLF` khớp `.gitattributes`.
### Thêm
- Hook xác định `PreToolUse` (`.claude/hooks/bao-ve.cjs`) và subagent review chỉ đọc `.claude/agents/danh-gia.md`.
- `.cursorignore`, `.aiignore`, `.env.example`, `.github/copilot-instructions.md` và `docs/cau-hinh.yaml` (metadata máy đọc được, hỗ trợ cân bằng dự án mới & dự án đã có code).
- Progressive Disclosure Tầng 3: cặp script kiểm chứng xác định (`scripts/*.ps1` & `*.sh`) trong `kiem-tra`, `hoan-tat`, `phat-hanh`; tách kho cấu hình linter mẫu (`tham-khao/cau-hinh-linter-mau.md`) và mẫu code (`tham-khao/mau-code-theo-stack.md`); bổ sung `allowed-tools` và negative triggers cho 10 lệnh; thêm mã truy vết yêu cầu `YC-xx` và bước `Spec-Verify`.
- `cai-dat.sh` thuần POSIX/Bash cho macOS/Linux (không cần cài PowerShell 7); hỗ trợ `~/.gemini/GEMINI.md` khi cài `-ToanCuc`; nâng `kiem-tra-kit.ps1` lên 4 phép thử tích hợp thật và quét link toàn bộ `.md`.

## [1.1.0] - 2026-12-04
Sửa toàn bộ lỗi do báo cáo đánh giá độc lập chỉ ra và thêm lớp chặn tự động.
### Sửa lỗi
- `/hoan-tat`: chỉ sửa tài liệu sau Cổng 2; bỏ `git mv` (lỗi với thư mục chưa track); cập nhật lộ trình và trạng thái trước khi commit, merge.
- `/danh-gia`: chỉ đọc thật sự; phiên chính mới ghi `bao-cao.md`.
- Thống nhất trạng thái: Nháp → Đã duyệt → Đang làm → Đã làm → Xong; `/de-xuat` tạo nhánh và commit tài liệu sau Cổng 1; `/sua-loi` tạo nhánh `fix/` từ đầu.
- `cai-dat.ps1`: cập nhật được file của bộ chuẩn khi cài lại; giữ kiểu xuống dòng; không ghi đè `.bak`; sửa `-GitHub "@ten"`, ổ gốc, đường dẫn tương đối và `~`.
- Bản lệnh trong `.agents/skills/` bỏ trường riêng của Claude.
- Tiêu chuẩn theo stack: sửa lỗi API, ép độ phủ 80% trong lệnh test, cắt trùng với `chung.md`; sửa 22 nhãn link và các tham chiếu tới file không tồn tại.
- Sau đợt rà soát độc lập lần hai:
  - Các file `.ps1` lưu UTF-8 có BOM, để Windows PowerShell 5.1 không làm vỡ chữ tiếng Việt.
  - CI quét bí mật toàn bộ lịch sử bằng gitleaks, tải bản chính thức có kiểm SHA-256. Trước đó hook chỉ quét file đã staged nên không quét gì.
  - `/hoan-tat` không merge trước Cổng 2, cho phép `bao-cao.md` chưa commit, và lệnh không còn phụ thuộc shell.
  - Sửa lệnh worktree trong `/thuc-hien`.
  - `/phat-hanh` cho phép chạy trên nhánh `hotfix/*`.
  - Các mẫu không bắt cập nhật tài liệu trước Cổng 2.
### Thêm
- `.claude/settings.json` chặn đọc `.env`, `*.pem`, `*.key` và `git push --force`, `git reset --hard`, `rm -rf` (cài mặc định).
- `-TuDongHoa`: CI GitHub Actions (ghim SHA) và pre-commit (gitleaks, kiểm tra commit message).
- Adapter `.cursor/rules/tieu-chuan.mdc`, `.github/instructions/tieu-chuan.instructions.md`; `CHANGELOG.md` và `.gitignore` cho dự án.
- `09-van-hanh.md` (theo dõi, phát hành an toàn, sự cố, hotfix); bảo mật cho AI và OWASP LLM Top 10; tùy chọn worktree và subagent trong `/thuc-hien`.
- `cai-dat.ps1` chạy được bằng PowerShell 7 trên macOS/Linux; `kiem-tra-kit.ps1` chạy thử cài đặt thật.

## [1.0.0] - 2026-12-04
### Thêm
- `AGENTS.md` dùng chung cho mọi AI: nguyên tắc bất biến, phân loại việc, 2 cổng, nhắc lệnh đúng lúc, định nghĩa hoàn thành.
- 10 lệnh tắt: `khoi-tao`, `de-xuat`, `thuc-hien`, `sua-loi`, `kiem-tra`, `danh-gia`, `hoan-tat`, `phat-hanh`, `ban-giao`, `tiep-tuc`.
- Tài liệu quy trình (`docs/quy-trinh/` 00–08), 13 bộ tiêu chuẩn theo stack, 8 mẫu tài liệu (`docs/quy-trinh/mau/`), mẫu PR và issue.
- `cai-dat.ps1`: mặc định chạy thử, không ghi đè, chạy lại an toàn; tùy chọn `-ToanCuc` để dùng `/khoi-tao` ở mọi thư mục.
- `kiem-tra-kit.ps1`: tự kiểm tra frontmatter, độ dài AGENTS.md, link, biến.
