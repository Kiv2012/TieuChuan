#!/usr/bin/env bash
# Cai bo quy trinh chuan vao mot du an tren macOS / Linux (khong can PowerShell).
# Mac dinh chi CHAY THU (khong ghi gi); them --thuc-hien de ghi that.
#
# Vi du:
#   sh cai-dat.sh --du-an ~/du-an
#   sh cai-dat.sh --du-an ~/du-an --thuc-hien
#   sh cai-dat.sh --du-an . --cong-cu claude,codex --github ten-github --tu-dong-hoa --thuc-hien
#   sh cai-dat.sh --toan-cuc --thuc-hien

set -euo pipefail

KIT="$(cd "$(dirname "$0")" && pwd)"
DU_AN=""
CONG_CU="claude,codex,cursor,copilot,gemini"
GITHUB_USER=""
TOAN_CUC=0
TU_DONG_HOA=0
THUC_HIEN=0

while [ $# -gt 0 ]; do
  case "$1" in
    --du-an|-DuAn) DU_AN="${2:-}"; shift 2 ;;
    --cong-cu|-CongCu) CONG_CU="${2:-}"; shift 2 ;;
    --github|-GitHub) GITHUB_USER="${2#@}"; shift 2 ;;
    --toan-cuc|-ToanCuc) TOAN_CUC=1; shift ;;
    --tu-dong-hoa|-TuDongHoa) TU_DONG_HOA=1; shift ;;
    --thuc-hien|-ThucHien) THUC_HIEN=1; shift ;;
    *) echo "Tham so khong hop le: $1" >&2; exit 1 ;;
  esac
done

if [ -z "$DU_AN" ] && [ "$TOAN_CUC" -eq 0 ]; then
  echo "Can --du-an <thu muc du an> (hoac --toan-cuc)." >&2
  exit 1
fi

PHIEN_BAN="$(awk '/^## \[[0-9]+\.[0-9]+\.[0-9]+\]/ { sub(/^## \[/, ""); sub(/\].*$/, ""); print; exit }' "$KIT/CHANGELOG.md")"
if [ -z "$PHIEN_BAN" ]; then echo "Khong doc duoc phien ban trong CHANGELOG.md" >&2; exit 1; fi
NGAY="$(date +%Y-%m-%d)"

DUNG_CLAUDE=0; DUNG_CODEX=0; DUNG_CURSOR=0; DUNG_COPILOT=0; DUNG_GEMINI=0; DUNG_AGENTS=0
IFS=',' read -r -a MANG_CC <<< "$CONG_CU"
DS_CC=""
for raw in "${MANG_CC[@]}"; do
  c="$(printf '%s' "$raw" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
  if [ -z "$c" ]; then continue; fi
  case "$c" in
    claude) DUNG_CLAUDE=1 ;;
    codex) DUNG_CODEX=1; DUNG_AGENTS=1 ;;
    cursor) DUNG_CURSOR=1; DUNG_AGENTS=1 ;;
    copilot) DUNG_COPILOT=1; DUNG_AGENTS=1 ;;
    gemini) DUNG_GEMINI=1; DUNG_AGENTS=1 ;;
    *) echo "Cong cu khong hop le: $c (hop le: claude, codex, cursor, copilot, gemini)" >&2; exit 1 ;;
  esac
  DS_CC="${DS_CC:+$DS_CC, }$c"
done

TEN_DU_AN=""
if [ -n "$DU_AN" ]; then
  case "$DU_AN" in "~") DU_AN="$HOME" ;; "~/"*) DU_AN="$HOME/${DU_AN#~/}" ;; esac
  if [ "$THUC_HIEN" -eq 1 ]; then mkdir -p "$DU_AN"; fi
  if [ -d "$DU_AN" ]; then DU_AN="$(cd "$DU_AN" && pwd)"; fi
  TEN_DU_AN="$(basename "${DU_AN%/}")"
  if [ -z "$TEN_DU_AN" ] || [ "$TEN_DU_AN" = "/" ]; then TEN_DU_AN="du-an"; fi
fi

GOI_Y_DU_AN='biến môi trường `$QUY_TRINH_CHUAN_KIT` (chưa đặt thì hỏi người dùng đường dẫn bộ chuẩn)'
GOI_Y_TOAN_CUC="\"$KIT\" (nếu đã dời chỗ thì hỏi người dùng)"

DEM_TAO=0; DEM_GHIDE=0; DEM_SUA=0; DEM_GIU=0; DEM_BOQUA=0; DEM_HD=0

in_dong() {
  local hd="$1" dich="$2" gc="${3:-}" ht="$dich"
  if [ -n "$DU_AN" ]; then
    case "$dich" in "$DU_AN/"*) ht="./${dich#"$DU_AN/"}" ;; esac
  fi
  if [ -n "$gc" ]; then printf '%-9s %s  (%s)\n' "$hd" "$ht" "$gc"; else printf '%-9s %s\n' "$hd" "$ht"; fi
  case "$hd" in
    TAO) DEM_TAO=$((DEM_TAO + 1)) ;;
    GHI-DE) DEM_GHIDE=$((DEM_GHIDE + 1)) ;;
    SUA) DEM_SUA=$((DEM_SUA + 1)) ;;
    GIU) DEM_GIU=$((DEM_GIU + 1)) ;;
    BO-QUA) DEM_BOQUA=$((DEM_BOQUA + 1)) ;;
    HUONG-DAN) DEM_HD=$((DEM_HD + 1)) ;;
  esac
}

luu_bak() {
  local f="$1" bak="$1.bak"
  if [ -e "$bak" ]; then bak="$1.$(date +%Y%m%d-%H%M%S).bak"; fi
  cp "$f" "$bak"
}

ghi_tep() {
  local dich="$1" nd="$2"
  mkdir -p "$(dirname "$dich")"
  printf '%s' "$nd" > "$dich"
}

thay_bien() {
  local nd="$1" goi_y="$2"
  shopt -u patsub_replacement 2>/dev/null || true
  nd="${nd//\{\{TEN_DU_AN\}\}/$TEN_DU_AN}"
  nd="${nd//\{\{NGAY\}\}/$NGAY}"
  nd="${nd//\{\{PHIEN_BAN\}\}/$PHIEN_BAN}"
  nd="${nd//\{\{DUONG_DAN_KIT\}\}/$KIT}"
  nd="${nd//\{\{GITHUB\}\}/$GITHUB_USER}"
  nd="${nd//\{\{GOI_Y_KIT\}\}/$goi_y}"
  printf '%s\n' "$nd"
}

xu_ly_bo_chuan() {
  local dich="$1" nd="$2" gc="${3:-}" exec_bit="${4:-0}"
  if [ ! -e "$dich" ]; then
    in_dong "TAO" "$dich" "$gc"
    if [ "$THUC_HIEN" -eq 1 ]; then
      ghi_tep "$dich" "$nd"
      if [ "$exec_bit" -eq 1 ]; then chmod +x "$dich"; fi
    fi
    return 0
  fi
  local cu; cu="$(tr -d '\r' < "$dich")"$'\n'
  local nd_lf; nd_lf="$(printf '%s' "$nd" | tr -d '\r')"
  if [ "${cu%$'\n'}" = "${nd_lf%$'\n'}" ]; then
    in_dong "GIU" "$dich" "$gc"
    return 0
  fi
  in_dong "GHI-DE" "$dich" "$gc"
  if [ "$THUC_HIEN" -eq 1 ]; then
    ghi_tep "$dich" "$nd"
    if [ "$exec_bit" -eq 1 ]; then chmod +x "$dich"; fi
  fi
}

tao_skill() {
  local nguon="$1" cho_agents="$2" goi_y="$3"
  local raw; raw="$(thay_bien "$(tr -d '\r' < "$nguon")" "$goi_y")"
  local dau="<!-- Sinh tu bo quy trinh chuan v$PHIEN_BAN. Khong sua tay: sua o bo chuan (thu muc lenh/) roi chay lai cai-dat.ps1 / cai-dat.sh -->"
  awk -v cho="$cho_agents" -v dau="$dau" '
    NR==1 && $0=="---" { in_fm=1; print; next }
    in_fm && $0=="---" {
      in_fm=0; print "---"; print dau
      if (cho==1 && chi==1) print "> Chỉ chạy khi người dùng gọi trực tiếp lệnh này; không tự chạy."
      next
    }
    in_fm {
      if ($0 ~ /^disable-model-invocation:[[:space:]]*true/) chi=1
      if (cho==1 && $0 ~ /^(argument-hint|disable-model-invocation):/) next
      print; next
    }
    {
      if (cho==1) gsub(/\$ARGUMENTS/, "(phần người dùng gõ sau tên lệnh)")
      print
    }
  ' <<< "$raw"
}

them_dong_thieu() {
  local dich="$1" mau="$2"
  local thieu="" dem=0
  while IFS= read -r dong; do
    local t="${dong#"${dong%%[![:space:]]*}"}"; t="${t%"${t##*[![:space:]]}"}"
    if [ -z "$t" ]; then continue; fi
    case "$t" in \#*) continue ;; esac
    if ! grep -Fqx "$t" <(tr -d '\r' < "$dich") 2>/dev/null; then
      thieu="${thieu}${dong}"$'\n'
      dem=$((dem + 1))
    fi
  done <<< "$mau"
  if [ "$dem" -eq 0 ]; then
    in_dong "GIU" "$dich" "da du dong can thiet"
  else
    in_dong "SUA" "$dich" "them $dem dong, luu .bak"
    if [ "$THUC_HIEN" -eq 1 ]; then
      luu_bak "$dich"
      printf '\n# quy-trinh-chuan\n%s' "$thieu" >> "$dich"
    fi
  fi
}

echo ""
echo "Bo quy trinh chuan v$PHIEN_BAN  ->  ${DU_AN:-(chi cau hinh toan cuc)}"
if [ "$TU_DONG_HOA" -eq 1 ]; then
  echo "Cong cu AI: $DS_CC  |  co tu dong hoa (CI, pre-commit)"
else
  echo "Cong cu AI: $DS_CC"
fi
echo ""

if [ -n "$DU_AN" ]; then
  while IFS= read -r -d '' f; do
    rel="${f#"$KIT/khung/"}"
    dich="$DU_AN/$rel"
    bo_qua=""
    case "$rel" in
      CLAUDE.md|.claude/*) if [ "$DUNG_CLAUDE" -eq 0 ]; then bo_qua="khong dung claude"; fi ;;
      .cursor/*|.cursorignore) if [ "$DUNG_CURSOR" -eq 0 ]; then bo_qua="khong dung cursor"; fi ;;
      .github/instructions/*|.github/copilot-instructions.md) if [ "$DUNG_COPILOT" -eq 0 ]; then bo_qua="khong dung copilot"; fi ;;
      .gemini/*) if [ "$DUNG_GEMINI" -eq 0 ]; then bo_qua="khong dung gemini"; fi ;;
      .aiignore) if [ "$DUNG_AGENTS" -eq 0 ]; then bo_qua="khong dung cong cu ngoai claude"; fi ;;
      .github/workflows/*|.pre-commit-config.yaml) if [ "$TU_DONG_HOA" -eq 0 ]; then bo_qua="them --tu-dong-hoa de cai"; fi ;;
      .github/CODEOWNERS) if [ -z "$GITHUB_USER" ]; then bo_qua="them --github <ten> de cai"; fi ;;
    esac
    if [ -n "$bo_qua" ]; then in_dong "BO-QUA" "$dich" "$bo_qua"; continue; fi

    nd="$(thay_bien "$(tr -d '\r' < "$f")" "$GOI_Y_DU_AN")"$'\n'
    case "$rel" in
      docs/quy-trinh/*|.cursor/rules/*|.github/instructions/*|.github/copilot-instructions.md|.claude/hooks/*|.claude/agents/*)
        xu_ly_bo_chuan "$dich" "$nd" "" 0; continue ;;
    esac

    if [ ! -e "$dich" ]; then
      in_dong "TAO" "$dich" ""
      if [ "$THUC_HIEN" -eq 1 ]; then ghi_tep "$dich" "$nd"; fi
      continue
    fi

    case "$rel" in
      AGENTS.md)
        if grep -q 'quy-trinh-chuan' "$dich"; then in_dong "GIU" "$dich" "da cai bo chuan"
        else xu_ly_bo_chuan "$DU_AN/AGENTS.quy-trinh-chuan.md" "$nd" "AGENTS.md cu duoc giu; chay /khoi-tao de gop" 0; fi ;;
      CLAUDE.md)
        if grep -Eq '^@AGENTS\.md[[:space:]]*$' <(tr -d '\r' < "$dich"); then in_dong "GIU" "$dich" "da co @AGENTS.md"
        else
          in_dong "SUA" "$dich" "chen @AGENTS.md len dau, luu .bak"
          if [ "$THUC_HIEN" -eq 1 ]; then luu_bak "$dich"; ghi_tep "$dich" "$(printf '@AGENTS.md\n\n%s\n' "$(cat "$dich")")"; fi
        fi ;;
      .gitignore|.cursorignore|.aiignore)
        them_dong_thieu "$dich" "$nd" ;;
      .claude/settings.json)
        if grep -q 'bao-ve.cjs' "$dich"; then in_dong "GIU" "$dich" "da co luat chan va hook"
        else in_dong "HUONG-DAN" "$dich" "da co: tu gop permissions + hooks tu khung/.claude/settings.json"; fi ;;
      .gemini/settings.json)
        if grep -q 'AGENTS.md' "$dich"; then in_dong "GIU" "$dich" "da tro toi AGENTS.md"
        else in_dong "HUONG-DAN" "$dich" 'da co: tu them "context": {"fileName": ["AGENTS.md"]}'; fi ;;
      *) in_dong "GIU" "$dich" "" ;;
    esac
  done < <(find "$KIT/khung" -type f -print0 | sort -z)

  for d in "$KIT"/lenh/*/; do
    ten="$(basename "$d")"
    while IFS= read -r -d '' sf; do
      srel="${sf#"$d"}"
      if [ "$srel" = "SKILL.md" ]; then
        if [ "$DUNG_CLAUDE" -eq 1 ]; then xu_ly_bo_chuan "$DU_AN/.claude/skills/$ten/SKILL.md" "$(tao_skill "$sf" 0 "$GOI_Y_DU_AN")"$'\n' "lenh tat" 0; fi
        if [ "$DUNG_AGENTS" -eq 1 ]; then xu_ly_bo_chuan "$DU_AN/.agents/skills/$ten/SKILL.md" "$(tao_skill "$sf" 1 "$GOI_Y_DU_AN")"$'\n' "lenh tat" 0; fi
      else
        eb=0; case "$srel" in *.sh) eb=1 ;; esac
        snd="$(thay_bien "$(tr -d '\r' < "$sf")" "$GOI_Y_DU_AN")"$'\n'
        if [ "$DUNG_CLAUDE" -eq 1 ]; then xu_ly_bo_chuan "$DU_AN/.claude/skills/$ten/$srel" "$snd" "phu tro lenh" "$eb"; fi
        if [ "$DUNG_AGENTS" -eq 1 ]; then xu_ly_bo_chuan "$DU_AN/.agents/skills/$ten/$srel" "$snd" "phu tro lenh" "$eb"; fi
      fi
    done < <(find "$d" -type f -print0 | sort -z)
  done
fi

cap_nhat_toan_cuc() {
  local dich="$1" khoi="$2"
  local bd="<!-- quy-trinh-chuan:bat-dau -->" kt="<!-- quy-trinh-chuan:ket-thuc -->"
  local day_du="$bd"$'\n'"$khoi"$'\n'"$kt"$'\n'
  if [ ! -e "$dich" ]; then
    in_dong "TAO" "$dich" "toan cuc"
    if [ "$THUC_HIEN" -eq 1 ]; then ghi_tep "$dich" "$day_du"; fi
    return 0
  fi
  local cu; cu="$(tr -d '\r' < "$dich")"
  if grep -Fq "$bd" "$dich"; then
    local moi
    moi="$(QTC_BD="$bd" QTC_KT="$kt" QTC_BLOCK="$day_du" awk '
      index($0, ENVIRON["QTC_BD"]) { skip=1; printf "%s", ENVIRON["QTC_BLOCK"]; next }
      index($0, ENVIRON["QTC_KT"]) { skip=0; next }
      !skip { print }
    ' <(printf '%s\n' "$cu"))"$'\n'
    if [ "${moi%$'\n'}" = "$cu" ]; then in_dong "GIU" "$dich" "toan cuc: khong doi"; return 0; fi
    in_dong "SUA" "$dich" "toan cuc: cap nhat khoi quy-trinh-chuan, luu .bak"
    if [ "$THUC_HIEN" -eq 1 ]; then luu_bak "$dich"; ghi_tep "$dich" "$moi"; fi
  else
    in_dong "SUA" "$dich" "toan cuc: them khoi quy-trinh-chuan, luu .bak"
    if [ "$THUC_HIEN" -eq 1 ]; then luu_bak "$dich"; ghi_tep "$dich" "$(printf '%s\n\n%s' "$cu" "$day_du")"; fi
  fi
}

if [ "$TOAN_CUC" -eq 1 ]; then
  KHOI="$(thay_bien "$(tr -d '\r' < "$KIT/toan-cuc/khoi-toan-cuc.md")" "$GOI_Y_TOAN_CUC")"
  KT_NGUON="$KIT/lenh/khoi-tao/SKILL.md"
  if [ "$DUNG_CLAUDE" -eq 1 ]; then
    cap_nhat_toan_cuc "$HOME/.claude/CLAUDE.md" "$KHOI"
    xu_ly_bo_chuan "$HOME/.claude/skills/khoi-tao/SKILL.md" "$(tao_skill "$KT_NGUON" 0 "$GOI_Y_TOAN_CUC")"$'\n' "toan cuc: /khoi-tao" 0
  fi
  if [ "$DUNG_AGENTS" -eq 1 ]; then
    xu_ly_bo_chuan "$HOME/.agents/skills/khoi-tao/SKILL.md" "$(tao_skill "$KT_NGUON" 1 "$GOI_Y_TOAN_CUC")"$'\n' "toan cuc: ~/.agents/skills" 0
  fi
  if [ "$DUNG_CODEX" -eq 1 ]; then cap_nhat_toan_cuc "$HOME/.codex/AGENTS.md" "$KHOI"; fi
  if [ "$DUNG_GEMINI" -eq 1 ]; then cap_nhat_toan_cuc "$HOME/.gemini/GEMINI.md" "$KHOI"; fi
fi

echo ""
echo "Tong: TAO=$DEM_TAO  GHI-DE=$DEM_GHIDE  SUA=$DEM_SUA  GIU=$DEM_GIU  BO-QUA=$DEM_BOQUA  HUONG-DAN=$DEM_HD"
if [ "$THUC_HIEN" -eq 0 ]; then
  echo ""
  echo "Day la CHAY THU, chua ghi gi. Them --thuc-hien de ghi that."
  exit 0
fi

echo ""
echo 'Da cai xong. Buoc tiep: mo du an bang AI va chay /khoi-tao (Codex: $khoi-tao).'
if [ "$TU_DONG_HOA" -eq 1 ]; then
  echo "Kich hoat pre-commit tren may nay: pre-commit install --hook-type pre-commit --hook-type commit-msg"
fi
