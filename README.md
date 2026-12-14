# Trạm Tool

Bộ công cụ Windows của Wyatt (chẩn đoán, sửa lỗi, tối ưu, văn phòng, chuyển đổi dữ liệu, cài lại máy) và một
**trạm** để tìm, chạy và theo dõi tất cả từ một chỗ.

![Giao diện trạm: trang công cụ Kiểm tra và sửa lỗi Wi-Fi](docs/screenshot.png)

## Tải nhanh từng công cụ lẻ (nhẹ vài chục KB, không cần tải cả bộ)

Tất cả **20 công cụ** đều chạy độc lập không phụ thuộc `hub\`. Mỗi lần phát hành, GitHub Actions tự đóng gói từng công cụ ra file `<mã>.zip` lẻ + gói lõi nhẹ `TramTool-Core.zip` (~1–2 MB) kèm `SHA256SUMS.txt` tại [Latest Release](https://github.com/NovWyatt/Tool_Win/releases/latest).

**Cách 1 — Chạy 1 dòng PowerShell (tự tải, kiểm tra SHA-256, gỡ chặn SmartScreen và mở ngay):**

```powershell
# Hiện menu chọn trong 20 công cụ (hoặc chọn 0 để tải TramTool-Core):
irm https://raw.githubusercontent.com/NovWyatt/Tool_Win/main/get.ps1 | iex

# Tải thẳng 1 công cụ cụ thể (ví dụ: sua-may-in, wifi-fix, may-in-lan, core):
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/NovWyatt/Tool_Win/main/get.ps1))) sua-may-in -Run
```

**Cách 2 — Bấm tải trực tiếp file `.zip` (giải nén rồi bấm file `.bat` bên trong):**

| Công cụ | Tải lẻ (`.zip`) | Ghi chú |
|---|---|---|
| **Trạm Tool Core** (giao diện web + đủ 20 công cụ sạch) | [TramTool-Core.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/TramTool-Core.zip) | ~1–2 MB, không kèm `.venv`/model |
| Sửa lỗi máy in nhanh (USB, Canon CAPT, TCP/IP, LAN) | [sua-may-in.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/sua-may-in.zip) | Mở `SUA_LOI_MAY_IN.bat` |
| Máy in mạng LAN và thư mục chia sẻ | [may-in-lan.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/may-in-lan.zip) | Mở `MAY_IN_LAN.bat` |
| Kiểm tra và sửa lỗi Wi-Fi | [wifi-fix.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/wifi-fix.zip) | Mở `KET_NOI_WIFI.bat` |
| Sửa lỗi Windows (DISM, SFC, mạng, Update) | [fix-win.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/fix-win.zip) | Mở `SUA_LOI_WINDOWS.bat` |
| CheckWinFix (chẩn đoán phần cứng, WHEA, sụp nguồn) | [checkwinfix.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/checkwinfix.zip) | Mở `ThuThapThongTin.bat` |
| Dọn ổ C an toàn | [don-o-c.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/don-o-c.zip) | Mở `DON_O_C.bat` |
| Tối ưu Windows | [toi-uu.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/toi-uu.zip) | Mở `TOI_UU.bat` |
| Gỡ sạch và cài Office theo mẫu | [office.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/office.zip) | Mở `OFFICE.bat` |
| MyExcel VietQR | [myexcelfix.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/myexcelfix.zip) | Mở `CheckMyExcel_VietQR.bat` |
| Giờ máy và chữ ký số (USB token) | [gio-chu-ky-so.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/gio-chu-ky-so.zip) | Mở `GIO_VA_CHU_KY_SO.bat` |
| Đồng bộ phiên Claude | [claude-dong-bo.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/claude-dong-bo.zip) | Mở `DONG_BO_CLAUDE.bat` |
| Gói tiếng Việt (bộ gõ, font VNI/TCVN3) | [tieng-viet.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/tieng-viet.zip) | Mở `TIENG_VIET.bat` |
| Bộ ứng dụng văn phòng (winget) | [bo-ung-dung.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/bo-ung-dung.zip) | Mở `BO_UNG_DUNG.bat` |
| File thẻ xe `.nt` (ITS Pro) | [the-xe-nt.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/the-xe-nt.zip) | Mở `THE_XE.bat` |
| Chuyển dữ liệu khi cài lại Windows | [new-windows.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/new-windows.zip) | Mở `1_XUAT_DU_LIEU.bat` |
| BitLocker và khoá khôi phục | [bitlocker.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/bitlocker.zip) | Mở `BITLOCKER.bat` |
| Đăng xuất GitHub trên máy | [github-logout.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/github-logout.zip) | Mở `logout-github-local.bat` |
| Bản vẽ DWG sang PDF (mã nguồn + cài đặt) | [dwg2pdf.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/dwg2pdf.zip) | Cần Python (tự cài `.venv`) |
| Khôi phục `.mdf` sang `.sql` (mã nguồn + cài đặt) | [mdf2sql.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/mdf2sql.zip) | Cần Python + ODBC/LocalDB |
| Ghi âm sang Word (mã nguồn + cài đặt) | [ghi-am-sang-word.zip](https://github.com/NovWyatt/Tool_Win/releases/latest/download/ghi-am-sang-word.zip) | Cần GPU NVIDIA, tự tải model khi cài |

## Bản portable (không cần cài)

Gửi cho máy khác file **`TramTool-Portable-<phiên bản>-<ngày>.zip`**: giải nén ở đâu cũng được (ổ D, USB), bấm đúp
**`TramTool.exe`**. Không cài Python, thư viện hay LibreDWG; không cần mạng.

- Trong gói có Python 3.12 (`runtime\python`, gói NuGet chính thức, kèm tkinter), `.venv` dựng sẵn của DWG sang PDF và
  Khôi phục .mdf, LibreDWG. Chuyển thư mục đi chỗ khác thì lần mở sau trạm tự trỏ lại `.venv`.
- Python của mọi công cụ chạy ở chế độ UTF-8 (`PYTHONUTF8=1`), nên chữ có dấu không hỏng khi chuyển qua lại giữa các
  chương trình.
- `TramTool.exe` chỉ chạy máy chủ của trạm với cửa sổ ẩn rồi thoát (máy chủ tự mở giao diện, tự tắt sau 10 phút
  không có giao diện). Mở không được thì nó báo lỗi và chỉ `TramTool.bat` để xem chi tiết.
- Lần đầu Windows có thể hiện *Windows protected your PC* (file chưa có chữ ký số): *More info → Run anyway*.
- **Bộ cài có sẵn** (`runtime\bo-cai`): bộ cài cho mọi nút *Cài* loại winget của các công cụ (ODBC Driver 18 kèm
  Visual C++ Redistributable mà nó cần) và SQL Server LocalDB. Nút *Cài* trong trạm thấy có gói thì cài từ đó, không cần
  mạng hay winget (trang công cụ ghi *Có sẵn bộ cài trong bản này*). Trạm kiểm lại mã SHA-256 trước khi chạy bộ cài.
- **Gói thêm**, giải nén chồng vào cùng thư mục `TramTool`:
  - `TramTool-UngDung-*.zip`: bộ cài các ứng dụng của *Bộ ứng dụng văn phòng* (Zalo, UniKey, 7-Zip, Foxit, Chrome...).
    Máy không có winget vẫn cài được; ứng dụng nào không có trong gói thì công cụ cài qua winget.
  - `TramTool-Office-*.zip`: bộ cài mẫu Office vào `tools\office\mau`, công cụ Office tự tìm thấy. Chỉ đóng mẫu không
    có khoá riêng (không khoá, hoặc khoá KMS chung GVLK); mẫu có khoá MAK hay bán lẻ thì chép tay. File cấu hình trong
    gói bỏ khoá và thẻ tự kích hoạt (`AUTOACTIVATE`, KMS): cài xong kích hoạt thủ công (nút *Kích hoạt Office*, hoặc
    trong Word: *Tệp > Tài khoản*).
  - `TramTool-GhiAm-*.zip`: thư viện và mô hình của Ghi âm sang Word (vài GB, quá giới hạn 2 GB của GitHub Releases nên
    chép bằng USB). Không có gói này thì nút *Cài* trong trạm tải một lần.
- **Bản đầy đủ chép bằng USB**: `hub\dev\DongGoi.ps1 -DayDu` dựng cả ba gói thêm; thư mục `dung\TramTool` lúc đó là bản
  đầy đủ, chép nguyên thư mục sang USB rồi máy dùng bấm `TramTool.exe`.
- Dựng gói trên máy phát triển: `powershell -ExecutionPolicy Bypass -File hub\dev\DongGoi.ps1` (mặc định ra
  `D:\Repo\TramTool-Portable`; `-KemUngDung`, `-KemOffice` (hoặc `-MauOffice <thư mục>`), `-KemGhiAm` làm từng gói
  thêm, `-ChayThu` chỉ in kế hoạch). Bộ cài tải bằng `winget download` (winget đối chiếu mã SHA-256), giữ trong
  `cache\bo-cai` để lần sau dùng lại; `-LamMoiBoCai` tải bản mới. Bộ cài không tải được thì bỏ qua và báo ở cuối. Gói
  chỉ lấy file git đang theo dõi nên không lẫn dữ liệu khách.

## Cài trên máy mới (bản lấy bằng git)

Chép cả thư mục `Tool_Win` sang máy (hoặc giải nén file .zip của GitHub), rồi bấm đúp **`CAI_DAT.bat`** một lần.

- Bộ cài kiểm tra từng công cụ cần gì (giống mục *Yêu cầu để chạy* trong trạm), in danh sách còn thiếu kèm cách cài,
  thời gian, có cần quyền Admin không; gõ `C` để cài tất cả hoặc `T` để chọn từng mục.
- Cài theo thứ tự: gói winget (Python 3.12, ODBC Driver 18; bản portable có bộ cài sẵn thì cài từ đó, không cần
  mạng), script cài của từng công cụ (`.venv`, LibreDWG, mô hình
  ghi âm khoảng 5 GB), script của trạm cần Admin (SQL Server LocalDB). Xong thì kiểm tra lại, tạo lối tắt **Trạm Tool**
  trên Desktop và mở trạm.
- Tự bỏ dấu "tải từ Internet" của file trong thư mục trạm (Windows hay chặn `.bat`, `.ps1` giải nén từ .zip tải về), tự
  lấy `tools\mdf2sql` khi thư mục này trống (bản .zip của GitHub không kèm submodule).
- Chạy lại bao nhiêu lần cũng được: thứ đã có thì bỏ qua. `CAI_DAT.bat -ChayThu` chỉ kiểm tra, không cài gì;
  `CAI_DAT.bat -TatCa` không hỏi.
- Công cụ vẫn là `.bat`, `.ps1` đọc được từng dòng, không đóng script vào `.exe` (kiểu ps2exe hay bị phần mềm diệt
  virus chặn). `TramTool.exe` của bản portable chỉ là trình mở nhỏ (mã nguồn `hub\dev\TramToolExe.cs`).

## Mở trạm

Bấm đúp **`TramTool.bat`**.

- Giao diện mở trong Brave dạng cửa sổ ứng dụng (không có Brave thì Edge, rồi Chrome). Đổi trong *Cài đặt*.
- Cửa sổ PowerShell thu nhỏ trên thanh tác vụ là máy chủ của trạm: đóng nó là tắt trạm. Trạm cũng tự tắt khi đã đóng
  hết cửa sổ giao diện quá 10 phút (đổi trong *Cài đặt*).
- Bấm `TramTool.bat` lần nữa khi trạm đang chạy thì chỉ mở lại giao diện, không chạy thêm máy chủ.
- *Cài đặt → Tạo lối tắt* để có biểu tượng **Trạm Tool** trên Desktop.
- Tuỳ chọn dòng lệnh: `TramTool.bat -Browser edge`, `TramTool.bat -NoBrowser`, `TramTool.bat -Port 47800`.

Trong trạm:

- **Tổng quan**: ô tìm lọc danh mục ngay khi gõ (`/` để vào ô, Enter mở công cụ đầu tiên, mũi tên để chọn); mục *Cần
  chú ý* (thiếu thư viện, ổ gần đầy, máy bật quá lâu, lần chạy báo lỗi, Secure Boot, Bảo vệ hệ thống đang tắt, winget
  hỏng), công cụ đã ghim (nút *Chạy* làm việc chính ghi dưới tên), việc dùng gần đây (*Chạy lại* với tham số cũ).
- Bấm một dòng công cụ để mở trang của nó: **việc chính** ở đầu trang, các việc khác xếp theo mức an toàn (*Chỉ xem,
  không đổi gì*, *Có thay đổi*, *Trả lại như cũ*, *Cài đặt môi trường chạy*; menu dòng lệnh gấp lại). Còn thiếu thư
  viện, phần mềm thì khung **Cần cài trước khi chạy** nằm ngay dưới tên, nút *Cài* cạnh từng thứ; cài xong trạm tự kiểm
  tra lại. Bấm *Chạy* khi còn thiếu thì trạm hỏi trước.
- **Ctrl+K**: tìm nhanh mọi thứ (công cụ, việc chạy được, trang, file kết quả). Gõ `>` để chỉ hiện việc chạy được,
  Ctrl+Enter để chạy ngay việc chính.
- Thanh **Đang chạy** ở cuối trang theo dõi cửa sổ công cụ mở từ trạm; **Lịch sử chạy** ghi kết quả (xong, báo lỗi kèm
  mã, đã đóng cửa sổ), thời gian chạy, điểm khôi phục đã tạo, các mục đã đổi so với trước khi chạy, và chạy lại với
  tham số cũ.
- **Máy này**: thông tin máy, Bảo vệ hệ thống (bật được ngay tại đây), winget (có nút *Sửa winget*).
- **Cài đặt** ở chân thanh bên: sáng hoặc tối, chế độ đơn giản (ẩn công cụ kỹ thuật; Tổng quan báo đang ẩn bao nhiêu
  công cụ và có nút *Hiện tất cả*), điểm khôi phục, trình duyệt, tự tắt, cập nhật.
- **Kết quả gần đây**: mở file, mở thư mục, chọn nhiều để xoá. Xoá là chuyển vào Thùng rác; bản sao lưu có cảnh báo
  phải đánh dấu đã đọc mới xoá được.

Trạm chỉ cần Windows 10/11 với Windows PowerShell 5.1 có sẵn. Mỗi công cụ có điều kiện riêng (Python, mô hình,
driver...): trạm kiểm tra khi mở trang công cụ và có nút **Cài** cho thứ còn thiếu.

## Công cụ

| Thư mục | Công cụ | Làm gì |
|---|---|---|
| `tools\checkwinfix` | CheckWinFix | Chẩn đoán máy chậm, ổ cứng sắp hỏng, lỗi WHEA, màn hình xanh, sụp nguồn; khoảng 60 cảnh báo tự động có mã, trạm gợi ý script chạy tiếp; tuỳ chọn kiểm tra sâu (DISM, chkdsk /scan, thay *Báo cáo sức khoẻ máy* cũ); xuất báo cáo gửi người hỗ trợ; cứu dữ liệu SQL Server. |
| `tools\fix-win` | Sửa lỗi Windows | DISM rồi SFC, đặt lại mạng, đặt lại tường lửa (có sao lưu), quét và sửa ổ đĩa, kiểm tra RAM, đặt lại Windows Update. |
| `tools\wifi-fix` | Kiểm tra và sửa lỗi Wi-Fi | `KET_NOI_WIFI.bat`: sửa lỗi "Can't connect to this network" khi vào mạng mới, xem vì sao Wi-Fi không kết nối (nhật ký 7 ngày), mở trang driver. Menu cũ: đặt lại IP, DNS, Winsock. |
| `tools\may-in-lan` | Máy in mạng LAN và thư mục chia sẻ | Chẩn đoán in, chia sẻ, SMB; sửa hàng đợi kẹt, máy in trùng, lỗi 0x0000011B, 0x00000709, 0x00000BCB; thêm máy in bằng IP, gắn ổ mạng; có hoàn tác. |
| `tools\sua-may-in` | Sửa lỗi máy in nhanh (USB, Canon CAPT, TCP/IP, LAN) | Hướng dẫn an toàn 6 bước: nhận diện thiết bị USB/PnP, kiểm tra TCP 9100/631 và tắt SNMP ảo, bật Spooler từ Disabled, gỡ Offline/Paused, xóa hàng đợi theo máy in, gộp bản Copy có hoàn tác, reset USB Port có sao lưu `.reg` và in trang thử. |
| `tools\don-o-c` | Dọn ổ C an toàn | Xem ổ C đầy vì đâu; dọn file tạm cũ, bộ nhớ đệm trình duyệt, file tải về của Windows Update, WinSxS. Xem trước rồi mới xoá, không đụng dữ liệu cá nhân, thùng rác. |
| `tools\toi-uu` | Tối ưu Windows | Một nút Kiểm tra xem cả dịch vụ nền (DiagTrack, Windows Insider, SysMain, Tối ưu ổ đĩa) lẫn đồng hồ hệ thống (Dynamic Tick, HPET trong BCD), trạm gợi ý nút sửa; tắt dịch vụ có lưu kiểu khởi động cũ để bật lại đúng, đồng hồ trả về mặc định được. |
| `tools\office` | Gỡ sạch và cài Office theo mẫu | Gỡ mọi bản Office (Click-to-Run, MSI, Microsoft Store, phần sót, khoá cũ), sao lưu mẫu Word, macro, chữ ký; cài theo bộ cài mẫu ODT của bạn, kiểm tra và kích hoạt. Khoá trong mẫu không bao giờ hiện ra. |
| `tools\myexcelfix` | MyExcel VietQR | Chẩn đoán và sửa add-in MyExcel không bật hoặc không tạo được VietQR; hoàn tác an toàn (giữ bản file Excel đã sửa tiếp), mã thoát và JSON kết quả. |
| `tools\gio-chu-ky-so` | Giờ máy và chữ ký số (USB token) | Ký số thuế, hoá đơn điện tử, BHXH báo lỗi: đo độ lệch giờ với máy chủ giờ, múi giờ, dịch vụ Smart Card, chứng thư ký số (hết hạn, chưa tới ngày hiệu lực vì giờ máy chậm, thiếu chứng thư gốc); sửa giờ, sửa dịch vụ đọc token, trả lại như cũ. Không hỏi PIN. |
| `tools\claude-dong-bo` | Đồng bộ phiên Claude giữa các tài khoản | Đổi tài khoản Claude là thanh bên tab Code trống: đưa các phiên của tài khoản khác trên máy (hoặc từ gói sao lưu mang sang từ máy khác) vào tài khoản đang đăng nhập để mở lại và làm tiếp; kèm tác vụ hẹn giờ, mẫu phiên, nhóm tự tạo trên thanh bên, trí nhớ dự án; bản mới hơn thắng, hoàn tác được. Gói sang máy khác cập nhật dần, nén hoặc mã hoá được; lối tắt *Mở Claude* trên màn hình đồng bộ rồi mới mở Claude. Không cần quyền Admin. |
| `tools\tieng-viet` | Gói tiếng Việt | Gõ sai dấu, số và ngày lệch trong Excel, tài liệu cũ hiện sai chữ: kiểm tra bộ gõ (hai bộ cùng chạy, khởi động trùng, bàn phím tiếng Việt của Windows bật cùng), font VNI, TCVN3, định dạng số và ngày, Excel dùng dấu riêng; đặt định dạng kiểu Việt Nam hoặc quốc tế cho tài khoản (trả lại được); chuyển bản sao `.docx`, `.xlsx` font VNI, TCVN3 sang Unicode (file gốc giữ nguyên). Không cần quyền Admin. |
| `tools\bo-ung-dung` | Bộ ứng dụng văn phòng (winget) | Máy mới cài lại Windows: chọn rồi cài một lượt Zalo, bộ gõ tiếng Việt, 7-Zip, đọc PDF, UltraViewer, Chrome... từ nguồn winget của Microsoft, bỏ qua ứng dụng đã có, đọc lại danh sách đã cài để chắc cài xong; xem ứng dụng nào đã cài, cập nhật cả bộ. Danh sách sửa được trong `DanhSach.json`. |
| `tools\dwg2pdf` | Bản vẽ DWG sang PDF | Chuyển .dwg sang PDF đen trắng, mỗi khung bản vẽ một trang, không cần AutoCAD. |
| `tools\ghi-am-sang-word` | Ghi âm sang Word | Nhận dạng giọng nói tiếng Việt offline trên card NVIDIA, xuất Word có mốc thời gian. |
| `tools\mdf2sql` | Khôi phục .mdf sang .sql | Đọc file SQL Server .mdf (kể cả tắt đột ngột, thiếu .ldf), xuất .sql cho SQL Server hoặc MySQL; nút kiểm tra máy đủ điều kiện (pyodbc, ODBC, SQL Server) và in cách sửa. Git submodule. |
| `tools\the-xe-nt` | File thẻ xe .nt | Chuyển danh sách Excel sang file .nt cho phần mềm giữ xe (ITS Pro), kèm file thử 1 thẻ; kiểm tra file .nt như phần mềm đọc, so từng thẻ với danh sách Excel; chuyển file .nt sang Excel kèm kết quả từng thẻ; sửa file của bên bán bị mất số 0 ở CardID. Không cần Excel. |
| `tools\new-windows` | Chuyển dữ liệu khi cài lại Windows | Sao lưu ra USB hoặc ổ chọn rồi khôi phục Wi-Fi, máy in, khoá BitLocker, driver mạng, dữ liệu Claude; tuỳ chọn mã hoá mật khẩu Wi-Fi và cấu hình Claude; không dùng bản sao lưu dở dang. |
| `tools\bitlocker` | BitLocker và khoá khôi phục | Kiểm tra ổ mã hoá, khoá khôi phục đã lưu ở đâu; lưu khoá ra file, USB; tạm dừng trước khi cập nhật BIOS; mở khoá, giải mã ổ dữ liệu; có hoàn tác. |
| `tools\github-logout` | Đăng xuất GitHub | Xoá thông tin đăng nhập GitHub mà Git lưu trong Windows. |

Mọi công cụ vẫn chạy được khi bấm đúp script trong thư mục của nó; trạm chỉ là nơi mở cho tiện.
Đánh giá, lỗi đã biết và lộ trình nâng cấp: [docs/PHAN-TICH-NANG-CAP.md](docs/PHAN-TICH-NANG-CAP.md)
(trong trạm: mục *Phân tích và nâng cấp*).

## Thêm công cụ

Thả thư mục công cụ vào `tools\`, bấm *Làm mới* trong trạm. Viết `tool.json` để đặt tên, nhóm, mức rủi ro, form tham số,
điều kiện cần cài: xem [docs/THEM-CONG-CU.md](docs/THEM-CONG-CU.md). Schema cho VS Code: `hub\schema\tool.schema.json`.

## Cấu trúc

```
TramTool.bat              mở trạm (bản portable có thêm TramTool.exe, runtime\python)
CAI_DAT.bat               cài một lần cho máy mới (hub\CaiDat.ps1)
hub\
  TramTool.ps1            máy chủ HTTP cục bộ và API
  lib\                    Catalog (đọc tool.json), Launcher (chạy công cụ), Checks (điều kiện, kết quả, thông tin máy),
                          AnToan (điểm khôi phục, ghi trạng thái trước khi chạy, kiểm tra winget)
  safety\                 script lan can chạy bằng quyền Admin: tạo điểm khôi phục, trả lại trạng thái, bật Bảo vệ hệ thống
  web\                    giao diện; thư viện ngoài nằm sẵn trong web\vendor\ (chạy không cần mạng)
  schema\                 tool.schema.json
  fixes\                  script cài đặt, sửa dùng chung (SQL Server LocalDB, winget...)
  dev\                    Normalize-Encoding.ps1, DongGoi.ps1 + TramToolExe.cs (bản portable), TaoMayAoThu.ps1
  data\                   lịch sử chạy, cài đặt, mã phiên, trạng thái trước khi chạy (máy nào giữ máy đó, không commit)
tools\<id>\               mỗi công cụ một thư mục, có tool.json
tests\                    bài thử giả lập: ChayTatCa.ps1 chạy hết, mỗi bộ một thư mục (xem tests\README.md)
docs\                     phân tích nâng cấp, hướng dẫn thêm công cụ
```

## An toàn

- Máy chủ chỉ nghe `127.0.0.1`. Mỗi lần mở trạm sinh một mã thông hành ngẫu nhiên; trang web khác trên máy không gọi
  được API vì không có mã và bị chặn theo Host/Origin.
- Trạm chỉ chạy các action khai báo trong `tool.json`, với file nằm trong thư mục công cụ. Giá trị người dùng nhập được
  kiểm tra kiểu và ký tự trước khi truyền vào script.
- Action thay đổi máy hiện hộp xác nhận liệt kê thay đổi; action cần Admin đi qua hộp thoại UAC của Windows.
- Trước action thay đổi máy bằng quyền Admin, trạm tạo điểm khôi phục hệ thống ngay trong cửa sổ công cụ (bỏ chọn được
  ở hộp xác nhận, tắt hẳn trong *Cài đặt*). Không tạo được thì hỏi chạy tiếp hay huỷ, không tự quyết.
- Trạm ghi kiểu khởi động dịch vụ và giá trị registry HKLM công cụ khai báo (`probes`) ngay trước khi chạy; trang
  *Lịch sử* so với hiện tại và trả lại được mục đã đổi (cửa sổ Admin ghi rõ từng mục).
- Trạm không tự cài gì: nút *Cài* mở cửa sổ cài đặt để người dùng thấy và đồng ý; trước đó trạm kiểm tra winget còn
  dùng được.
- Xoá kết quả chỉ nhận đúng file, thư mục đang được liệt kê là kết quả của công cụ, và chỉ chuyển vào Thùng rác.

## Dữ liệu khách

Không bao giờ commit báo cáo có tên máy khách, file ghi âm, bản vẽ, cơ sở dữ liệu, bản sao lưu (chứa mật khẩu Wi-Fi,
dữ liệu Claude). Kết quả để trong `ket_qua\` hoặc `du-lieu\` của từng công cụ; `.gitignore` đã chặn các thư mục đó và
các mẫu tên báo cáo. Thêm công cụ mới có mẫu tên kết quả mới thì bổ sung `.gitignore` trước khi commit.

## Phát triển

- Lấy cả submodule: `git clone --recurse-submodules`, hoặc `git submodule update --init` sau khi clone.
  Commit trong `tools\mdf2sql` phải push lên repo `mdf2sql` trước khi push repo này.
- Sau khi sửa `.ps1`/`.bat`: `powershell -ExecutionPolicy Bypass -File hub\dev\Normalize-Encoding.ps1` (`.ps1` UTF-8 có BOM,
  `.bat` không BOM, CRLF).
- Trước khi commit chạy bài thử: `tests\CHAY_KIEM_THU.bat` hoặc
  `powershell -ExecutionPolicy Bypass -File tests\ChayTatCa.ps1 [-Chi <bộ>]` (quyền thường, khoảng 6 phút cả lượt; lệnh đổi
  máy đều là hàm giả). Thêm, sửa công cụ thì thêm bài thử vào `tests\<id>\`; cách viết ở `tests\README.md`.
- Chạy máy chủ không mở trình duyệt: `TramTool.bat -NoBrowser`. Cổng và mã thông hành nằm trong `hub\data\runtime.json`;
  mở `http://127.0.0.1:<port>/#t=<token>`.
- Thử giao diện mà không đụng lịch sử, cài đặt thật: thêm `-DataDir <thư mục tạm>\data`, và `-ToolsDir <thư mục tạm>\tools`
  để dùng công cụ giả (một `tool.json` trỏ tới `.bat` chờ vài giây rồi thoát) khi thử nút Chạy, Xoá.
- Giao diện là ES module chạy thẳng, không cần build: `hub\web\app.js` (định tuyến), `hub\web\js\` (dữ liệu, hộp thoại,
  ô tìm nhanh, thanh Đang chạy), `hub\web\js\pages\` (mỗi trang một file), vẽ bằng lit-html trên phần tử HTML gốc.
  Màu, chữ, hình dạng nằm hết trong `hub\web\app.css` (biến màu cho sáng và tối, một màu nhấn xanh dầu, bo góc 8px).
  Chữ Be Vietnam Pro, JetBrains Mono và biểu tượng Phosphor nằm sẵn trong `hub\web\vendor\`, `hub\web\icons.svg`.
- Môi trường Python của công cụ cài bằng `CAI_DAT.ps1` trong thư mục công cụ (DWG sang PDF, Ghi âm sang Word),
  phiên bản khoá trong `requirements-lock.txt`.
