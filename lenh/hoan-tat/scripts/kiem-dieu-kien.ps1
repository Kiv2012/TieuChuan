<#
.SYNOPSIS
  Kiem tra xac dinh dieu kien truoc Cong 2 (/hoan-tat): o chua tick, working tree, nhanh tut sau remote/main.
#>
param([string]$ThuMucThayDoi)
$ErrorActionPreference = 'Continue'
$loi = 0

if ($ThuMucThayDoi -and (Test-Path -LiteralPath (Join-Path $ThuMucThayDoi 'nhiem-vu.md'))) {
    $nv = Get-Content -LiteralPath (Join-Path $ThuMucThayDoi 'nhiem-vu.md') -Encoding UTF8
    $chuaTick = @($nv | Where-Object { $_ -match '^\s*-\s*\[\s\]\s+' })
    if ($chuaTick.Count -gt 0) {
        Write-Output "[CHUA-DAT] Con $($chuaTick.Count) nhiem vu chua tick trong nhiem-vu.md"
        $loi++
    }
}

$dirty = @(& git status --porcelain 2>$null | Where-Object { $_ -and $_ -notmatch 'bao-cao\.md$' })
if ($dirty.Count -gt 0) {
    Write-Output "[CHUA-DAT] Con thay doi chua commit (ngoai bao-cao.md): $($dirty.Count) muc"
    $loi++
}

$remotes = @(& git remote 2>$null)
if ($remotes -contains 'origin') {
    $null = & git fetch origin main --quiet 2>$null
    $tut = @(& git log --oneline HEAD..origin/main 2>$null)
    $nguon = 'origin/main'
} else {
    $tut = @(& git log --oneline HEAD..main 2>$null)
    $nguon = 'main'
}
if ($tut.Count -gt 0) {
    Write-Output "[CHUA-DAT] Nhanh dang tut sau $nguon ($($tut.Count) commit)"
    $loi++
}

Write-Output "KET-QUA-DIEU-KIEN: $(if ($loi -eq 0) { 'DAT' } else { "KHONG-DAT ($loi van de)" })"
if ($loi -gt 0) { exit 1 }
exit 0
