<#
.SYNOPSIS
  Cai bo quy trinh chuan vao mot du an. Mac dinh chi CHAY THU (khong ghi gi).
  Chay duoc tren Windows PowerShell 5.1 va PowerShell 7 (pwsh) tren Windows, macOS, Linux.
  Tren macOS/Linux khong co PowerShell thi dung truc tiep: sh cai-dat.sh --du-an ~/du-an

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File cai-dat.ps1 -DuAn C:\du-an            # chay thu, xem se lam gi
  powershell -ExecutionPolicy Bypass -File cai-dat.ps1 -DuAn C:\du-an -ThucHien  # ghi that
  pwsh -File cai-dat.ps1 -DuAn . -CongCu claude,codex -GitHub ten-github -TuDongHoa -ThucHien
  pwsh -File cai-dat.ps1 -ToanCuc -ThucHien                                      # /khoi-tao dung duoc o moi thu muc

.NOTES
  - File cua bo chuan (docs/quy-trinh/**, adapter/hook/agent, lenh tat + scripts/): cap nhat khi cai lai.
  - File cua du an (AGENTS.md, docs/cau-hinh.yaml, docs/*.md, .env.example, CHANGELOG.md...): da co thi giu nguyen.
  - AGENTS.md cu (khong phai cua bo chuan): giu nguyen, ghi ban chuan ra AGENTS.quy-trinh-chuan.md.
  - CLAUDE.md cu: chen @AGENTS.md len dau. .gitignore/.cursorignore/.aiignore cu: chi them dong con thieu. Luon luu .bak truoc khi sua.
#>
[CmdletBinding()]
param(
    [string]$DuAn,
    [string[]]$CongCu,
    [string]$GitHub,
    [switch]$ToanCuc,
    [switch]$TuDongHoa,
    [switch]$ThucHien
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$Kit = $PSScriptRoot
$Sep = [System.IO.Path]::DirectorySeparatorChar
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Read-Utf8([string]$Path) { [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8) }

function Write-Utf8([string]$Path, [string]$Text) {
    $dir = Split-Path -Parent $Path
    if ($dir -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    [System.IO.File]::WriteAllText($Path, $Text, $Utf8NoBom)
}

function Get-Lf([string]$Text) { $Text -replace "`r`n", "`n" }

# Doi xuong dong cua $Text cho giong file goc (CRLF hay LF)
function ConvertTo-EolCua([string]$Text, [string]$Goc) {
    if ($Goc.Contains("`r`n")) { return (Get-Lf $Text) -replace "`n", "`r`n" }
    return (Get-Lf $Text)
}

# Khong bao gio ghi de .bak cu: da co thi them moc thoi gian (kem so dem neu trung giay)
function Save-Bak([string]$Path) {
    $bak = "$Path.bak"
    if (Test-Path -LiteralPath $bak) {
        $ts = Get-Date -Format 'yyyyMMdd-HHmmss'
        $bak = "$Path.$ts.bak"
        $n = 1
        while (Test-Path -LiteralPath $bak) { $bak = "$Path.$ts-$n.bak"; $n++ }
    }
    Copy-Item -LiteralPath $Path -Destination $bak
}

function Join-Nhieu([string]$Goc, [string[]]$Phan) {
    $p = $Goc
    foreach ($x in $Phan) { $p = Join-Path $p $x }
    return $p
}

# ---------- Cau hinh ----------
$PhienBan = [regex]::Match((Read-Utf8 (Join-Path $Kit 'CHANGELOG.md')), '(?m)^## \[(\d+\.\d+\.\d+)\]').Groups[1].Value
if (-not $PhienBan) { throw 'Khong doc duoc phien ban trong CHANGELOG.md' }

$hopLe = @('claude', 'codex', 'cursor', 'copilot', 'gemini')
if (-not $CongCu) { $CongCu = $hopLe }
$CongCu = @($CongCu | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ })
$sai = @($CongCu | Where-Object { $hopLe -notcontains $_ })
if ($sai.Count -gt 0) { throw "Cong cu khong hop le: $($sai -join ', '). Hop le: $($hopLe -join ', ')" }
$GitHub = ([string]$GitHub).Trim().TrimStart('@')

if (-not $DuAn -and -not $ToanCuc) { throw 'Can -DuAn <thu muc du an> (hoac chi -ToanCuc).' }
$tenDuAn = ''
if ($DuAn) {
    if ($DuAn -match '^~(?=$|[\\/])') { $DuAn = $HOME + $DuAn.Substring(1) }
    if (-not [System.IO.Path]::IsPathRooted($DuAn)) { $DuAn = Join-Path (Get-Location).ProviderPath $DuAn }
    $DuAn = [System.IO.Path]::GetFullPath($DuAn)
    $tenDuAn = [System.IO.Path]::GetFileName($DuAn.TrimEnd([char[]]@('\', '/')))
    if (-not $tenDuAn) { $tenDuAn = 'du-an' }
}

$goiYDuAn = 'biến môi trường `$QUY_TRINH_CHUAN_KIT` (chưa đặt thì hỏi người dùng đường dẫn bộ chuẩn)'
$goiYToanCuc = "`"$Kit`" (nếu đã dời chỗ thì hỏi người dùng)"

$bien = [ordered]@{
    '{{TEN_DU_AN}}'     = $tenDuAn
    '{{NGAY}}'          = (Get-Date -Format 'yyyy-MM-dd')
    '{{PHIEN_BAN}}'     = $PhienBan
    '{{DUONG_DAN_KIT}}' = $Kit
    '{{GITHUB}}'        = $GitHub
}
function Expand-Bien([string]$Text, [string]$GoiY = $goiYDuAn) {
    foreach ($k in $bien.Keys) { $Text = $Text.Replace($k, [string]$bien[$k]) }
    return $Text.Replace('{{GOI_Y_KIT}}', $GoiY)
}

$dung = @{}
foreach ($c in $hopLe) { $dung[$c] = $CongCu -contains $c }
$dungAgents = @($CongCu | Where-Object { $_ -ne 'claude' }).Count -gt 0

# ---------- Lap ke hoach ----------
$keHoach = New-Object System.Collections.Generic.List[object]
function Add-KeHoach([string]$HanhDong, [string]$Dich, [string]$GhiChu = '', [string]$NoiDung = '', [switch]$SaoLuu) {
    $keHoach.Add([pscustomobject]@{ HanhDong = $HanhDong; Dich = $Dich; GhiChu = $GhiChu; NoiDung = $NoiDung; SaoLuu = [bool]$SaoLuu })
}

# Ghi file cua bo chuan: chua co -> TAO, khac -> GHI-DE, giong -> GIU
function Add-FileBoChuan([string]$Dich, [string]$NoiDung, [string]$GhiChu = '') {
    if (-not (Test-Path -LiteralPath $Dich)) { Add-KeHoach 'TAO' $Dich $GhiChu $NoiDung; return }
    if ((Get-Lf (Read-Utf8 $Dich)) -eq (Get-Lf $NoiDung)) { Add-KeHoach 'GIU' $Dich $GhiChu; return }
    Add-KeHoach 'GHI-DE' $Dich $GhiChu $NoiDung
}

# Them cac dong con thieu vao file ignore (.gitignore, .cursorignore, .aiignore)
function Add-DongIgnore([string]$Dich, [string]$Cu, [string]$Mau) {
    $coRoi = @((Get-Lf $Cu) -split "`n" | ForEach-Object { $_.Trim() })
    $thieu = @((Get-Lf $Mau) -split "`n" | Where-Object { $_.Trim() -and $_ -notmatch '^\s*#' -and $coRoi -notcontains $_.Trim() })
    if ($thieu.Count -eq 0) { Add-KeHoach 'GIU' $Dich 'da du dong can thiet'; return }
    $them = "`n# quy-trinh-chuan`n" + ($thieu -join "`n") + "`n"
    $moi = $Cu.TrimEnd() + "`n" + $them
    Add-KeHoach 'SUA' $Dich "them $($thieu.Count) dong, luu .bak" (ConvertTo-EolCua $moi $Cu) -SaoLuu
}

# ---------- Lenh tat ----------
$dauTrang = "<!-- Sinh tu bo quy trinh chuan v$PhienBan. Khong sua tay: sua o bo chuan (thu muc lenh/) roi chay lai cai-dat.ps1 / cai-dat.sh -->"
function Get-Skill([string]$Path, [switch]$ChoAgents, [string]$GoiY = $goiYDuAn) {
    $text = Get-Lf (Expand-Bien (Read-Utf8 $Path) $GoiY)
    $m = [regex]::Match($text, '\A---\n(.*?)\n---\n', 'Singleline')
    if (-not $m.Success) { throw "Thieu frontmatter: $Path" }
    $fm = $m.Groups[1].Value
    $than = $text.Substring($m.Length)
    $chen = $dauTrang
    if ($ChoAgents) {
        # Giu cac truong chuan Agent Skills (name, description, allowed-tools...); bo truong rieng cua Claude
        $chiNguoiGoi = $fm -match '(?m)^disable-model-invocation:\s*true'
        $fm = (($fm -split "`n") | Where-Object { $_ -notmatch '^(argument-hint|disable-model-invocation):' }) -join "`n"
        $than = $than.Replace('$ARGUMENTS', '(phần người dùng gõ sau tên lệnh)')
        if ($chiNguoiGoi) { $chen += "`n> Chỉ chạy khi người dùng gọi trực tiếp lệnh này; không tự chạy." }
    }
    return "---`n$fm`n---`n$chen`n$than"
}

if ($DuAn) {
    # 1) Chep khung/
    $khung = (Resolve-Path -LiteralPath (Join-Path $Kit 'khung')).ProviderPath
    foreach ($f in Get-ChildItem -LiteralPath $khung -Recurse -File -Force) {
        $relN = $f.FullName.Substring($khung.Length + 1) -replace '\\', '/'
        $dich = Join-Nhieu $DuAn ($relN -split '/')
        $coSan = Test-Path -LiteralPath $dich
        $noiDung = Expand-Bien (Read-Utf8 $f.FullName) $goiYDuAn

        # Chi cai file cua cong cu duoc chon / tuy chon duoc bat
        $boQua = $null
        if ($relN -eq 'CLAUDE.md' -or $relN -like '.claude/*') { if (-not $dung['claude']) { $boQua = 'khong dung claude' } }
        elseif ($relN -like '.cursor/*' -or $relN -eq '.cursorignore') { if (-not $dung['cursor']) { $boQua = 'khong dung cursor' } }
        elseif ($relN -like '.github/instructions/*' -or $relN -eq '.github/copilot-instructions.md') { if (-not $dung['copilot']) { $boQua = 'khong dung copilot' } }
        elseif ($relN -like '.gemini/*') { if (-not $dung['gemini']) { $boQua = 'khong dung gemini' } }
        elseif ($relN -eq '.aiignore') { if (-not $dungAgents) { $boQua = 'khong dung cong cu ngoai claude' } }
        elseif ($relN -like '.github/workflows/*' -or $relN -eq '.pre-commit-config.yaml') { if (-not $TuDongHoa) { $boQua = 'them -TuDongHoa de cai' } }
        elseif ($relN -eq '.github/CODEOWNERS') { if (-not $GitHub) { $boQua = 'them -GitHub <ten> de cai' } }
        if ($boQua) { Add-KeHoach 'BO-QUA' $dich $boQua; continue }

        # File cua bo chuan: luon cap nhat theo ban moi
        if ($relN -like 'docs/quy-trinh/*' -or $relN -like '.cursor/rules/*' -or $relN -like '.github/instructions/*' -or
            $relN -eq '.github/copilot-instructions.md' -or $relN -like '.claude/hooks/*' -or $relN -like '.claude/agents/*') {
            Add-FileBoChuan $dich $noiDung; continue
        }

        if (-not $coSan) { Add-KeHoach 'TAO' $dich '' $noiDung; continue }

        $cu = Read-Utf8 $dich
        switch ($relN) {
            'AGENTS.md' {
                if ($cu -match 'quy-trinh-chuan') { Add-KeHoach 'GIU' $dich 'da cai bo chuan' }
                else { Add-FileBoChuan (Join-Path $DuAn 'AGENTS.quy-trinh-chuan.md') $noiDung 'AGENTS.md cu duoc giu; chay /khoi-tao de gop' }
            }
            'CLAUDE.md' {
                if ($cu -match '(?m)^@AGENTS\.md\s*$') { Add-KeHoach 'GIU' $dich 'da co @AGENTS.md' }
                else { Add-KeHoach 'SUA' $dich 'chen @AGENTS.md len dau, luu .bak' ((ConvertTo-EolCua "@AGENTS.md`n`n" $cu) + $cu) -SaoLuu }
            }
            { $_ -in @('.gitignore', '.cursorignore', '.aiignore') } {
                Add-DongIgnore $dich $cu $noiDung
            }
            '.claude/settings.json' {
                if ($cu -match 'bao-ve\.cjs') { Add-KeHoach 'GIU' $dich 'da co luat chan va hook' }
                else { Add-KeHoach 'HUONG-DAN' $dich 'da co: tu gop permissions + hooks tu khung/.claude/settings.json' }
            }
            '.gemini/settings.json' {
                if ($cu -match 'AGENTS\.md') { Add-KeHoach 'GIU' $dich 'da tro toi AGENTS.md' }
                else { Add-KeHoach 'HUONG-DAN' $dich 'da co: tu them "context": {"fileName": ["AGENTS.md"]}' }
            }
            default { Add-KeHoach 'GIU' $dich }
        }
    }

    # 2) Lenh tat (gom SKILL.md va cac file phu tro trong scripts/, references/, assets/)
    foreach ($l in Get-ChildItem -LiteralPath (Join-Path $Kit 'lenh') -Directory) {
        $gocLenh = (Resolve-Path -LiteralPath $l.FullName).ProviderPath
        foreach ($sf in Get-ChildItem -LiteralPath $gocLenh -Recurse -File -Force) {
            $sRel = $sf.FullName.Substring($gocLenh.Length + 1) -replace '\\', '/'
            $phan = @($sRel -split '/')
            if ($sRel -eq 'SKILL.md') {
                if ($dung['claude']) { Add-FileBoChuan (Join-Nhieu $DuAn (@('.claude', 'skills', $l.Name) + $phan)) (Get-Skill $sf.FullName -GoiY $goiYDuAn) 'lenh tat' }
                if ($dungAgents) { Add-FileBoChuan (Join-Nhieu $DuAn (@('.agents', 'skills', $l.Name) + $phan)) (Get-Skill $sf.FullName -ChoAgents -GoiY $goiYDuAn) 'lenh tat' }
            }
            else {
                $ndPhu = Get-Lf (Expand-Bien (Read-Utf8 $sf.FullName) $goiYDuAn)
                if ($dung['claude']) { Add-FileBoChuan (Join-Nhieu $DuAn (@('.claude', 'skills', $l.Name) + $phan)) $ndPhu 'phu tro lenh' }
                if ($dungAgents) { Add-FileBoChuan (Join-Nhieu $DuAn (@('.agents', 'skills', $l.Name) + $phan)) $ndPhu 'phu tro lenh' }
            }
        }
    }
}

# 3) Toan cuc (tuy chon): /khoi-tao dung duoc o moi thu muc
function Add-KhoiToanCuc([string]$Dich, [string]$Khoi) {
    $batDau = '<!-- quy-trinh-chuan:bat-dau -->'
    $ketThuc = '<!-- quy-trinh-chuan:ket-thuc -->'
    $khoiDayDu = "$batDau`n$((Get-Lf $Khoi).Trim())`n$ketThuc`n"
    if (-not (Test-Path -LiteralPath $Dich)) { Add-KeHoach 'TAO' $Dich 'toan cuc' $khoiDayDu; return }
    $cu = Read-Utf8 $Dich
    $cuLf = Get-Lf $cu
    $m = [regex]::Match($cuLf, [regex]::Escape($batDau) + '.*?' + [regex]::Escape($ketThuc) + '\n?', 'Singleline')
    if ($m.Success) { $moi = $cuLf.Substring(0, $m.Index) + $khoiDayDu + $cuLf.Substring($m.Index + $m.Length) }
    else { $moi = $cuLf.TrimEnd() + "`n`n" + $khoiDayDu }
    if ($moi -eq $cuLf) { Add-KeHoach 'GIU' $Dich 'toan cuc: khong doi'; return }
    Add-KeHoach 'SUA' $Dich 'toan cuc: cap nhat khoi quy-trinh-chuan, luu .bak' (ConvertTo-EolCua $moi $cu) -SaoLuu
}

if ($ToanCuc) {
    $khoi = Expand-Bien (Read-Utf8 (Join-Path $Kit (Join-Path 'toan-cuc' 'khoi-toan-cuc.md'))) $goiYToanCuc
    $ktNguon = Join-Nhieu $Kit @('lenh', 'khoi-tao', 'SKILL.md')
    if ($dung['claude']) {
        Add-KhoiToanCuc (Join-Nhieu $HOME @('.claude', 'CLAUDE.md')) $khoi
        Add-FileBoChuan (Join-Nhieu $HOME @('.claude', 'skills', 'khoi-tao', 'SKILL.md')) (Get-Skill $ktNguon -GoiY $goiYToanCuc) 'toan cuc: /khoi-tao'
    }
    if ($dungAgents) {
        Add-FileBoChuan (Join-Nhieu $HOME @('.agents', 'skills', 'khoi-tao', 'SKILL.md')) (Get-Skill $ktNguon -ChoAgents -GoiY $goiYToanCuc) 'toan cuc: cong cu doc ~/.agents/skills'
    }
    if ($dung['codex']) { Add-KhoiToanCuc (Join-Nhieu $HOME @('.codex', 'AGENTS.md')) $khoi }
    if ($dung['gemini']) { Add-KhoiToanCuc (Join-Nhieu $HOME @('.gemini', 'GEMINI.md')) $khoi }
}

# ---------- In ke hoach ----------
$goc = ''
if ($DuAn) { $goc = $DuAn.TrimEnd([char[]]@('\', '/')) + $Sep }
Write-Host ''
Write-Host "Bo quy trinh chuan v$PhienBan  ->  $(if ($DuAn) { $DuAn } else { '(chi cau hinh toan cuc)' })"
Write-Host "Cong cu AI: $($CongCu -join ', ')$(if ($TuDongHoa) { '  |  co tu dong hoa (CI, pre-commit)' })"
Write-Host ''
foreach ($k in $keHoach) {
    $hienThi = $k.Dich
    if ($goc -and $hienThi.StartsWith($goc, [System.StringComparison]::OrdinalIgnoreCase)) { $hienThi = '.' + $Sep + $hienThi.Substring($goc.Length) }
    $ghiChu = if ($k.GhiChu) { "  ($($k.GhiChu))" } else { '' }
    Write-Host ('{0,-9} {1}{2}' -f $k.HanhDong, $hienThi, $ghiChu)
}
Write-Host ''
Write-Host ('Tong: ' + (($keHoach | Group-Object HanhDong | ForEach-Object { "$($_.Name)=$($_.Count)" }) -join '  '))

if (-not $ThucHien) {
    Write-Host ''
    Write-Host 'Day la CHAY THU, chua ghi gi. Them -ThucHien de ghi that.'
    return
}

# ---------- Thuc hien ----------
if ($DuAn -and -not (Test-Path -LiteralPath $DuAn)) { New-Item -ItemType Directory -Force -Path $DuAn | Out-Null }
foreach ($k in $keHoach) {
    if (@('TAO', 'GHI-DE', 'SUA') -notcontains $k.HanhDong) { continue }
    if ($k.SaoLuu -and (Test-Path -LiteralPath $k.Dich)) { Save-Bak $k.Dich }
    Write-Utf8 $k.Dich $k.NoiDung
}
Write-Host ''
Write-Host 'Da cai xong. Buoc tiep: mo du an bang AI va chay /khoi-tao (Codex: $khoi-tao).'
if ($TuDongHoa) { Write-Host 'Kich hoat pre-commit tren may nay: pre-commit install --hook-type pre-commit --hook-type commit-msg' }
