<#
  Sửa lỗi máy in nhanh (Universal Safe — USB, Canon CAPT, TCP/IP, WSD, Shared LAN).
  Nâng cấp từ SualoiMayIn.bat:
    - Tự động chuyển StartType Print Spooler từ Disabled sang Automatic trước khi bật.
    - Kiểm tra và gỡ trạng thái Tạm dừng (Paused) và Ngoại tuyến (WorkOffline / Use Printer Offline).
    - Kiểm tra kết nối cổng TCP/IP (9100/631) và cảnh báo / tắt SNMP Status gây lỗi báo Offline ảo.
    - Xóa lệnh in kẹt theo từng máy in trước khi hỏi Hard Reset thư mục Spool\PRINTERS.
    - Gộp bản (Copy N) / (Bản sao N) về tên gốc an toàn với biến rollback tường minh và chỉ xóa bản cũ sau khi in thử thành công.
    - Sao lưu .reg và xác minh dung lượng > 0 trước khi reset khóa USB Monitor Port; hỗ trợ dừng/bật lại tiến trình Canon CAPT.
    - Hỗ trợ chế độ -Mode chan-doan (chỉ đọc), -Mode sua-tung-buoc (6 bước tương tác), -Mode in-thu, và -ChayThu (không đổi máy).
#>
[CmdletBinding()]
param(
    [ValidateSet('sua-tung-buoc', 'chan-doan', 'in-thu')]
    [string]$Mode = 'sua-tung-buoc',
    [string]$MayIn = '',
    [switch]$ChayThu,
    [string]$ThuMucLog = ''
)

$ErrorActionPreference = 'Continue'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }

# ============================================================
# HAM THUAN (DE KIEM THU DOC LAP)
# ============================================================

$script:VirtualPrinterPattern = 'Microsoft Print to PDF|Microsoft XPS Document Writer|Fax|OneNote|AnyDesk|Foxit|Adobe PDF|PDF-XChange|WPS PDF|CutePDF|Nitro PDF|Bullzip|Snagit'

function Test-VirtualPrinterName {
    param([string]$Name)
    if ([string]::IsNullOrWhiteSpace($Name)) { return $true }
    return ($Name -match $script:VirtualPrinterPattern)
}

function Get-BasePrinterName {
    param([string]$Name)
    if ([string]::IsNullOrWhiteSpace($Name)) { return '' }
    $clean = $Name -replace '\s*\((?:Copy|Bản sao|Ban sao)\s*\d+\)\s*$', ''
    $clean = $clean -replace '\s+(?:Copy|Bản sao|Ban sao)\s*\d+\s*$', ''
    return $clean.Trim()
}

function Get-PrinterConnectionType {
    param(
        [string]$PrinterName,
        [string]$PortName
    )
    if (-not [string]::IsNullOrWhiteSpace($PrinterName) -and $PrinterName.StartsWith('\\')) {
        return 'SharedLAN'
    }
    if (-not [string]::IsNullOrWhiteSpace($PortName)) {
        if ($PortName -match '^USB\d*') { return 'USB' }
        if ($PortName -match '^WSD') { return 'WSD' }
        if ($PortName -match '^(IP_|TCP|Standard TCP/IP|\d{1,3}(\.\d{1,3}){3})') { return 'TCPIP' }
    }
    return 'Local'
}

function Resolve-TcpIpHost {
    param(
        [string]$PortName,
        [string]$HostAddress = ''
    )
    if (-not [string]::IsNullOrWhiteSpace($HostAddress)) {
        return $HostAddress.Trim()
    }
    if ($PortName -match '(\d{1,3}(?:\.\d{1,3}){3})') {
        return $Matches[1]
    }
    return ''
}

function Test-TcpPortFast {
    param(
        [string]$ComputerName,
        [int]$Port,
        [int]$TimeoutMs = 1500
    )
    if ([string]::IsNullOrWhiteSpace($ComputerName)) { return $false }
    $client = $null
    try {
        $client = New-Object System.Net.Sockets.TcpClient
        $iar = $client.BeginConnect($ComputerName, $Port, $null, $null)
        if (-not $iar.AsyncWaitHandle.WaitOne($TimeoutMs, $false)) {
            return $false
        }
        $client.EndConnect($iar)
        return $true
    } catch {
        return $false
    } finally {
        if ($null -ne $client) {
            try { $client.Close() } catch { }
            try { $client.Dispose() } catch { }
        }
    }
}

function Test-IsAdmin {
    try {
        $id = [Security.Principal.WindowsIdentity]::GetCurrent()
        $p = New-Object Security.Principal.WindowsPrincipal($id)
        return $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch {
        return $false
    }
}

# Cho phep dot-source de chay unit test ma khong thuc thi luong chinh.
if ($MyInvocation.InvocationName -eq '.') { return }

# ============================================================
# KHOI TAO LOG VA HAM HO TRO HE THONG
# ============================================================

$toolRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
if ([string]::IsNullOrWhiteSpace($ThuMucLog)) {
    $ThuMucLog = Join-Path $toolRoot 'ket_qua'
}
try {
    if (-not (Test-Path -LiteralPath $ThuMucLog)) {
        New-Item -ItemType Directory -Path $ThuMucLog -Force | Out-Null
    }
} catch {
    $desktopPath = [Environment]::GetFolderPath('Desktop')
    if ([string]::IsNullOrWhiteSpace($desktopPath) -or -not (Test-Path -LiteralPath $desktopPath)) {
        $ThuMucLog = $env:TEMP
    } else {
        $ThuMucLog = $desktopPath
    }
}

$logFile = Join-Path $ThuMucLog ("SuaMayIn_{0}_{1}.txt" -f $env:COMPUTERNAME, (Get-Date -Format 'yyyyMMdd_HHmmss'))

function Write-Log {
    param(
        [string]$Message,
        [string]$Color = 'White'
    )
    $timestamp = Get-Date -Format 'HH:mm:ss'
    try {
        Add-Content -LiteralPath $logFile -Value "[$timestamp] $Message" -Encoding UTF8 -ErrorAction Stop
    } catch { }
    Write-Host $Message -ForegroundColor $Color
}

function Wait-SpoolerState {
    param(
        [ValidateSet('Running', 'Stopped')]
        [string]$State,
        [int]$TimeoutSeconds = 15
    )
    $timer = [Diagnostics.Stopwatch]::StartNew()
    do {
        $service = Get-Service -Name Spooler -ErrorAction SilentlyContinue
        if ($null -ne $service -and $service.Status.ToString() -eq $State) {
            return $true
        }
        Start-Sleep -Milliseconds 500
    } while ($timer.Elapsed.TotalSeconds -lt $TimeoutSeconds)
    return $false
}

function Start-SpoolerSafely {
    try {
        $service = Get-Service -Name Spooler -ErrorAction Stop
        $cimSvc = Get-CimInstance -ClassName Win32_Service -Filter "Name='Spooler'" -ErrorAction SilentlyContinue
        if ($null -ne $cimSvc -and $cimSvc.StartMode -eq 'Disabled') {
            Write-Log ' [PHAT HIEN] Print Spooler dang bi Disabled. Chuyen sang Automatic...' 'Yellow'
            if (-not $ChayThu) {
                Set-Service -Name Spooler -StartupType Automatic -ErrorAction Stop
            }
        }
        if ($service.Status -ne 'Running') {
            if ($ChayThu) {
                Write-Log ' [CHAY THU] Se khoi dong Print Spooler.' 'Cyan'
                return $true
            }
            Start-Service -Name Spooler -ErrorAction Stop
        }
        return (Wait-SpoolerState -State 'Running' -TimeoutSeconds 20)
    } catch {
        Write-Log " [LOI] Khong the khoi dong Spooler: $($_.Exception.Message)" 'Red'
        return $false
    }
}

$readOnly = ($Mode -eq 'chan-doan') -or $ChayThu.IsPresent
$isAdmin = Test-IsAdmin

Write-Log '============================================================' 'Cyan'
Write-Log '   SUA LOI MAY IN NHANH — UNIVERSAL SAFE (v1.9)             ' 'Cyan'
Write-Log '============================================================' 'Cyan'
Write-Log " Che do: $Mode$(if ($ChayThu) { ' (CHAY THU - khong doi may)' }) | Quyen Admin: $isAdmin" 'Gray'
Write-Log " Nhat ky thao tac: $logFile" 'Gray'
Write-Log ''

if (-not $readOnly -and -not $isAdmin) {
    Write-Log ' [CANH BAO] Chua co quyen Administrator. Mot so thao tac sua Spooler/Port/Registry co the bi tu choi.' 'Yellow'
    Write-Log ''
}

# ============================================================
# BUOC 1: NHAN DIEN VA CHON MAY IN
# ============================================================

Write-Log '[1/6] Quet danh sach may in vat ly...' 'Yellow'

$allPrinters = @(
    Get-Printer -ErrorAction SilentlyContinue |
    Where-Object { -not (Test-VirtualPrinterName -Name $_.Name) }
)

if ($allPrinters.Count -eq 0) {
    $usbPrinterPnp = @(
        Get-PnpDevice -ErrorAction SilentlyContinue |
        Where-Object {
            ($_.Class -eq 'Printer' -or $_.FriendlyName -like '*USB Printing Support*') -and
            $_.Status -ne 'Unknown'
        }
    )
    Write-Log ''
    if ($usbPrinterPnp.Count -gt 0) {
        Write-Log ' [NGHI NGO THIEU DRIVER] Phat hien thiet bi in USB/PnP nhung chua co may in cai trong Windows:' 'Red'
        foreach ($d in $usbPrinterPnp) {
            Write-Log "   - $($d.FriendlyName) [$($d.Status)] ($($d.InstanceId))" 'Gray'
        }
        Write-Log ' Huong xu ly: Cai lai driver chinh hang cua may in.' 'Cyan'
    } else {
        Write-Log ' [CHUA TIM THAY] Khong tim thay may in vat ly trong Windows.' 'Red'
        Write-Log ' Kiem tra nguon dien, cap USB/mang va driver.' 'Cyan'
    }
    exit 0
}

Write-Log ''
Write-Log ' Danh sach may in vat ly tim thay:' 'White'

$cimPrinters = @{}
foreach ($cp in @(Get-CimInstance -ClassName Win32_Printer -ErrorAction SilentlyContinue)) {
    $cimPrinters[$cp.Name] = $cp
}

for ($i = 0; $i -lt $allPrinters.Count; $i++) {
    $p = $allPrinters[$i]
    $connType = Get-PrinterConnectionType -PrinterName $p.Name -PortName $p.PortName
    $cp = $cimPrinters[$p.Name]
    $flags = @()
    if ($cp -and $cp.Default) { $flags += 'Mac dinh' }
    if ($cp -and $cp.WorkOffline) { $flags += 'WorkOffline' }
    if ($p.PrinterStatus -match 'Paused') { $flags += 'Paused' }
    $flagText = if ($flags.Count -gt 0) { ' (' + ($flags -join ', ') + ')' } else { '' }
    Write-Log ("   [{0}] {1} [{2}: {3}] - Trang thai: {4}{5}" -f ($i + 1), $p.Name, $connType, $p.PortName, $p.PrinterStatus, $flagText) 'Cyan'
}
Write-Log ''

# Che do chi chan doan va khong chi dinh may in: quet tom tat tat ca may in roi dung.
if ($Mode -eq 'chan-doan' -and [string]::IsNullOrWhiteSpace($MayIn)) {
    $spooler = Get-Service -Name Spooler -ErrorAction SilentlyContinue
    $cimSvc = Get-CimInstance -ClassName Win32_Service -Filter "Name='Spooler'" -ErrorAction SilentlyContinue
    $startMode = if ($cimSvc) { $cimSvc.StartMode } else { 'Unknown' }
    Write-Log (" Print Spooler: {0} (StartMode: {1})" -f $(if ($spooler) { $spooler.Status } else { 'Missing' }), $startMode) $(if ($spooler -and $spooler.Status -eq 'Running') { 'Green' } else { 'Red' })

    foreach ($p in $allPrinters) {
        $jobs = @(Get-PrintJob -PrinterName $p.Name -ErrorAction SilentlyContinue)
        $cp = $cimPrinters[$p.Name]
        $connType = Get-PrinterConnectionType -PrinterName $p.Name -PortName $p.PortName
        Write-Log (" --- {0} ({1} / {2}) ---" -f $p.Name, $connType, $p.PortName) 'Yellow'
        Write-Log ("   Trang thai: {0} | WorkOffline: {1} | Lenh cho: {2}" -f $p.PrinterStatus, $(if ($cp) { $cp.WorkOffline } else { '?' }), $jobs.Count) 'White'
        if ($connType -eq 'TCPIP') {
            $portObj = Get-PrinterPort -Name $p.PortName -ErrorAction SilentlyContinue
            $ip = Resolve-TcpIpHost -PortName $p.PortName -HostAddress $(if ($portObj) { $portObj.PrinterHostAddress } else { '' })
            if ($ip) {
                $t9100 = Test-TcpPortFast -ComputerName $ip -Port 9100 -TimeoutMs 1500
                $snmp = if ($portObj) { $portObj.SNMPEnabled } else { $null }
                Write-Log ("   TCP/IP {0}: cong 9100={1}, SNMPEnabled={2}" -f $ip, $t9100, $snmp) $(if ($snmp -eq $true -and $p.PrinterStatus -match 'Offline') { 'Red' } else { 'Gray' })
            }
        } elseif ($connType -eq 'SharedLAN') {
            $srv = ($p.Name.TrimStart('\') -split '\\')[0]
            $t445 = Test-TcpPortFast -ComputerName $srv -Port 445 -TimeoutMs 1500
            Write-Log ("   Shared LAN \\{0}: TCP 445={1}" -f $srv, $t445) $(if ($t445) { 'Green' } else { 'Red' })
        }
    }
    Write-Log ''
    Write-Log " HOAN TAT CHAN DOAN (khong thay doi he thong). Log: $logFile" 'Green'
    exit 0
}

# Chon may in muc tieu
$selectedPrinter = $null
if (-not [string]::IsNullOrWhiteSpace($MayIn)) {
    $selectedPrinter = $allPrinters | Where-Object { $_.Name -eq $MayIn -or $_.Name -like "*$MayIn*" } | Select-Object -First 1
    if ($null -eq $selectedPrinter) {
        Write-Log " [LOI] Khong tim thay may in khop voi [$MayIn]." 'Red'
        exit 1
    }
    Write-Log " Da chon theo tham so: $($selectedPrinter.Name)" 'Green'
} elseif ($allPrinters.Count -eq 1) {
    $selectedPrinter = $allPrinters[0]
    Write-Log " Tu dong chon may in duy nhat: $($selectedPrinter.Name)" 'Green'
} else {
    $pick = Read-Host " Nhap so thu tu may in (1 - $($allPrinters.Count))"
    $pickIdx = 0
    if ([int]::TryParse($pick, [ref]$pickIdx) -and $pickIdx -ge 1 -and $pickIdx -le $allPrinters.Count) {
        $selectedPrinter = $allPrinters[$pickIdx - 1]
        Write-Log " Da chon: $($selectedPrinter.Name)" 'Green'
    } else {
        Write-Log ' [HUY] Lua chon khong hop le.' 'Red'
        exit 0
    }
}

# Che do in trang thu nhanh
if ($Mode -eq 'in-thu') {
    if ($ChayThu) {
        Write-Log " [CHAY THU] Se gui lenh Print Test Page toi [$($selectedPrinter.Name)]." 'Cyan'
        exit 0
    }
    Write-Log " Dang gui lenh in trang thu nghiem toi [$($selectedPrinter.Name)]..." 'Yellow'
    rundll32.exe printui.dll,PrintUIEntry /k /n "$($selectedPrinter.Name)"
    Write-Log ' [DA GUI] Hay kiem tra ban in ra tu may in.' 'Green'
    exit 0
}

$connType = Get-PrinterConnectionType -PrinterName $selectedPrinter.Name -PortName $selectedPrinter.PortName
$isShared = ($connType -eq 'SharedLAN')
$isUsb = ($connType -eq 'USB')
$isTcpIp = ($connType -eq 'TCPIP')

Write-Log ''

# ============================================================
# BUOC 2: KIEM TRA KET NOI CUA MAY IN MUC TIEU
# ============================================================

Write-Log "[2/6] Kiem tra ket noi ($connType - $($selectedPrinter.PortName))..." 'Yellow'

if ($isUsb) {
    $cleanModel = Get-BasePrinterName -Name $selectedPrinter.Name
    $pnpDevices = @(Get-PnpDevice -ErrorAction SilentlyContinue)
    $matchedByName = @($pnpDevices | Where-Object { $_.FriendlyName -like "*$cleanModel*" -and $_.Status -eq 'OK' })
    $usbPrinterDevices = @(
        $pnpDevices | Where-Object {
            ($_.FriendlyName -like '*USB Printing Support*' -or ($_.Class -eq 'Printer' -and $_.InstanceId -like 'USB*')) -and
            $_.Status -eq 'OK'
        }
    )

    if ($matchedByName.Count -gt 0) {
        Write-Log " [DA XAC NHAN THEO TEN] Tim thay PnP khop voi [$cleanModel], Status OK." 'Green'
    } elseif ($usbPrinterDevices.Count -gt 0) {
        Write-Log ' [LUU Y] Co thiet bi USB Printing dang OK (chua khop chinh xac ten model).' 'Cyan'
    } else {
        Write-Log ' [CHUA NHAN DIEN USB] Khong tim thay thiet bi USB Printer dang OK.' 'Red'
        Write-Log ' Co the do tat nguon, long cap, loi cong USB hoac driver.' 'White'
        if (-not $readOnly) {
            $cont = Read-Host ' Ban co muon tiep tuc kiem tra phan mem? [Y/N]'
            if ($cont -notmatch '^[Yy]') { exit 0 }
        }
    }
} elseif ($isShared) {
    $serverName = ($selectedPrinter.Name.TrimStart('\') -split '\\')[0]
    Write-Log " Kiem tra SMB Port 445 toi may chu [$serverName]..." 'Gray'
    $smbOk = Test-TcpPortFast -ComputerName $serverName -Port 445 -TimeoutMs 2500

    if (-not $smbOk) {
        Write-Log ' [NGHI NGO LOI MANG] Khong ket noi duoc TCP 445.' 'Red'
        if (-not $readOnly) {
            $askNet = Read-Host ' Flush DNS, xoa ARP va khoi dong lai Workstation? Co the ngat file dang mo qua LAN [Y/N]'
            if ($askNet -match '^[Yy]') {
                try {
                    ipconfig /flushdns | Out-Null
                    arp -d * | Out-Null
                    Restart-Service -Name LanmanWorkstation -Force -ErrorAction Stop
                    Start-Sleep -Seconds 2
                    if (Test-TcpPortFast -ComputerName $serverName -Port 445 -TimeoutMs 2500) {
                        Write-Log ' [DA XAC NHAN] Ket noi TCP 445 da phuc hoi.' 'Green'
                    } else {
                        Write-Log ' [CHUA KHAC PHUC] TCP 445 van khong ket noi duoc (kiem tra tuong lua/mang LAN).' 'Red'
                    }
                } catch {
                    Write-Log " [LOI] $($_.Exception.Message)" 'Red'
                }
            }
        }
    } else {
        Write-Log ' [DA XAC NHAN] May chu phan hoi TCP 445.' 'Green'
    }
} elseif ($isTcpIp) {
    $portObj = Get-PrinterPort -Name $selectedPrinter.PortName -ErrorAction SilentlyContinue
    $ipHost = Resolve-TcpIpHost -PortName $selectedPrinter.PortName -HostAddress $(if ($portObj) { $portObj.PrinterHostAddress } else { '' })
    if ($ipHost) {
        Write-Log " Kiem tra may in mang tai [$ipHost] (cong 9100 / 631)..." 'Gray'
        $p9100 = Test-TcpPortFast -ComputerName $ipHost -Port 9100 -TimeoutMs 2000
        $p631 = Test-TcpPortFast -ComputerName $ipHost -Port 631 -TimeoutMs 2000
        if ($p9100 -or $p631) {
            Write-Log (" [DA XAC NHAN] May in phan hoi (9100={0}, 631={1})." -f $p9100, $p631) 'Green'
        } else {
            Write-Log " [CANH BAO] Khong ket noi duoc cong 9100 va 631 cua [$ipHost]. Kiem tra IP may in hoac day mang." 'Red'
        }

        if ($null -ne $portObj -and $portObj.SNMPEnabled -eq $true) {
            Write-Log " [LUU Y] Cong [$($selectedPrinter.PortName)] dang bat SNMP Status (hay gay bao Offline ao)." 'Yellow'
            if (-not $readOnly) {
                $askSnmp = Read-Host " Tat SNMP Status tren cong [$($selectedPrinter.PortName)] de chong bao Offline ao? [Y/N]"
                if ($askSnmp -match '^[Yy]') {
                    try {
                        $cimPort = Get-CimInstance -ClassName Win32_TCPIPPrinterPort -Filter ("Name='{0}'" -f ($selectedPrinter.PortName -replace "'", "''")) -ErrorAction Stop
                        if ($null -ne $cimPort) {
                            Set-CimInstance -InputObject $cimPort -Property @{ SNMPEnabled = $false } -ErrorAction Stop
                            Write-Log " [DA TAT] Da tat SNMP Status tren cong [$($selectedPrinter.PortName)]." 'Green'
                        }
                    } catch {
                        Write-Log " [LOI] Khong tat duoc SNMP Status: $($_.Exception.Message)" 'Red'
                    }
                }
            }
        }
    } else {
        Write-Log " [LUU Y] Khong doc duoc dia chi IP tu cong [$($selectedPrinter.PortName)]." 'Gray'
    }
} else {
    Write-Log " [DA XAC NHAN] May in su dung cong [$($selectedPrinter.PortName)] ($connType)." 'Green'
}

Write-Log ''

# ============================================================
# BUOC 3: PRINT SPOOLER, WORKOFFLINE/PAUSED VA HANG DOI IN
# ============================================================

Write-Log '[3/6] Kiem tra Print Spooler, trang thai Offline/Paused va Hang doi in...' 'Yellow'

$spooler = Get-Service -Name Spooler -ErrorAction SilentlyContinue
if ($null -eq $spooler -or $spooler.Status -ne 'Running') {
    Write-Log ' [PHAT HIEN LOI] Print Spooler dang dung.' 'Red'
    if (-not $readOnly) {
        if (Start-SpoolerSafely) {
            Write-Log ' [DA XAC NHAN] Print Spooler da chuyen sang Running.' 'Green'
        } else {
            Write-Log ' [LOI] Khong khoi dong duoc Print Spooler.' 'Red'
            exit 1
        }
    }
} else {
    Write-Log ' [DA XAC NHAN] Print Spooler dang Running.' 'Green'
}

# Kiem tra & go co WorkOffline / Paused
$cimTarget = Get-CimInstance -ClassName Win32_Printer -Filter ("Name='{0}'" -f ($selectedPrinter.Name -replace "'", "''")) -ErrorAction SilentlyContinue
if ($null -ne $cimTarget) {
    if ($cimTarget.WorkOffline -eq $true) {
        Write-Log " [PHAT HIEN] May in [$($selectedPrinter.Name)] dang bat che do 'Use Printer Offline'." 'Red'
        if (-not $readOnly) {
            $askOnline = Read-Host " Tat che do 'Use Printer Offline' cho [$($selectedPrinter.Name)]? [Y/N]"
            if ($askOnline -match '^[Yy]') {
                try {
                    Set-CimInstance -InputObject $cimTarget -Property @{ WorkOffline = $false } -ErrorAction Stop
                    Write-Log " [DA GO] Da tat WorkOffline cho [$($selectedPrinter.Name)]." 'Green'
                } catch {
                    Write-Log " [LOI] Khong tat duoc WorkOffline: $($_.Exception.Message)" 'Red'
                }
            }
        }
    }
    if ($selectedPrinter.PrinterStatus -match 'Paused' -or ($cimTarget.PrinterStatus -eq 1)) {
        Write-Log " [PHAT HIEN] May in [$($selectedPrinter.Name)] dang bi Tam dung (Paused)." 'Red'
        if (-not $readOnly) {
            $askResume = Read-Host " Cho may in [$($selectedPrinter.Name)] tiep tuc in (Resume)? [Y/N]"
            if ($askResume -match '^[Yy]') {
                try {
                    Invoke-CimMethod -InputObject $cimTarget -MethodName Resume -ErrorAction Stop | Out-Null
                    Write-Log " [DA GO] Da bo tam dung cho [$($selectedPrinter.Name)]." 'Green'
                } catch {
                    Write-Log " [LOI] Khong bo tam dung duoc: $($_.Exception.Message)" 'Red'
                }
            }
        }
    }
}

$targetJobs = @(Get-PrintJob -PrinterName $selectedPrinter.Name -ErrorAction SilentlyContinue)
if ($targetJobs.Count -gt 0) {
    Write-Log " [PHAT HIEN] Co $($targetJobs.Count) lenh trong hang doi [$($selectedPrinter.Name)]:" 'Red'
    foreach ($job in $targetJobs) {
        Write-Log "   - Job ID $($job.ID): $($job.DocumentName) [Trang thai: $($job.JobStatus)]" 'Gray'
    }
    if (-not $readOnly) {
        $askClearJob = Read-Host " Ban co muon XOA cac lenh in cua rieng [$($selectedPrinter.Name)] khong? [Y/N]"
        if ($askClearJob -match '^[Yy]') {
            try {
                $targetJobs | Remove-PrintJob -ErrorAction Stop
                Start-Sleep -Seconds 1
                $remainJobs = @(Get-PrintJob -PrinterName $selectedPrinter.Name -ErrorAction SilentlyContinue)
                if ($remainJobs.Count -eq 0) {
                    Write-Log " [DA XAC NHAN] Hang doi cua [$($selectedPrinter.Name)] da trong." 'Green'
                } else {
                    Write-Log " [CANH BAO] Con $($remainJobs.Count) lenh chua xoa duoc." 'Red'
                    $askHardReset = Read-Host ' Reset TOAN BO thu muc PRINTERS? Se huy lenh in cua TAT CA may in [Y/N]'
                    if ($askHardReset -match '^[Yy]') {
                        $spoolerStopped = $false
                        try {
                            Stop-Service -Name Spooler -Force -ErrorAction Stop
                            $spoolerStopped = $true
                            if (-not (Wait-SpoolerState -State 'Stopped' -TimeoutSeconds 15)) {
                                throw 'Print Spooler khong dung trong thoi gian cho.'
                            }
                            $spoolFolder = Join-Path $env:windir 'System32\spool\PRINTERS'
                            if (Test-Path -LiteralPath $spoolFolder) {
                                Remove-Item -Path (Join-Path $spoolFolder '*') -Force -ErrorAction Stop
                                Write-Log ' [DA DON] Da xoa cac file trong thu muc PRINTERS.' 'Green'
                            }
                        } catch {
                            Write-Log " [LOI RESET] $($_.Exception.Message)" 'Red'
                        } finally {
                            if ($spoolerStopped) {
                                if (Start-SpoolerSafely) {
                                    Write-Log ' [DA XAC NHAN] Print Spooler da duoc khoi dong lai.' 'Green'
                                } else {
                                    Write-Log ' [CANH BAO] Khong the xac nhan Spooler da khoi dong lai.' 'Red'
                                }
                            }
                        }
                    } else {
                        Write-Log ' [BO QUA] Khong reset toan bo Spooler.' 'Gray'
                    }
                }
            } catch {
                Write-Log " [LOI] Khong the xoa hang doi in: $($_.Exception.Message)" 'Red'
            }
        } else {
            Write-Log ' [BO QUA] Giu nguyen hang doi in theo yeu cau.' 'Gray'
        }
    }
} else {
    Write-Log " [DA XAC NHAN] Hang doi cua [$($selectedPrinter.Name)] dang trong." 'Green'
}

Write-Log ''

# ============================================================
# BUOC 4: XU LY BAN SAO COPY VA MAY IN MAC DINH
# ============================================================

Write-Log '[4/6] Kiem tra ban sao (Copy) va May in mac dinh...' 'Yellow'

$copyBackupName = $null
$copyMergePending = $false
$baseName = Get-BasePrinterName -Name $selectedPrinter.Name

if ($selectedPrinter.Name -ne $baseName) {
    $offlineMain = Get-Printer -Name $baseName -ErrorAction SilentlyContinue
    if ($null -ne $offlineMain -and $offlineMain.PrinterStatus -match 'Offline|Error') {
        Write-Log " [PHAT HIEN] Ban goc [$baseName] dang $($offlineMain.PrinterStatus)." 'Yellow'
        if (-not $readOnly) {
            $askMerge = Read-Host " Gop ban Copy [$($selectedPrinter.Name)] ve ten goc [$baseName]? [Y/N]"
            if ($askMerge -match '^[Yy]') {
                $originalCopyName = $selectedPrinter.Name
                $tempBackupName = "{0}_OLD_{1}" -f $baseName, (Get-Date -Format 'HHmmss')
                $oldRenamed = $false
                $copyRenamed = $false

                try {
                    Rename-Printer -Name $offlineMain.Name -NewName $tempBackupName -ErrorAction Stop
                    $oldRenamed = $true

                    if ($null -ne (Get-Printer -Name $baseName -ErrorAction SilentlyContinue)) {
                        throw "Ten [$baseName] van dang ton tai."
                    }

                    Rename-Printer -Name $originalCopyName -NewName $baseName -ErrorAction Stop
                    $copyRenamed = $true

                    $selectedPrinter = Get-Printer -Name $baseName -ErrorAction Stop
                    $copyBackupName = $tempBackupName
                    $copyMergePending = $true

                    Write-Log " [DA DOI TEN] [$originalCopyName] -> [$baseName]." 'Green'
                    Write-Log " [GIU BAN GOC] May in cu duoc giu lai voi ten [$tempBackupName], chi xoa sau khi in thu OK." 'Yellow'
                } catch {
                    Write-Log " [LOI GOP COPY] $($_.Exception.Message)" 'Red'
                    if ($copyRenamed) {
                        Rename-Printer -Name $baseName -NewName $originalCopyName -ErrorAction SilentlyContinue
                    }
                    if ($oldRenamed) {
                        Rename-Printer -Name $tempBackupName -NewName $baseName -ErrorAction SilentlyContinue
                        Write-Log ' [PHUC HOI] Da tra lai ten may in goc.' 'Yellow'
                    }
                }
            }
        }
    } elseif ($null -eq $offlineMain) {
        Write-Log " [LUU Y] Khong tim thay may in goc [$baseName]. Khong tu dong gop." 'Gray'
    } else {
        Write-Log " [BO QUA] May in goc [$baseName] dang o trang thai [$($offlineMain.PrinterStatus)]." 'Gray'
    }
}

$defaultPrinterObj = Get-CimInstance -ClassName Win32_Printer -ErrorAction SilentlyContinue |
    Where-Object { $_.Default -eq $true } | Select-Object -First 1
$currentDefault = if ($null -ne $defaultPrinterObj) { $defaultPrinterObj.Name } else { 'Khong co' }

if ($currentDefault -ne $selectedPrinter.Name) {
    Write-Log " May in mac dinh hien tai: [$currentDefault]." 'Gray'
    if (-not $readOnly) {
        $askDef = Read-Host " Dat [$($selectedPrinter.Name)] lam may in mac dinh? [Y/N]"
        if ($askDef -match '^[Yy]') {
            try {
                (New-Object -ComObject WScript.Network).SetDefaultPrinter($selectedPrinter.Name)
                $verifyDef = Get-CimInstance -ClassName Win32_Printer -ErrorAction SilentlyContinue |
                    Where-Object { $_.Default -eq $true } | Select-Object -First 1
                if ($null -ne $verifyDef -and $verifyDef.Name -eq $selectedPrinter.Name) {
                    Write-Log " [DA XAC NHAN] Da dat [$($selectedPrinter.Name)] lam may in mac dinh." 'Green'
                } else {
                    Write-Log ' [CANH BAO] Chua xac nhan duoc may in mac dinh.' 'Red'
                }
            } catch {
                Write-Log " [LOI] Khong the dat may in mac dinh: $($_.Exception.Message)" 'Red'
            }
        }
    }
} else {
    Write-Log " [DA XAC NHAN] [$($selectedPrinter.Name)] dang la may in mac dinh." 'Green'
}

Write-Log ''

# ============================================================
# BUOC 5: KIEM TRA VA RESET USB MONITOR PORT (CO SAO LUU .REG)
# ============================================================

Write-Log '[5/6] Kiem tra cau hinh Port USB Monitor...' 'Yellow'

$targetPort = $selectedPrinter.PortName
$usbMonitorBase = 'HKLM:\SYSTEM\CurrentControlSet\Control\Print\Monitors\USB Monitor\Ports'
$specificPortKey = Join-Path -Path $usbMonitorBase -ChildPath $targetPort

if ($isUsb) {
    Write-Log " May in dang gan vao cong: [$targetPort]" 'Gray'
    if (Test-Path -LiteralPath $specificPortKey) {
        $portProps = Get-ItemProperty -LiteralPath $specificPortKey -ErrorAction SilentlyContinue
        Write-Log " [DA XAC NHAN] Tim thay khoa [$targetPort] trong USB Monitor." 'Cyan'
        if ($null -ne $portProps.'Device Path') {
            Write-Log "   Device Path: $($portProps.'Device Path')" 'Gray'
        }

        if ($selectedPrinter.PrinterStatus -match 'Offline|Error' -or $selectedPrinter.Name -like '*Canon*') {
            Write-Log ' [KHUYEN CAO] Chi xoa khoa USB Port khi may in bao Offline/Error hoac kẹt cong Canon CAPT.' 'Yellow'
            if (-not $readOnly) {
                $askPort = Read-Host " Sao luu va xoa rieng khoa [$targetPort] de Windows nhan lai? [Y/N]"
                if ($askPort -match '^[Yy]') {
                    $backupFileName = "Backup_Port_{0}_{1}.reg" -f ($targetPort -replace '[^A-Za-z0-9_-]', '_'), (Get-Date -Format 'yyyyMMdd_HHmmss')
                    $backupPath = Join-Path -Path $ThuMucLog -ChildPath $backupFileName
                    $regSource = "HKLM\SYSTEM\CurrentControlSet\Control\Print\Monitors\USB Monitor\Ports\$targetPort"
                    $backupOK = $false

                    try {
                        & reg.exe export $regSource $backupPath /y | Out-Null
                        $regExitCode = $LASTEXITCODE
                        $backupItem = Get-Item -LiteralPath $backupPath -ErrorAction SilentlyContinue
                        if ($regExitCode -eq 0 -and $null -ne $backupItem -and $backupItem.Length -gt 0) {
                            $backupOK = $true
                            Write-Log " [DA SAO LUU] File Registry: $backupPath ($($backupItem.Length) bytes)" 'Green'
                        } else {
                            Write-Log ' [HUY AN TOAN] Sao luu Registry that bai. Khong xoa Port.' 'Red'
                        }
                    } catch {
                        Write-Log " [LOI SAO LUU] $($_.Exception.Message)" 'Red'
                    }

                    if ($backupOK) {
                        $confirmDelete = Read-Host " XAC NHAN LAN CUOI: Xoa khoa USB Port [$targetPort]? [Y/N]"
                        if ($confirmDelete -match '^[Yy]') {
                            $spoolerStopped = $false
                            try {
                                Get-Process -ErrorAction SilentlyContinue |
                                    Where-Object { $_.Name -match '^(CAP2WN|CAP3WN|CNAB4RPK|CPC10)$' } |
                                    Stop-Process -Force -ErrorAction SilentlyContinue

                                Stop-Service -Name Spooler -Force -ErrorAction Stop
                                $spoolerStopped = $true
                                if (-not (Wait-SpoolerState -State 'Stopped' -TimeoutSeconds 15)) {
                                    throw 'Khong dung duoc Print Spooler.'
                                }
                                Remove-Item -LiteralPath $specificPortKey -Recurse -Force -ErrorAction Stop
                                Write-Log " [DA XOA] Khoa Registry [$targetPort]." 'Green'
                            } catch {
                                Write-Log " [LOI PORT] $($_.Exception.Message)" 'Red'
                            } finally {
                                if ($spoolerStopped) {
                                    if (Start-SpoolerSafely) {
                                        Write-Log ' [DA XAC NHAN] Print Spooler da khoi dong lai.' 'Green'
                                    } else {
                                        Write-Log ' [CANH BAO] Khong xac nhan duoc Spooler da khoi dong lai.' 'Red'
                                    }
                                    # Khoi dong lai dich vu Canon CAPT neu dang dung
                                    Get-Service -ErrorAction SilentlyContinue |
                                        Where-Object { $_.Name -match '^CC3|^Canon.*CAPT' -and $_.Status -ne 'Running' } |
                                        ForEach-Object { Start-Service -Name $_.Name -ErrorAction SilentlyContinue }
                                }
                            }

                            if (-not (Test-Path -LiteralPath $specificPortKey)) {
                                Write-Log ''
                                Write-Log ' >>> THAO TAC CAN THIET DE NHAN CONG MOI <<<' 'Yellow'
                                Write-Log ' Tat cong tac nguon may in hoac rut cap USB -> doi 3 giay -> bat lai.' 'White'
                                Read-Host ' Sau khi may in khoi dong xong, nhan ENTER de quet lai thiet bi'
                                pnputil /scan-devices | Out-Null
                                Start-Sleep -Seconds 3
                            }
                        } else {
                            Write-Log ' [BO QUA] Khong xoa Port theo yeu cau.' 'Gray'
                        }
                    }
                } else {
                    Write-Log ' [BO QUA] Giu nguyen khoa Registry.' 'Gray'
                }
            }
        } else {
            Write-Log ' [BO QUA] May in khong co dau hieu can xu ly USB Port.' 'Gray'
        }
    } else {
        Write-Log " [LUU Y] Khong tim thay khoa [$targetPort] trong USB Monitor." 'Gray'
    }
} else {
    Write-Log " [BO QUA] Khong phai cong USB (giu nguyen [$targetPort])." 'Gray'
}

Write-Log ''

# ============================================================
# BUOC 6: TONG HOP KET QUA VA IN THU
# ============================================================

Write-Log '[6/6] Tong hop ket qua kiem tra...' 'Yellow'
$finalPrinter = Get-Printer -Name $selectedPrinter.Name -ErrorAction SilentlyContinue

Write-Log ''
Write-Log '============================================================' 'Cyan'
if ($null -ne $finalPrinter) {
    Write-Log " KET QUA: [$($finalPrinter.Name)] - Trang thai: [$($finalPrinter.PrinterStatus)]" 'Green'
} else {
    Write-Log " [CANH BAO] Khong truy van lai duoc [$($selectedPrinter.Name)]." 'Red'
}
Write-Log '============================================================' 'Cyan'
Write-Log ''

if ($null -ne $finalPrinter -and -not $readOnly) {
    $choice = Read-Host ' Ban co muon gui lenh in thu nghiem (Print Test Page) ngay bay gio? [Y/N]'
    if ($choice -match '^[Yy]') {
        Write-Log ' Dang gui lenh in trang thu nghiem...' 'Yellow'
        try {
            rundll32.exe printui.dll,PrintUIEntry /k /n "$($finalPrinter.Name)"
            Start-Sleep -Seconds 2
            $checkPrint = Read-Host ' Kiem tra ban in va xac nhan: [Y = Thanh cong / N = Van loi]'
            if ($checkPrint -match '^[Nn]') {
                Write-Log ' [GHI NHAN] Van con loi sau khi in thu.' 'Red'
                Write-Log '  1. Khoi dong lai may tinh de lam moi nhan USB.' 'White'
                Write-Log '  2. Thu chuyen cap USB sang cong USB khac hoac thay cap khac.' 'Cyan'
                Write-Log "  3. Neu can phuc hoi Registry, chay file Backup_Port_*.reg trong: $ThuMucLog" 'White'
                if ($copyMergePending) {
                    Write-Log "  4. May in goc van duoc giu lai voi ten [$copyBackupName]." 'Yellow'
                }
            } elseif ($checkPrint -match '^[Yy]') {
                Write-Log ' [GHI NHAN] In thu thanh cong.' 'Green'
                if ($copyMergePending) {
                    $askDeleteOld = Read-Host " Ban in thanh cong. Co xoa may in cu [$copyBackupName] khong? [Y/N]"
                    if ($askDeleteOld -match '^[Yy]') {
                        try {
                            Remove-Printer -Name $copyBackupName -ErrorAction Stop
                            Write-Log " [DA XOA] Da xoa may in cu [$copyBackupName]." 'Green'
                        } catch {
                            Write-Log " [LOI] Khong xoa duoc may in cu: $($_.Exception.Message)" 'Red'
                        }
                    } else {
                        Write-Log " [GIU LAI] May in cu duoc giu voi ten [$copyBackupName]." 'Gray'
                    }
                }
            }
        } catch {
            Write-Log " [LOI IN THU] $($_.Exception.Message)" 'Red'
        }
    }
}

Write-Log ''
Write-Log " HOAN TAT. Log: $logFile" 'Green'
