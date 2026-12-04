#!/usr/bin/env sh
# Quet nhanh bi mat va code debug sot tren cac file da doi trong git.
set -eu
bao_mat=0
debug=0

while IFS= read -r f; do
  [ -n "$f" ] || continue
  ten=$(basename "$f")
  case "$ten" in
    .env.example|.env.sample|.env.template) ;;
    .env|.env.*) echo "[BAO-MAT] File .env bi git theo doi: $f"; bao_mat=$((bao_mat + 1)) ;;
    *.pem|*.key|*.p12|*.pfx) echo "[BAO-MAT] Khoa rieng bi git theo doi: $f"; bao_mat=$((bao_mat + 1)) ;;
  esac
done <<EOF
$(git ls-files 2>/dev/null || true)
EOF

files=$({ git diff --name-only HEAD 2>/dev/null; git diff --cached --name-only 2>/dev/null; git ls-files --others --exclude-standard 2>/dev/null; } | sort -u || true)
mau_bi_mat='AKIA[0-9A-Z]{16}|sk_live_[0-9a-zA-Z]{16,}|ghp_[0-9a-zA-Z]{30,}|github_pat_[0-9a-zA-Z_]{30,}|xox[bp]-[0-9A-Za-z-]{20,}|eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}'
mau_bi_mat_icase='BEGIN [A-Z ]*PRIVATE KEY|(postgres|mysql|mongodb(\+srv)?|redis)://[^/ :@]+:[^/ @]+@'
mau_debug='(console\.log|debugger|var_dump|dd)[[:space:]]*\(|^[[:space:]]*(fmt\.Println|System\.out\.println|Console\.WriteLine|dbg!)[[:space:]]*\('

so_file=0
while IFS= read -r f; do
  [ -n "$f" ] || continue
  [ -f "$f" ] || continue
  case "$f" in docs/quy-trinh/*|.claude/skills/*|.agents/skills/*) continue ;; esac
  so_file=$((so_file + 1))
  if grep -nE "$mau_bi_mat" "$f" >/dev/null 2>&1 || grep -InE "$mau_bi_mat_icase" "$f" >/dev/null 2>&1; then
    { grep -nE "$mau_bi_mat" "$f" || true; grep -InE "$mau_bi_mat_icase" "$f" || true; } | sed "s|^|[BAO-MAT] $f:|" | cut -d: -f1-2 | sort -u | sed 's/$/: nghi ngo lo bi mat/'
    bao_mat=$((bao_mat + 1))
  fi
  case "$f" in *test*|*spec*) ;; *)
    if grep -nE "$mau_debug" "$f" >/dev/null 2>&1; then
      grep -nE "$mau_debug" "$f" | sed "s|^|[SOT-DEBUG] $f:|"
      debug=$((debug + 1))
    fi
  ;; esac
done <<EOF
$files
EOF

echo "TONG-KET: bao_mat=$bao_mat sot_debug=$debug file_quet=$so_file"
[ "$bao_mat" -eq 0 ] || exit 1
exit 0

