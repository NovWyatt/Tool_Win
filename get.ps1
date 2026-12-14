<#
  Tải nhanh từng công cụ lẻ (hoặc TramTool-Core) từ GitHub Releases của NovWyatt/Tool_Win.
  Tự kiểm tra SHA-256 theo manifest.json, giải nén, gỡ chặn Mark-of-the-Web (Unblock-File) và mở/chạy ngay.

  Cách dùng 1 dòng trên Windows PowerShell:
    # Hiện menu chọn công cụ:
    irm https://raw.githubusercontent.com/NovWyatt/Tool_Win/main/get.ps1 | iex

    # Tải trực tiếp 1 công cụ theo mã (vd: sua-may-in, wifi-fix, may-in-lan, core):
    & ([scriptblock]::Create((irm https://raw.githubusercontent.com/NovWyatt/Tool_Win/main/get.ps1))) sua-may-in
    & ([scriptblock]::Create((irm https://raw.githubusercontent.com/NovWyatt/Tool_Win/main/get.ps1))) wifi-fix -Run
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$Tool = '',
    [string]$Dest = '',
    [string]$Tag = 'latest',
    [switch]$Run,
    [switch]$List
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch { }

$Repo = 'NovWyatt/Tool_Win'
$BaseUrl = if ($Tag -eq 'latest') {
    "https://github.com/$Repo/releases/latest/download"
} else {
    "https://github.com/$Repo/releases/download/$Tag"
}

if ([string]::IsNullOrWhiteSpace($Dest)) {
    $dl = Join-Path $env:USERPROFILE 'Downloads'
    $Dest = if (Test-Path -LiteralPath $dl) { Join-Path $dl 'TramTool' } else { Join-Path $env:TEMP 'TramTool' }
}

Write-Host "Dang lay danh sach cong cu tu $Repo ($Tag)..." -ForegroundColor Cyan
$manifest = Invoke-RestMethod -Uri "$BaseUrl/manifest.json" -TimeoutSec 20

$items = @($manifest.tools)
if ($List) {
    Write-Host ("Tram Tool v{0} ({1} cong cu le + core)" -f $manifest.version, $items.Count) -ForegroundColor Green
    Write-Host ("  {0,-18} | {1,7} | {2}" -f 'core', ("{0:N0} KB" -f ($manifest.core.sizeBytes / 1KB)), 'Tram Tool day du (giao dien web + 20 cong cu)')
    foreach ($t in $items) {
        Write-Host ("  {0,-18} | {1,7} | {2}" -f $t.id, ("{0:N0} KB" -f ($t.sizeBytes / 1KB)), $t.name)
    }
    return
}

if ([string]::IsNullOrWhiteSpace($Tool)) {
    Write-Host ''
    Write-Host ("=== TRAM TOOL v{0} — CHON CONG CU CAN TAI ===" -f $manifest.version) -ForegroundColor Cyan
    Write-Host ("  [ 0] {0,-18} ({1,6:N0} KB)  Tram Tool Core (giao dien web + tat ca cong cu)" -f 'core', ($manifest.core.sizeBytes / 1KB)) -ForegroundColor Yellow
    for ($i = 0; $i -lt $items.Count; $i++) {
        $t = $items[$i]
        Write-Host ("  [{0,2}] {1,-18} ({2,6:N0} KB)  {3}" -f ($i + 1), $t.id, ($t.sizeBytes / 1KB), $t.name)
    }
    Write-Host ''
    $pick = (Read-Host "Nhap so (0 - $($items.Count)) hoac ma cong cu").Trim()
    if ([string]::IsNullOrWhiteSpace($pick)) { return }
    $idx = -1
    if ([int]::TryParse($pick, [ref]$idx)) {
        if ($idx -eq 0) { $Tool = 'core' }
        elseif ($idx -ge 1 -and $idx -le $items.Count) { $Tool = $items[$idx - 1].id }
        else { throw "Lua chon khong hop le: $pick" }
    } else {
        $Tool = $pick
    }
}

$target = $null
$extractSub = ''
if ($Tool -ieq 'core' -or $Tool -ieq 'tramtool') {
    $target = $manifest.core
    $extractSub = 'TramTool'
} else {
    $target = $items | Where-Object { $_.id -ieq $Tool } | Select-Object -First 1
    if ($null -eq $target) {
        throw "Khong tim thay cong cu '$Tool'. Chay voi -List de xem danh sach."
    }
    $extractSub = $target.id
}

New-Item -ItemType Directory -Path $Dest -Force | Out-Null
$zipPath = Join-Path $env:TEMP ("tramtool_{0}_{1}" -f $manifest.version, $target.zip)

Write-Host ("Dang tai {0} ({1:N1} KB)..." -f $target.zip, ($target.sizeBytes / 1KB)) -ForegroundColor Cyan
Invoke-WebRequest -Uri "$BaseUrl/$($target.zip)" -OutFile $zipPath -UseBasicParsing -TimeoutSec 60

$actualHash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
if ($actualHash -ne $target.sha256.ToLowerInvariant()) {
    Remove-Item -LiteralPath $zipPath -Force -ErrorAction SilentlyContinue
    throw "Sai ma SHA-256 cho $($target.zip)! Ky vong $($target.sha256), nhan duoc $actualHash."
}
Write-Host "  [OK] SHA-256 khop." -ForegroundColor Green

$outFolder = Join-Path $Dest $extractSub
if (Test-Path -LiteralPath $outFolder) {
    Remove-Item -LiteralPath $outFolder -Recurse -Force
}
Expand-Archive -LiteralPath $zipPath -DestinationPath $Dest -Force
Remove-Item -LiteralPath $zipPath -Force -ErrorAction SilentlyContinue

# Bo dau chan Mark-of-the-Web de .bat / .ps1 chay khong bi Windows chan
Get-ChildItem -LiteralPath $outFolder -Recurse -File -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue

Write-Host "Da giai nen tai: $outFolder" -ForegroundColor Green

$entryPath = if ($target.entryBat) { Join-Path $outFolder $target.entryBat } else { '' }
if ($entryPath -and (Test-Path -LiteralPath $entryPath)) {
    $shouldRun = $Run.IsPresent
    if (-not $shouldRun) {
        $ans = Read-Host "Chay ngay $($target.entryBat)? [Y/N] (Enter = mo thu muc)"
        $shouldRun = ($ans -match '^[Yy]')
    }
    if ($shouldRun) {
        Start-Process -FilePath $entryPath -WorkingDirectory $outFolder
        return
    }
}

Start-Process explorer.exe -ArgumentList $outFolder
