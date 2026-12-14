<#
  Đóng gói từng công cụ lẻ (<id>.zip) + gói lõi nhẹ TramTool-Core.zip (~1-2 MB) + manifest.json + SHA256SUMS.txt.
  Chỉ lấy file được git theo dõi (kể cả submodule mdf2sql), loại bỏ tests/, hub/dev/, LuuTru/, .venv, mô hình và dữ liệu khách.
  Dùng tại máy phát triển hoặc trong GitHub Actions (.github/workflows/release-tools.yml).
#>
[CmdletBinding()]
param(
    [string]$OutDir = '',
    [string]$Version = ''
)

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem

$RepoDir = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = Join-Path $RepoDir 'release-out'
}
$OutDir = [IO.Path]::GetFullPath($OutDir)

if ([string]::IsNullOrWhiteSpace($Version)) {
    $hubText = [IO.File]::ReadAllText((Join-Path $RepoDir 'hub\TramTool.ps1'), [Text.Encoding]::UTF8)
    $Version = if ($hubText -match "\`$HubVersion = '([^']+)'") { $Matches[1] } else { '0.0.0' }
}

function Test-SkipPath([string]$RelPosix) {
    $p = $RelPosix.Replace('\', '/')
    foreach ($pre in 'tests/', 'hub/dev/', 'hub/data/', '.github/') {
        if ($p.StartsWith($pre, [StringComparison]::OrdinalIgnoreCase)) { return $true }
    }
    if ($p -match '(^|/)tests/' -or $p -match '(^|/)LuuTru/' -or $p -match '(^|/)\.git') { return $true }
    if ($p -in '.gitattributes', '.gitignore', '.gitmodules') { return $true }
    return $false
}

function New-CleanZip {
    param(
        [string]$ZipPath,
        [hashtable[]]$Entries
    )
    if (Test-Path -LiteralPath $ZipPath) { Remove-Item -LiteralPath $ZipPath -Force }
    $zip = [IO.Compression.ZipFile]::Open($ZipPath, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($e in $Entries) {
            [IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $zip,
                $e.FullPath,
                $e.EntryName,
                [IO.Compression.CompressionLevel]::Optimal
            ) | Out-Null
        }
    } finally {
        $zip.Dispose()
    }
}

function Get-FileSha256([string]$Path) {
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

if (Test-Path -LiteralPath $OutDir) {
    Remove-Item -LiteralPath $OutDir -Recurse -Force
}
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null

# Lấy danh sách file theo dõi bởi git (cả submodule)
$trackedRaw = git -C $RepoDir ls-files --recurse-submodules
if ($LASTEXITCODE -ne 0) { throw "git ls-files thất bại (mã $LASTEXITCODE)." }

$tracked = @(
    $trackedRaw |
    Where-Object { -not [string]::IsNullOrWhiteSpace($_) } |
    ForEach-Object { $_.Trim() } |
    Where-Object {
        -not (Test-SkipPath $_) -and
        (Test-Path -LiteralPath (Join-Path $RepoDir ($_.Replace('/', '\'))) -PathType Leaf)
    } |
    Sort-Object -Unique
)

$manifestTools = @()
$checksumLines = @()

# 1. Đóng từng công cụ lẻ trong tools/<id>/
$toolDirs = Get-ChildItem -LiteralPath (Join-Path $RepoDir 'tools') -Directory | Sort-Object Name
foreach ($td in $toolDirs) {
    $id = $td.Name
    $prefix = "tools/$id/"
    $toolFiles = @($tracked | Where-Object { $_.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase) })
    if ($toolFiles.Count -eq 0) { continue }

    $entries = foreach ($rel in $toolFiles) {
        $sub = $rel.Substring($prefix.Length)
        @{
            FullPath  = Join-Path $RepoDir ($rel.Replace('/', '\'))
            EntryName = "$id/$sub"
        }
    }

    $zipName = "$id.zip"
    $zipPath = Join-Path $OutDir $zipName
    New-CleanZip -ZipPath $zipPath -Entries $entries

    $hash = Get-FileSha256 $zipPath
    $size = (Get-Item -LiteralPath $zipPath).Length

    # Đọc metadata từ tool.json
    $tjPath = Join-Path $td.FullName 'tool.json'
    $name = $id
    $category = 'tien-ich'
    $summary = ''
    $entryBat = ''
    if (Test-Path -LiteralPath $tjPath) {
        $tj = [IO.File]::ReadAllText($tjPath, [Text.Encoding]::UTF8) | ConvertFrom-Json
        if ($tj.name) { $name = [string]$tj.name }
        if ($tj.category) { $category = [string]$tj.category }
        if ($tj.summary) { $summary = [string]$tj.summary }
        $menuAct = @($tj.actions) | Where-Object { $_.file -and ([string]$_.file).EndsWith('.bat', [StringComparison]::OrdinalIgnoreCase) } | Select-Object -First 1
        if ($menuAct) { $entryBat = [string]$menuAct.file }
    }
    if (-not $entryBat) {
        $firstBat = $toolFiles | Where-Object { $_.EndsWith('.bat', [StringComparison]::OrdinalIgnoreCase) } | Select-Object -First 1
        if ($firstBat) { $entryBat = $firstBat.Substring($prefix.Length) }
    }

    $manifestTools += [ordered]@{
        id        = $id
        name      = $name
        category  = $category
        summary   = $summary
        zip       = $zipName
        sizeBytes = $size
        sha256    = $hash
        entryBat  = $entryBat
        fileCount = $toolFiles.Count
    }
    $checksumLines += "$hash  $zipName"
    Write-Host ("  [OK] {0,-24} {1,7:N1} KB  ({2} file)" -f $zipName, ($size / 1KB), $toolFiles.Count) -ForegroundColor Green
}

# 2. Đóng gói lõi TramTool-Core.zip (giao diện Trạm + toàn bộ 20 công cụ sạch, không .venv/model)
$coreEntries = foreach ($rel in $tracked) {
    @{
        FullPath  = Join-Path $RepoDir ($rel.Replace('/', '\'))
        EntryName = "TramTool/$rel"
    }
}
$coreZipName = 'TramTool-Core.zip'
$coreZipPath = Join-Path $OutDir $coreZipName
New-CleanZip -ZipPath $coreZipPath -Entries $coreEntries
$coreHash = Get-FileSha256 $coreZipPath
$coreSize = (Get-Item -LiteralPath $coreZipPath).Length
$checksumLines += "$coreHash  $coreZipName"
Write-Host ("  [OK] {0,-24} {1,7:N1} KB  ({2} file)" -f $coreZipName, ($coreSize / 1KB), $tracked.Count) -ForegroundColor Cyan

# 3. Ghi manifest.json & SHA256SUMS.txt
$manifest = [ordered]@{
    version     = $Version
    generatedAt = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
    repo        = 'NovWyatt/Tool_Win'
    core        = [ordered]@{
        zip       = $coreZipName
        sizeBytes = $coreSize
        sha256    = $coreHash
        entryBat  = 'TramTool.bat'
        fileCount = $tracked.Count
    }
    tools       = $manifestTools
}

$utf8NoBom = New-Object Text.UTF8Encoding($false)
[IO.File]::WriteAllText((Join-Path $OutDir 'manifest.json'), ($manifest | ConvertTo-Json -Depth 5), $utf8NoBom)
[IO.File]::WriteAllText((Join-Path $OutDir 'SHA256SUMS.txt'), (($checksumLines -join "`n") + "`n"), $utf8NoBom)

Write-Host ''
Write-Host ("Xong: {0} goi cong cu le + TramTool-Core.zip tai {1}" -f $manifestTools.Count, $OutDir) -ForegroundColor Green
