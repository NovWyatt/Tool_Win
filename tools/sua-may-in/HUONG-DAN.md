# Sửa lỗi máy in nhanh (USB, Canon CAPT, TCP/IP, LAN)

Công cụ chẩn đoán và sửa từng bước các lỗi máy in thường gặp trên Windows 10/11 (máy in cắm USB như Canon LBP2900/CAPT, máy in mạng TCP/IP, máy in chia sẻ LAN). Mọi thao tác thay đổi hệ thống đều hỏi xác nhận và ghi nhật ký trong `ket_qua\`.

## Dùng nhanh
- Tải `sua-may-in.zip`, giải nén rồi bấm đúp **`SUA_LOI_MAY_IN.bat`** (tự xin quyền Administrator).
- Hoặc chạy từ PowerShell:
  ```powershell
  .\SuaLoiMayIn.ps1 -Mode chan-doan          # chỉ đọc, không sửa gì
  .\SuaLoiMayIn.ps1 -Mode sua-tung-buoc      # hướng dẫn 6 bước đầy đủ
  .\SuaLoiMayIn.ps1 -Mode sua-tung-buoc -ChayThu
  .\SuaLoiMayIn.ps1 -Mode in-thu             # in trang thử
  ```

## 6 bước kiểm tra & xử lý
1. **Nhận diện máy in vật lý**: lọc bỏ máy in ảo (PDF, XPS, Fax, OneNote, AnyDesk, Foxit, Adobe, WPS...), phát hiện thiếu driver khi Windows thấy thiết bị USB/PnP nhưng chưa có máy in cài đặt.
2. **Kiểm tra kết nối theo đúng loại cổng**:
   - **USB**: đối chiếu thiết bị PnP (`Status = OK`) và `USB Printing Support`.
   - **TCP/IP**: kiểm tra cổng 9100/631 và phát hiện cờ **SNMP Status** gây báo *Offline* ảo để tắt có kiểm soát.
   - **Shared LAN**: kiểm tra TCP 445, hỗ trợ `flushdns`, `arp -d *` và khởi động lại `LanmanWorkstation`.
3. **Print Spooler, Offline/Paused & Hàng đợi**: tự chuyển Spooler từ `Disabled` sang `Automatic` trước khi bật; phát hiện & gỡ **Use Printer Offline (`WorkOffline`)** và **Paused**; xóa lệnh kẹt theo từng máy in trước khi hỏi Hard Reset `System32\spool\PRINTERS`.
4. **Gộp bản `(Copy N)` / `(Bản sao N)` & Máy in mặc định**: đổi tên bản gốc bị Offline sang `*_OLD_*` để giữ dự phòng, đổi bản Copy về tên gốc (tự rollback nếu lỗi), chỉ hỏi xóa bản `_OLD_` sau khi in thử thành công.
5. **Reset USB Monitor Port an toàn**: xuất file `Backup_Port_*.reg` vào `ket_qua\`, xác minh file > 0 byte, hỏi xác nhận lần cuối, dừng tiến trình Canon CAPT (`CAP2WN`, `CAP3WN`, `CNAB4RPK`, `CPC10`) và Spooler, xóa đúng 1 khóa cổng, bật lại Spooler + dịch vụ Canon CAPT rồi quét lại PnP (`pnputil /scan-devices`).
6. **Tổng hợp & In trang thử (Print Test Page)** qua `printui.dll` để xác nhận sửa xong.
