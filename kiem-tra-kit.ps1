<#
.SYNOPSIS
  Tu kiem tra bo quy trinh chuan truoc khi phat hanh phien ban moi.
  1) Noi dung: phien ban, frontmatter + cap script cua lenh tat, do dai AGENTS.md, link tren toan bo .md, bien {{...}}, BOM & EOL.
  2) Cai dat that vao thu muc tam (4 bai test): du an moi + Progressive Disclosure, chay lai, du an cu (CRLF/.bak/.gitignore/CI), hook bao-ve.cjs & quet-nhanh.ps1.
  Dung -ChiNoiDung de bo qua phan 2.
#>
param([switch]$ChiNoiDung)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$Kit = $PSScriptRoot
$loi = New-Object System.Collections.Generic.List[string]
function Read-Utf8([string]$p) { [System.IO.File]::ReadAllText($p, [System.Text.Encoding]::UTF8) }
function Get-Rel([string]$p) { $p.Substring($Kit.Length + 1) -replace '\\', '/' }
function Assert-Dung([bool]$DieuKien, [string]$ThongBao) { if (-not $DieuKien) { $loi.Add($ThongBao) } }

# ---------- 1. Noi dung ----------
$phienBan = [regex]::Match((Read-Utf8 (Join-Path $Kit 'CHANGELOG.md')), '(?m)^## \[(\d+\.\d+\.\d+)\]').Groups[1].Value
Assert-Dung ([bool]$phienBan) 'CHANGELOG.md: khong co muc "## [X.Y.Z]"'

$soLenh = 0
foreach ($d in Get-ChildItem -LiteralPath (Join-Path $Kit 'lenh') -Directory) {
    $soLenh++
    $f = Join-Path $d.FullName 'SKILL.md'
    if (-not (Test-Path -LiteralPath $f)) { $loi.Add("lenh/$($d.Name): thieu SKILL.md"); continue }
    $m = [regex]::Match(((Read-Utf8 $f) -replace "`r`n", "`n"), '\A---\n(.*?)\n---\n', 'Singleline')
    if (-not $m.Success) { $loi.Add("lenh/$($d.Name): thieu frontmatter"); continue }
    $fm = $m.Groups[1].Value
    $ten = [regex]::Match($fm, '(?m)^name:\s*(.+?)\s*$').Groups[1].Value
    $moTa = [regex]::Match($fm, '(?m)^description:\s*(.*?)\s*$').Groups[1].Value
    if ($moTa -match '^[>|]') { $moTa = ([regex]::Match($fm, '(?ms)^description:\s*[>|][-+]?\s*\n((?:[ \t]+.*(?:\n|$))+)').Groups[1].Value -replace '\s+', ' ').Trim() }
    Assert-Dung ($ten -eq $d.Name) "lenh/$($d.Name): name '$ten' khac ten thu muc"
    Assert-Dung ($ten -match '^[a-z0-9]+(-[a-z0-9]+)*$') "lenh/$($d.Name): name chi duoc a-z, 0-9, '-'"
    Assert-Dung ($moTa.Length -gt 0 -and $moTa.Length -le 1024) "lenh/$($d.Name): description rong hoac > 1024 ky tu"

    $tmScript = Join-Path $d.FullName 'scripts'
    if (Test-Path -LiteralPath $tmScript) {
        foreach ($ps in Get-ChildItem -LiteralPath $tmScript -Filter *.ps1) {
            $sh = Join-Path $tmScript ($ps.BaseName + '.sh')
            Assert-Dung (Test-Path -LiteralPath $sh) "lenh/$($d.Name)/scripts: co $($ps.Name) nhung thieu $($ps.BaseName).sh"
        }
    }
}

$agents = Join-Path $Kit (Join-Path 'khung' 'AGENTS.md')
$soDong = @(Get-Content -LiteralPath $agents -Encoding UTF8).Count
$soByte = (Get-Item -LiteralPath $agents).Length
Assert-Dung ($soDong -le 200) "khung/AGENTS.md: $soDong dong (toi da 200)"
Assert-Dung ($soByte -lt 32768) "khung/AGENTS.md: $soByte byte (toi da 32 KiB)"

# Link tuong doi tren TOAN BO file .md trong kit (khung/, lenh/, toan-cuc/, goc repo)
$md = @(Get-ChildItem -LiteralPath $Kit -Recurse -File -Filter *.md | Where-Object { $_.FullName -notmatch '\\\.git(\\|$)' })
foreach ($f in $md) {
    $t = [regex]::Replace((Read-Utf8 $f.FullName), '(?s)```.*?```', '')
    $t = [regex]::Replace($t, '`[^`\r\n]+`', '')
    foreach ($m in [regex]::Matches($t, '\[([^\]]*)\]\(([^)\s]+)\)')) {
        $nhan = $m.Groups[1].Value; $dich = $m.Groups[2].Value
        if ($dich -match '^(https?:|mailto:|#)') { continue }
        $duongDan = ($dich -split '#')[0]
        if (-not $duongDan) { continue }
        $tuyetDoi = [System.IO.Path]::GetFullPath((Join-Path $f.DirectoryName $duongDan))
        Assert-Dung (Test-Path -LiteralPath $tuyetDoi) "$(Get-Rel $f.FullName): link hong -> $dich"
        if ($nhan -match '^[\w./-]+\.md$') {
            Assert-Dung ($nhan -eq $duongDan -or $nhan -eq ($duongDan -split '/')[-1]) "$(Get-Rel $f.FullName): nhan link '$nhan' khac dich '$duongDan'"
        }
    }
}

# Bien {{...}}: chi dung tap cai-dat.ps1 / cai-dat.sh thay duoc
$bienHopLe = @('{{TEN_DU_AN}}', '{{NGAY}}', '{{PHIEN_BAN}}', '{{DUONG_DAN_KIT}}', '{{GITHUB}}', '{{GOI_Y_KIT}}')
$tatCa = @(Get-ChildItem -LiteralPath (Join-Path $Kit 'khung') -Recurse -File -Force) +
         @(Get-ChildItem -LiteralPath (Join-Path $Kit 'lenh') -Recurse -File -Force) +
         @(Get-ChildItem -LiteralPath (Join-Path $Kit 'toan-cuc') -Recurse -File -Force)
foreach ($f in $tatCa) {
    foreach ($m in [regex]::Matches((Read-Utf8 $f.FullName), '\{\{[A-Za-z_]+\}\}')) {
        Assert-Dung ($bienHopLe -contains $m.Value) "$(Get-Rel $f.FullName): bien la $($m.Value)"
    }
}

# Kiem BOM & EOL theo .gitattributes: tat ca .ps1 co BOM + CRLF; .sh khong BOM + LF
foreach ($f in Get-ChildItem -LiteralPath $Kit -Recurse -File -Filter *.ps1 | Where-Object { $_.FullName -notmatch '\\\.git(\\|$)' }) {
    $b = [System.IO.File]::ReadAllBytes($f.FullName)
    $coBom = $b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF
    $txt = Read-Utf8 $f.FullName
    Assert-Dung $coBom "$(Get-Rel $f.FullName): thieu UTF-8 BOM cho Windows PowerShell 5.1"
    Assert-Dung (-not ($txt -match "(?<!`r)`n")) "$(Get-Rel $f.FullName): chua luu CRLF theo .gitattributes"
}
foreach ($f in Get-ChildItem -LiteralPath $Kit -Recurse -File -Filter *.sh | Where-Object { $_.FullName -notmatch '\\\.git(\\|$)' }) {
    $b = [System.IO.File]::ReadAllBytes($f.FullName)
    $coBom = $b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF
    $txt = Read-Utf8 $f.FullName
    Assert-Dung (-not $coBom) "$(Get-Rel $f.FullName): file .sh khong duoc co BOM"
    Assert-Dung (-not $txt.Contains("`r`n")) "$(Get-Rel $f.FullName): file .sh phai dung LF"
}

# Moi file .ps1 phai phan tich cu phap duoc (bat loi chi lo ra khi chay, vd "lenh; dieu-kien" trong if)
foreach ($f in Get-ChildItem -LiteralPath $Kit -Recurse -File -Filter *.ps1) {
    $loiCuPhap = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($f.FullName, [ref]$null, [ref]$loiCuPhap)
    Assert-Dung ($loiCuPhap.Count -eq 0) "$(Get-Rel $f.FullName): loi cu phap PowerShell ($($loiCuPhap.Count))"
}

# ---------- 2. Cai dat that vao thu muc tam ----------
$soPhepThu = 0
if (-not $ChiNoiDung) {
    $caiDat = Join-Path $Kit 'cai-dat.ps1'
    $voChu = "$([char]0xE1)$([char]0xBB)|$([char]0xC6)$([char]0xB0)|$([char]0xC3)$([char]0xA1)"
    $tam = Join-Path ([System.IO.Path]::GetTempPath()) ("qtc-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
    function Get-Tep([string]$Goc, [string]$Rel) { Join-Path $Goc ($Rel -replace '/', [System.IO.Path]::DirectorySeparatorChar) }
    function Test-Tep([string]$Goc, [string]$Rel) { Test-Path -LiteralPath (Get-Tep $Goc $Rel) }
    function Read-Tep([string]$Goc, [string]$Rel) { Read-Utf8 (Get-Tep $Goc $Rel) }
    try {
        # T1: du an moi, du 5 cong cu + Progressive Disclosure + khong ro duong dan may cai
        $p1 = Join-Path $tam 'moi'
        & $caiDat -DuAn $p1 -ThucHien *> $null
        foreach ($r in 'AGENTS.md', 'CLAUDE.md', 'CHANGELOG.md', '.gitignore', '.cursorignore', '.aiignore', '.env.example',
            'docs/cau-hinh.yaml', '.claude/settings.json', '.claude/hooks/bao-ve.cjs', '.claude/agents/danh-gia.md',
            '.cursor/rules/tieu-chuan.mdc', '.github/copilot-instructions.md', '.github/instructions/tieu-chuan.instructions.md',
            '.gemini/settings.json', 'docs/quy-trinh/09-van-hanh.md',
            'docs/quy-trinh/tieu-chuan/tham-khao/cau-hinh-linter-mau.md', 'docs/quy-trinh/tieu-chuan/tham-khao/mau-code-theo-stack.md',
            '.claude/skills/kiem-tra/scripts/quet-nhanh.ps1', '.agents/skills/kiem-tra/scripts/quet-nhanh.sh',
            '.claude/skills/de-xuat/SKILL.md', '.agents/skills/de-xuat/SKILL.md') {
            Assert-Dung (Test-Tep $p1 $r) "cai-dat T1: thieu $r"
        }
        foreach ($r in '.github/workflows/kiem-tra.yml', '.pre-commit-config.yaml', '.github/CODEOWNERS') {
            Assert-Dung (-not (Test-Tep $p1 $r)) "cai-dat T1: khong duoc tao $r khi chua bat tham so"
        }
        foreach ($f in Get-ChildItem -LiteralPath $p1 -Recurse -File -Force) {
            $b = [System.IO.File]::ReadAllBytes($f.FullName)
            $nd = Read-Utf8 $f.FullName
            Assert-Dung (-not ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF)) "cai-dat T1: co BOM $($f.Name)"
            Assert-Dung (-not ($nd -match '\{\{[A-Za-z_]+\}\}')) "cai-dat T1: con bien chua thay trong $($f.Name)"
            Assert-Dung (-not ($nd -match $voChu)) "cai-dat T1: vo chu tieng Viet trong $($f.Name)"
        }
        $ktDuAn = Read-Tep $p1 '.claude/skills/khoi-tao/SKILL.md'
        Assert-Dung (-not $ktDuAn.Contains($Kit)) 'cai-dat T1: khoi-tao trong du an bi ro duong dan may ca nhan'
        $skC = Read-Tep $p1 '.claude/skills/danh-gia/SKILL.md'
        $skA = Read-Tep $p1 '.agents/skills/danh-gia/SKILL.md'
        Assert-Dung ($skC.Contains('$ARGUMENTS')) 'cai-dat T1: ban Claude phai giu $ARGUMENTS'
        Assert-Dung (-not $skA.Contains('$ARGUMENTS') -and -not $skA.Contains('argument-hint')) 'cai-dat T1: ban .agents con truong rieng cua Claude'
        Assert-Dung ($skA.Contains('allowed-tools:')) 'cai-dat T1: ban .agents phai giu allowed-tools chuan Agent Skills'
        Assert-Dung ((Read-Tep $p1 '.agents/skills/hoan-tat/SKILL.md').Contains('Chỉ chạy khi người dùng')) 'cai-dat T1: .agents/hoan-tat thieu dong "chi chay khi nguoi dung goi"'

        # T2: cai lai -> file bo chuan duoc cap nhat, file du an giu nguyen
        [System.IO.File]::AppendAllText((Get-Tep $p1 'docs/quy-trinh/00-tong-quan.md'), 'DAU-THU-BO-CHUAN')
        [System.IO.File]::AppendAllText((Get-Tep $p1 '.claude/hooks/bao-ve.cjs'), '// DAU-THU-HOOK')
        [System.IO.File]::AppendAllText((Get-Tep $p1 'AGENTS.md'), 'DAU-THU-DU-AN')
        [System.IO.File]::AppendAllText((Get-Tep $p1 'docs/cau-hinh.yaml'), '# DAU-THU-CAU-HINH')
        & $caiDat -DuAn $p1 -ThucHien *> $null
        Assert-Dung (-not (Read-Tep $p1 'docs/quy-trinh/00-tong-quan.md').Contains('DAU-THU-BO-CHUAN')) 'cai-dat T2: file bo chuan khong duoc cap nhat'
        Assert-Dung (-not (Read-Tep $p1 '.claude/hooks/bao-ve.cjs').Contains('DAU-THU-HOOK')) 'cai-dat T2: hook khong duoc cap nhat'
        Assert-Dung ((Read-Tep $p1 'AGENTS.md').Contains('DAU-THU-DU-AN')) 'cai-dat T2: AGENTS.md cua du an bi ghi de'
        Assert-Dung ((Read-Tep $p1 'docs/cau-hinh.yaml').Contains('DAU-THU-CAU-HINH')) 'cai-dat T2: cau-hinh.yaml cua du an bi ghi de'

        # T3: du an da co cau hinh (CRLF), -GitHub "@abc", -TuDongHoa, chi claude + codex
        $p2 = Join-Path $tam 'cu'
        New-Item -ItemType Directory -Force -Path $p2 | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $p2 'CLAUDE.md'), "# Ghi chu cu`r`n- dong 2`r`n")
        [System.IO.File]::WriteAllText((Join-Path $p2 'AGENTS.md'), "# cu`n")
        [System.IO.File]::WriteAllText((Join-Path $p2 '.gitignore'), "node_modules/`r`n")
        $claudeGoc = Read-Utf8 (Join-Path $p2 'CLAUDE.md')
        for ($i = 1; $i -le 2; $i++) { & $caiDat -DuAn $p2 -CongCu 'claude,codex' -GitHub '@abc' -TuDongHoa -ThucHien *> $null }
        $claude = Read-Tep $p2 'CLAUDE.md'
        Assert-Dung ($claude.StartsWith("@AGENTS.md`r`n")) 'cai-dat T3: CLAUDE.md khong duoc chen @AGENTS.md (CRLF) len dau'
        Assert-Dung (-not ($claude -match "[^`r]`n")) 'cai-dat T3: CLAUDE.md bi tron xuong dong LF/CRLF'
        Assert-Dung ((Read-Tep $p2 'CLAUDE.md.bak') -eq $claudeGoc) 'cai-dat T3: CLAUDE.md.bak khong con ban goc'
        Assert-Dung (@(Get-ChildItem -LiteralPath $p2 -Filter 'CLAUDE.md*.bak').Count -eq 1) 'cai-dat T3: chay lai van tao them .bak'
        Assert-Dung ((Read-Tep $p2 'AGENTS.md') -eq "# cu`n") 'cai-dat T3: AGENTS.md cu bi sua'
        Assert-Dung (Test-Tep $p2 'AGENTS.quy-trinh-chuan.md') 'cai-dat T3: thieu AGENTS.quy-trinh-chuan.md'
        $gi = Read-Tep $p2 '.gitignore'
        Assert-Dung ($gi.Contains('node_modules/') -and $gi.Contains('.env')) 'cai-dat T3: .gitignore khong duoc bo sung dung'
        Assert-Dung (([regex]::Matches($gi, '# quy-trinh-chuan')).Count -eq 1) 'cai-dat T3: .gitignore bi them lap khi chay lai'
        $co = Read-Tep $p2 '.github/CODEOWNERS'
        Assert-Dung ($co.Contains('@abc') -and -not $co.Contains('@@')) 'cai-dat T3: CODEOWNERS sai ten GitHub'
        $ci = Read-Tep $p2 '.github/workflows/kiem-tra.yml'
        Assert-Dung ($ci.Contains('$RUNNER_TEMP/gitleaks') -and (Test-Tep $p2 '.pre-commit-config.yaml')) 'cai-dat T3: -TuDongHoa khong cai CI/pre-commit dung chuan'
        Assert-Dung (-not (Test-Tep $p2 '.cursor') -and -not (Test-Tep $p2 '.gemini')) 'cai-dat T3: cai file cua cong cu khong duoc chon'

        # T4: kiem chung thuc thi hook bao-ve.cjs (neu co node) va script quet-nhanh.ps1
        $hook = Get-Tep $p1 '.claude/hooks/bao-ve.cjs'
        $eapCu = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            if (Get-Command node -ErrorAction SilentlyContinue) {
                $null = '{"tool_name":"Read","tool_input":{"file_path":".env.example"}}' | & node $hook 2>&1
                Assert-Dung ($LASTEXITCODE -eq 0) 'cai-dat T4: bao-ve.cjs chan nham .env.example'
                $msgEnv = ('{"tool_name":"Read","tool_input":{"file_path":"apps/api/.env"}}' | & node $hook 2>&1) -join "`n"
                Assert-Dung ($LASTEXITCODE -eq 2 -and $msgEnv.Contains('CHAN:')) 'cai-dat T4: bao-ve.cjs khong chan apps/api/.env'
                $msgGit = ('{"tool_name":"Bash","tool_input":{"command":"git commit -m test --no-verify"}}' | & node $hook 2>&1) -join "`n"
                Assert-Dung ($LASTEXITCODE -eq 2 -and $msgGit.Contains('CHAN:')) 'cai-dat T4: bao-ve.cjs khong chan git commit --no-verify'
            }
            Push-Location $p1
            try {
                $null = & git init -q 2>&1
                [System.IO.File]::WriteAllText((Join-Path $p1 'leak.ts'), "const k = 'AKIA1234567890ABCDEF';`n")
                $kqQuet = (& (Get-Tep $p1 '.claude/skills/kiem-tra/scripts/quet-nhanh.ps1') 2>&1) -join "`n"
                Assert-Dung ($LASTEXITCODE -eq 1 -and $kqQuet.Contains('[BAO-MAT]')) 'cai-dat T4: quet-nhanh.ps1 khong bat duoc AKIA key'
                # Repo da co commit va CHI MOT file doi: truong hop pho bien nhat, tung lam mang bi noi thanh chuoi
                Remove-Item -LiteralPath (Join-Path $p1 'leak.ts')
                [System.IO.File]::WriteAllText((Join-Path $p1 'mot-file.ts'), "const k = 1;`n")
                $null = & git -c user.name=t -c user.email=t@x.invalid add -A 2>&1
                $null = & git -c user.name=t -c user.email=t@x.invalid commit -qm init 2>&1
                # Sua mot file DA TRACK roi stage: git diff HEAD va git diff --cached deu tra ve dung 1 dong
                [System.IO.File]::WriteAllText((Join-Path $p1 'mot-file.ts'), "const k = 'AKIA1234567890ABCDEF';`n")
                $null = & git add mot-file.ts 2>&1
                $kqMot = (& (Get-Tep $p1 '.claude/skills/kiem-tra/scripts/quet-nhanh.ps1') 2>&1) -join "`n"
                Assert-Dung ($LASTEXITCODE -eq 1 -and $kqMot.Contains('mot-file.ts')) 'cai-dat T4: quet-nhanh.ps1 bo sot bi mat khi chi co 1 file doi'
                $kqDk = (& (Get-Tep $p1 '.claude/skills/hoan-tat/scripts/kiem-dieu-kien.ps1') 2>&1) -join "`n"
                Assert-Dung ($kqDk.Contains('KET-QUA-DIEU-KIEN')) 'cai-dat T4: kiem-dieu-kien.ps1 khong chay duoc'
            }
            finally { Pop-Location }
        }
        finally { $ErrorActionPreference = $eapCu }

        $soPhepThu = 4
    }
    catch { $loi.Add("cai-dat: loi khi chay thu: $($_.Exception.Message)") }
    finally { if (Test-Path -LiteralPath $tam) { Remove-Item -LiteralPath $tam -Recurse -Force } }
}

# ---------- Ket qua ----------
Write-Host "Phien ban: $phienBan  |  Lenh tat: $soLenh  |  AGENTS.md: $soDong dong, $soByte byte  |  File .md: $($md.Count)  |  Phep thu cai dat: $soPhepThu/4"
foreach ($l in $loi) { Write-Host "LOI   $l" }
if ($loi.Count -gt 0) { Write-Host "KET QUA: KHONG DAT ($($loi.Count) loi)"; exit 1 }
Write-Host 'KET QUA: DAT'
