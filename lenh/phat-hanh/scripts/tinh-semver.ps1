<#
.SYNOPSIS
  Tinh phien ban SemVer tiep theo tu lich su Conventional Commits ke tu tag gan nhat.
#>
param([string]$HienTai = '')
$ErrorActionPreference = 'Continue'

$tag = (& git describe --tags --abbrev=0 2>$null)
if ($LASTEXITCODE -ne 0) { $tag = '' }
if ($tag) {
    $ver = $tag -replace '^v', ''
    $phamVi = "$tag..HEAD"
} else {
    $ver = if ($HienTai) { $HienTai -replace '^v', '' } else { '0.1.0' }
    $phamVi = 'HEAD'
}

if ($ver -notmatch '^(\d+)\.(\d+)\.(\d+)') { Write-Error "Phien ban khong hop le: $ver"; exit 1 }
[int]$maj = $Matches[1]; [int]$min = $Matches[2]; [int]$pat = $Matches[3]

if (-not $tag -and -not $HienTai) {
    Write-Output "HIEN-TAI: (chua co tag) -> DE-XUAT: 0.1.0 (ban dau tien)"
    exit 0
}

$log = @(& git log $phamVi --format='%s%n%b' 2>$null)
$phaVo = ($log | Where-Object { $_ -match 'BREAKING CHANGE:' -or $_ -match '^[a-z]+(\([^)]+\))?!:' }).Count -gt 0
$coFeat = ($log | Where-Object { $_ -match '^feat(\([^)]+\))?:' }).Count -gt 0

if ($phaVo) {
    if ($maj -eq 0) { $min++; $pat = 0; $lyDo = 'pha vo tuong thich o 0.x -> tang MINOR' }
    else { $maj++; $min = 0; $pat = 0; $lyDo = 'pha vo tuong thich -> tang MAJOR' }
} elseif ($coFeat) {
    $min++; $pat = 0; $lyDo = 'co commit feat -> tang MINOR'
} else {
    $pat++; $lyDo = 'sua loi / cap nhat -> tang PATCH'
}

Write-Output "HIEN-TAI: $ver -> DE-XUAT: $maj.$min.$pat ($lyDo)"
exit 0
