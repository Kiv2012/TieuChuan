---
name: tiep-tuc
description: Bắt đầu phiên mới. Đọc file bàn giao, các thay đổi đang dở và trạng thái git, đối chiếu với thực tế, tóm tắt đang ở đâu và đề xuất bước tiếp theo. Chỉ đọc; muốn lưu trạng thái cuối phiên thì dùng /ban-giao.
allowed-tools: Read Grep Glob Bash(git status*) Bash(git log*) Bash(git stash*) Bash(git rev-parse*)
argument-hint: "[tên người]"
---

# /tiep-tuc (chỉ đọc)

Người làm tiếp: $ARGUMENTS. Để trống thì lấy từ `git config user.name`.

1. **Đọc**
   - `docs/ban-giao/<ten-khong-dau>.md`. Nếu không có file của người này thì hỏi người dùng nên đọc file nào trong `docs/ban-giao/`.
   - `docs/lo-trinh.md`: những dòng chưa "Xong".
   - Trong mỗi `docs/thay-doi/*/` (trừ `luu-tru/`):
     - trạng thái ghi trong `de-xuat.md`;
     - các ô chưa tick trong `nhiem-vu.md`;
     - kết luận gần nhất trong `bao-cao.md`.
   - Kết quả của `git status -sb` (nhánh, đi trước hay sau remote), `git log --oneline -10` và `git stash list`.
2. **Đối chiếu** file bàn giao với thực tế: nhánh, commit cuối, các file đang dở, stash. Chỗ nào không khớp thì nêu rõ.
3. **Tóm tắt** trong không quá 10 dòng:

```
Đang làm   : <thay đổi>, nhiệm vụ <n>/<tổng>, trạng thái <…>
Git        : <nhánh>, <commit cuối>, <sạch | chưa commit>, <ahead/behind>, <stash>
Đã chạy    : …
Chưa được  : …
Vướng mắc  : …
Bước tiếp  : <hành động cụ thể>
```

Rồi hỏi **"Làm tiếp bước này chứ?"**. Chỉ làm khi người dùng đã đồng ý.
