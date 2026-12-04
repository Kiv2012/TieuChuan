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

$dirty = @(& git status --porcelain 2>$null | Where-Object { $_ -and $_ -notmatch 'bao-cao\.md"?$' })
if ($dirty.Count -gt 0) {
    Write-Output "[CHUA-DAT] Con thay doi chua commit (ngoai bao-cao.md): $($dirty.Count) muc"
    $loi++
}

# PowerShell 5.1 khong cho "lenh; dieu-kien" trong ngoac cua if/elseif, nen tach thanh ham
function Test-GitRef([string]$Ref) {
    & git show-ref --verify --quiet $Ref 2>$null
    return ($LASTEXITCODE -eq 0)
}

$remotes = @(& git remote 2>$null)
$nhanhChinh = ''
if ($remotes -contains 'origin') {
    $null = & git fetch origin --quiet 2>$null
    $headRef = (& git symbolic-ref refs/remotes/origin/HEAD 2>$null)
    if ($headRef -match 'refs/remotes/origin/(.+)$') { $nhanhChinh = $Matches[1] }
    elseif (Test-GitRef 'refs/remotes/origin/main') { $nhanhChinh = 'main' }
    elseif (Test-GitRef 'refs/remotes/origin/master') { $nhanhChinh = 'master' }
    $nguon = if ($nhanhChinh) { "origin/$nhanhChinh" } else { '' }
} else {
    if (Test-GitRef 'refs/heads/main') { $nhanhChinh = 'main' }
    elseif (Test-GitRef 'refs/heads/master') { $nhanhChinh = 'master' }
    $nguon = $nhanhChinh
}
$tut = @(if ($nguon) { & git log --oneline "HEAD..$nguon" 2>$null })
if ($tut.Count -gt 0) {
    Write-Output "[CHUA-DAT] Nhanh dang tut sau $nguon ($($tut.Count) commit)"
    $loi++
}

Write-Output "KET-QUA-DIEU-KIEN: $(if ($loi -eq 0) { 'DAT' } else { "KHONG-DAT ($loi van de)" })"
if ($loi -gt 0) { exit 1 }
exit 0
