#!/usr/bin/env sh
# Tinh phien ban SemVer tiep theo tu lich su Conventional Commits.
set -eu
hien_tai="${1:-}"
tag=$(git describe --tags --abbrev=0 2>/dev/null || true)

if [ -n "$tag" ]; then
  ver="${tag#v}"
  pham_vi="$tag..HEAD"
elif [ -n "$hien_tai" ]; then
  ver="${hien_tai#v}"
  pham_vi="HEAD"
else
  echo "HIEN-TAI: (chua co tag) -> DE-XUAT: 0.1.0 (ban dau tien)"
  exit 0
fi

maj=$(echo "$ver" | cut -d. -f1)
min=$(echo "$ver" | cut -d. -f2)
pat=$(echo "$ver" | cut -d. -f3)
log=$(git log "$pham_vi" --format='%s%n%b' 2>/dev/null || true)

if printf '%s\n' "$log" | grep -qE 'BREAKING CHANGE:|^[a-z]+(\([^)]+\))?!:'; then
  if [ "$maj" -eq 0 ]; then min=$((min + 1)); pat=0; ly_do="pha vo tuong thich o 0.x -> tang MINOR"
  else maj=$((maj + 1)); min=0; pat=0; ly_do="pha vo tuong thich -> tang MAJOR"; fi
elif printf '%s\n' "$log" | grep -qE '^feat(\([^)]+\))?:'; then
  min=$((min + 1)); pat=0; ly_do="co commit feat -> tang MINOR"
else
  pat=$((pat + 1)); ly_do="sua loi / cap nhat -> tang PATCH"
fi

echo "HIEN-TAI: $ver -> DE-XUAT: $maj.$min.$pat ($ly_do)"

