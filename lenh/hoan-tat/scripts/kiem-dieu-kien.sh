#!/usr/bin/env sh
# Kiem tra xac dinh dieu kien truoc Cong 2 (/hoan-tat).
set -eu
tm="${1:-}"
loi=0

if [ -n "$tm" ] && [ -f "$tm/nhiem-vu.md" ]; then
  chua=$(grep -cE '^[[:space:]]*-[[:space:]]*\[[[:space:]]\][[:space:]]+' "$tm/nhiem-vu.md" || true)
  if [ "$chua" -gt 0 ]; then
    echo "[CHUA-DAT] Con $chua nhiem vu chua tick trong nhiem-vu.md"
    loi=$((loi + 1))
  fi
fi

dirty=$(git status --porcelain 2>/dev/null | grep -vE 'bao-cao\.md"?$' || true)
if [ -n "$dirty" ]; then
  echo "[CHUA-DAT] Con thay doi chua commit (ngoai bao-cao.md)"
  loi=$((loi + 1))
fi

tut=""
nguon=""
if git remote 2>/dev/null | grep -qx 'origin'; then
  git fetch origin --quiet 2>/dev/null || true
  head_ref=$(git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null || true)
  nhanh_chinh="${head_ref#refs/remotes/origin/}"
  if [ -z "$nhanh_chinh" ] || [ "$nhanh_chinh" = "$head_ref" ]; then
    if git show-ref --verify --quiet refs/remotes/origin/main 2>/dev/null; then nhanh_chinh="main"
    elif git show-ref --verify --quiet refs/remotes/origin/master 2>/dev/null; then nhanh_chinh="master"
    else nhanh_chinh=""; fi
  fi
  if [ -n "$nhanh_chinh" ]; then
    nguon="origin/$nhanh_chinh"
    tut=$(git log --oneline "HEAD..$nguon" 2>/dev/null || true)
  fi
else
  if git show-ref --verify --quiet refs/heads/main 2>/dev/null; then nhanh_chinh="main"
  elif git show-ref --verify --quiet refs/heads/master 2>/dev/null; then nhanh_chinh="master"
  else nhanh_chinh=""; fi
  if [ -n "$nhanh_chinh" ]; then
    nguon="$nhanh_chinh"
    tut=$(git log --oneline "HEAD..$nguon" 2>/dev/null || true)
  fi
fi
if [ -n "$tut" ]; then
  echo "[CHUA-DAT] Nhanh dang tut sau $nguon"
  loi=$((loi + 1))
fi

if [ "$loi" -eq 0 ]; then echo "KET-QUA-DIEU-KIEN: DAT"; exit 0; fi
echo "KET-QUA-DIEU-KIEN: KHONG-DAT ($loi van de)"
exit 1

