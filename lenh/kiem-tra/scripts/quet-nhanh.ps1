<#
.SYNOPSIS
  Quet nhanh bi mat va code debug sot tren cac file da doi trong git.
  Ma thoat: 0 = khong phat hien bi mat hay file nhay cam bi track; 1 = co van de bao mat.
#>
$ErrorActionPreference = 'Continue'
$baoMat = 0
$debug = 0

# 1. File bi mat bi git theo doi
$tracked = @(& git ls-files 2>$null)
foreach ($f in $tracked) {
    if (-not $f) { continue }
    $ten = Split-Path -Leaf $f
    if ($ten -match '^\.env(\..+)?$' -and $ten -notmatch '^\.env\.(example|sample|template)$') {
        Write-Output "[BAO-MAT] File .env bi git theo doi: $f"
        $baoMat++
    }
    elseif ($ten -match '\.(pem|key|p12|pfx)$') {
        Write-Output "[BAO-MAT] Khoa rieng bi git theo doi: $f"
        $baoMat++
    }
}

# 2. Danh sach file da doi (ho tro ca repo moi chua co commit HEAD)
$null = & git rev-parse --verify HEAD 2>$null
$coHead = ($LASTEXITCODE -eq 0)
# Luon boc @() o ca hai phia: neu chi co 1 file, PowerShell tra ve chuoi don va "+" se thanh noi chuoi
$diffHead = @(if ($coHead) { & git diff --name-only HEAD 2>$null })
$diffStaged = @(& git diff --cached --name-only 2>$null)
$untracked = @(& git ls-files --others --exclude-standard 2>$null)
$changed = @(@($diffHead) + @($diffStaged) + @($untracked) | Where-Object { $_ } | Sort-Object -Unique)

$mauBiMat = '((?i:BEGIN [A-Z ]*PRIVATE KEY)|AKIA[0-9A-Z]{16}|sk_live_[0-9a-zA-Z]{16,}|ghp_[0-9a-zA-Z]{30,}|github_pat_[0-9a-zA-Z_]{30,}|xox[bp]-[0-9A-Za-z-]{20,}|eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}|(?i:postgres|mysql|mongodb(\+srv)?|redis)://[^/\s:@]+:[^/\s@]+@)'
$mauDebug = '\b(console\.log|debugger|var_dump|dd)\s*\(|^\s*(fmt\.Println|System\.out\.println|Console\.WriteLine|dbg!)\s*\('

foreach ($f in $changed) {
    if (-not (Test-Path -LiteralPath $f -PathType Leaf)) { continue }
    if ($f -match '^(docs/quy-trinh/|\.(claude|agents)/skills/)') { continue }
    $dong = @(Get-Content -LiteralPath $f -Encoding UTF8 -ErrorAction SilentlyContinue)
    for ($i = 0; $i -lt $dong.Count; $i++) {
        if ($dong[$i] -match $mauBiMat) {
            Write-Output "[BAO-MAT] $($f):$($i + 1): nghi ngo lo bi mat"
            $baoMat++
        }
        if ($f -notmatch '(test|spec)\.' -and $f -notmatch '^tests?/' -and $dong[$i] -match $mauDebug) {
            Write-Output "[SOT-DEBUG] $($f):$($i + 1): $($dong[$i].Trim())"
            $debug++
        }
    }
}

Write-Output "TONG-KET: bao_mat=$baoMat sot_debug=$debug file_quet=$($changed.Count)"
if ($baoMat -gt 0) { exit 1 }
exit 0
