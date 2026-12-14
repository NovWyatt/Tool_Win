# Bài thử độc lập cho tools\sua-may-in\SuaLoiMayIn.ps1 (không đụng máy in thật).
. "$PSScriptRoot\..\lib\KiemThu.ps1"
$ErrorActionPreference = 'Stop'

$toolDir = Join-Path $ToolsDir 'sua-may-in'
. (Join-Path $toolDir 'SuaLoiMayIn.ps1')

# 1. Lọc máy in ảo
Check (Test-VirtualPrinterName 'Microsoft Print to PDF') 'Lọc Microsoft Print to PDF'
Check (Test-VirtualPrinterName 'Send To OneNote 2016') 'Lọc Send To OneNote'
Check (Test-VirtualPrinterName 'WPS PDF') 'Lọc WPS PDF'
Check (-not (Test-VirtualPrinterName 'Canon LBP2900')) 'Giữ máy in Canon LBP2900'
Check (-not (Test-VirtualPrinterName '\\PC-KETOAN\HP LaserJet')) 'Giữ máy in Shared LAN'

# 2. Tách tên gốc từ bản Copy / Bản sao
Check ((Get-BasePrinterName 'Canon LBP2900 (Copy 1)') -eq 'Canon LBP2900') 'Gỡ hậu tố (Copy 1)'
Check ((Get-BasePrinterName 'Canon LBP2900 Copy 2') -eq 'Canon LBP2900') 'Gỡ hậu tố Copy 2'
Check ((Get-BasePrinterName 'HP LaserJet (Bản sao 3)') -eq 'HP LaserJet') 'Gỡ hậu tố (Bản sao 3)'
Check ((Get-BasePrinterName 'Epson L3110') -eq 'Epson L3110') 'Giữ nguyên tên máy in gốc'

# 3. Phân loại kết nối
Check ((Get-PrinterConnectionType '\\SRV\HP' 'LAN') -eq 'SharedLAN') 'Phân loại SharedLAN'
Check ((Get-PrinterConnectionType 'Canon LBP2900' 'USB001') -eq 'USB') 'Phân loại USB'
Check ((Get-PrinterConnectionType 'HP Office' 'IP_192.168.1.50') -eq 'TCPIP') 'Phân loại TCPIP (IP_)'
Check ((Get-PrinterConnectionType 'Brother' '192.168.1.88_1') -eq 'TCPIP') 'Phân loại TCPIP (raw IP)'
Check ((Get-PrinterConnectionType 'Canon MF' 'WSD-12345') -eq 'WSD') 'Phân loại WSD'
Check ((Get-PrinterConnectionType 'Local Printer' 'LPT1:') -eq 'Local') 'Phân loại Local'

# 4. Trích xuất địa chỉ IP từ cổng TCP/IP
Check ((Resolve-TcpIpHost 'IP_192.168.1.50' '') -eq '192.168.1.50') 'Trích IP từ IP_192.168.1.50'
Check ((Resolve-TcpIpHost '192.168.1.251_4' '') -eq '192.168.1.251') 'Trích IP từ 192.168.1.251_4'
Check ((Resolve-TcpIpHost 'CustomPort' '10.0.0.25') -eq '10.0.0.25') 'Ưu tiên HostAddress rõ ràng'
Check ((Resolve-TcpIpHost 'USB001' '') -eq '') 'Trả rỗng với cổng USB'

# 5. Hợp lệ tool.json
$tj = Get-Content -LiteralPath (Join-Path $toolDir 'tool.json') -Raw -Encoding UTF8 | ConvertFrom-Json
Check ($tj.id -eq 'sua-may-in') 'tool.json id = sua-may-in'
Check ($tj.category -eq 'sua-loi') 'tool.json category = sua-loi'
Check ($tj.actions.Count -ge 3) 'tool.json có tối thiểu 3 action'
Check ($tj.pack.include.Count -ge 3) 'tool.json có cấu hình pack'

Complete-Test
