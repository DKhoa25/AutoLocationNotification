============================================================
UpdateL AUTO-RUN - HƯỚNG DẪN CÀI ĐẶT & SỬ DỤNG
============================================================

1. TỔNG QUAN & YÊU CẦU
------------------------------------------------------------
- Mục tiêu: Tự động chạy UpdateL khi đăng nhập, gửi báo cáo
  máy qua Telegram và/hoặc Gmail, cảnh báo nếu Location tắt.
- Hệ điều hành: Windows 10/11 + Windows Location Service.
- Quyền: Administrator khi cài đặt.
- Mạng: Internet (Telegram + Gmail + IP geolocation fallback).
- Xác thực:
   + Telegram: Bot Token + Chat ID.
   + Gmail: App Password (16 ký tự), KHÔNG dùng mật khẩu
     Gmail thường.
- Kênh gửi: dùng Telegram, Gmail, hoặc cả hai. Để trống biến
  nào thì tắt kênh đó.

2. CẤU HÌNH TELEGRAM BOT (TÙY CHỌN)
------------------------------------------------------------
Bước 1: Tạo Bot
   - Telegram -> @BotFather -> /newbot
   - Đặt tên + username (kết thúc bằng "bot")
   - BotFather trả về token dạng:
        123456789:AAHxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
   -> Đây là TG_BOT_TOKEN (giữ nguyên cả chuỗi).

Bước 2: Lấy Chat ID
   Cách A (chat riêng):
     1. Mở chat với bot -> /start -> gửi "hello"
     2. Mở trình duyệt:
        https://api.telegram.org/bot<TOKEN>/getUpdates
     3. Tìm "chat":{"id":123456789, ...}
     -> 123456789 là TG_CHAT_ID.
   Cách B (group):
     1. Tạo group -> thêm bot -> gửi 1 tin nhắn
     2. Truy cập getUpdates như trên
     3. Chat ID group dạng -100xxxxxxxxxx
        (GIỮ NGUYÊN dấu trừ ở đầu).

Bước 3: Sửa 2 biến trong UpdateL.bat (giữ ngoặc kép):
   set "TG_BOT_TOKEN=123456789:AAHxxxxxxxxxxxxxxxxxxxx"
   set "TG_CHAT_ID=123456789"
   (hoặc -100xxxxxxxxxx nếu dùng group)

Bước 4: Test nhanh:
   powershell -Command "Invoke-RestMethod -Uri 'https://api.telegram.org/bot<TOKEN>/sendMessage?chat_id=<CHAT_ID>&text=Test'"
   -> Telegram nhận "Test" là đúng.

LƯU Ý:
   - Token/Chat ID nằm plain text trong UpdateL.bat.
   - Không chia sẻ token công khai.
   - Bot không gửi được: kiểm tra đã /start, Chat ID group
     có dấu trừ đúng, token không copy thiếu ký tự.
   - Thu hồi: @BotFather -> /revoke -> chọn bot -> tạo token
     mới -> cập nhật UpdateL.bat.

3. CẤU HÌNH GMAIL & CÀI ĐẶT
------------------------------------------------------------
Bước 1: Lấy App Password
   Google Account -> Security -> 2-Step Verification ->
   App passwords.

Bước 2: Sửa 3 biến trong UpdateL.bat (giữ ngoặc kép,
        lưu file UTF-8):
   set "GMAIL_USER=your_email@gmail.com"
   set "GMAIL_APP_PASSWORD=abcd efgh ijkl mnop"
   set "MAIL_TO=your_email@gmail.com"

Bước 3: Cài đặt
   - Đặt UpdateL.bat và Install_UpdateL.bat cùng thư mục.
   - Chuột phải Install_UpdateL.bat -> Run as administrator.
   - Kết quả: Tạo C:\ProgramData\Windows + Task UpdateL_AutoRun.

* Không dùng Gmail: để trống cả 3 biến -> script bỏ qua mail.
* Không dùng Telegram: để trống TG_BOT_TOKEN + TG_CHAT_ID.

4. KIỂM TRA SCHEDULED TASK
------------------------------------------------------------
Lệnh kiểm tra:
   schtasks /Query /TN "UpdateL_AutoRun" /V /F0 LIST

Thông số đúng:
   - Status: Ready
   - Task To Run: C:\ProgramData\Windows\UpdateL.bat
   - Run Level: Highest
   - Schedule Type: On logon

Chạy thử thủ công:
   schtasks /Run /TN "UpdateL_AutoRun"
-> Chờ 30-40 giây, xem Last Run Result:
   - 0x0 = thành công
   - 0x1 = có lỗi

5. BÁO CÁO & CẢNH BÁO LOCATION
------------------------------------------------------------
- Location ON: Báo cáo bình thường (có Windows Location
  Service, tọa độ, Google Maps).
- Location OFF: Subject email có [WARNING]; Telegram có
  icon cảnh báo + block WARNING; tọa độ chỉ dùng IP fallback
  (độ chính xác thấp).

Cách test:
   Settings -> Privacy & security -> Location -> Off
   -> chạy task -> kiểm tra email/Telegram cảnh báo.
   Bật Location lại -> chạy task -> xác nhận bình thường.

6. KIỂM TRA TỰ ĐỘNG KHI ĐĂNG NHẬP
------------------------------------------------------------
- Sign out Windows -> Sign in lại.
- Chờ ~1 phút -> kiểm tra email/Telegram.
- Task Scheduler -> History: Task Started -> Action Started
  -> Task Completed (0x0).

Nếu không có báo cáo:
   - Kiểm tra task có Enabled/On logon.
   - Chạy thủ công schtasks /Run để tách lỗi Task khỏi
     kênh gửi (Gmail/Telegram).

7. XỬ LÝ SỰ CỐ NHANH
------------------------------------------------------------
- Không có email:
   Kiểm tra Gmail App Password / 2FA / mạng / MAIL_TO.
- Không nhận được Telegram:
   + Kiểm tra đã /start bot chưa.
   + Chat ID group phải có dấu trừ (-100...).
   + Test token: https://api.telegram.org/bot<TOKEN>/getMe
     -> "ok":true là token đúng.
   + Test gửi: .../sendMessage?chat_id=<ID>&text=Test
- Task lỗi 0x1: Chạy trực tiếp UpdateL.bat để xem log.
- Task Disabled:
   schtasks /Change /TN "UpdateL_AutoRun" /ENABLE
- Location luôn OFF:
   sc query lfsvc  (nếu stopped thì sc start lfsvc)
- Không có tọa độ: Kiểm tra firewall/proxy/IP geolocation.
- Chạy debug trực tiếp:
   cd /d C:\ProgramData\Windows
   UpdateL.bat

8. DEBUG & GỠ CÀI ĐẶT
------------------------------------------------------------
Debug: Chạy UpdateL.bat trong C:\ProgramData\Windows, xem log:
   START -> Location -> WiFi -> Sending email
   -> Email sent successfully.

Kiểm tra Location Service:
   sc query lfsvc  (mong đợi STATE : 4 RUNNING)
   Nếu dừng: sc start lfsvc

Gỡ cài đặt: Chạy Uninstall_UpdateL.bat (Run as administrator)
   -> xóa task + tùy chọn xóa C:\ProgramData\Windows
   -> revoke Gmail App Password.
   -> revoke Telegram Bot Token (@BotFather -> /revoke).

Xác nhận gỡ:
   schtasks /Query /TN "UpdateL_AutoRun"  (không tìm thấy task)

9. BẢNG BIẾN CẦN CẤU HÌNH
------------------------------------------------------------
| Biến                | Bắt buộc | Lấy ở đâu              |
|---------------------|----------|------------------------|
| TG_BOT_TOKEN        | Tùy chọn | @BotFather -> /newbot  |
| TG_CHAT_ID          | Tùy chọn | getUpdates API         |
| GMAIL_USER          | Tùy chọn | Địa chỉ Gmail          |
| GMAIL_APP_PASSWORD  | Tùy chọn | Google App passwords   |
| MAIL_TO             | Tùy chọn | Email nhận báo cáo     |

* Chỉ cần cấu hình ít nhất 1 kênh (Telegram hoặc Gmail).
* Cả 2 đều trống: script vẫn chạy nhưng không gửi báo cáo.

10. CHECKLIST & BẢO MẬT
------------------------------------------------------------
[ ] UpdateL.bat đã cấu hình TG_BOT_TOKEN + TG_CHAT_ID
    (nếu dùng Telegram).
[ ] Đã test gửi Telegram bằng getUpdates/sendMessage.
[ ] UpdateL.bat đã cấu hình đúng Gmail App Password
    (nếu dùng Gmail).
[ ] Install_UpdateL.bat chạy bằng Administrator.
[ ] Task UpdateL_AutoRun = Ready / Highest / On logon.
[ ] Test Location ON và OFF đều cho đúng báo cáo.
[ ] Sign out/sign in -> task tự chạy.
[ ] Khi gỡ: xóa task + file + revoke App Password
    + revoke Bot Token.

LƯU Ý BẢO MẬT:
- App Password và Bot Token nằm dạng plain text trong
  UpdateL.bat.
- Chỉ cài trên máy thuộc quyền quản lý.
- Task chạy ẩn và quyền cao có thể bị AV/EDR cảnh báo.
- Khuyến nghị: Hạn chế quyền truy cập file cấu hình,
  thay App Password / revoke Bot Token khi máy không còn
  được sử dụng.
- Không commit UpdateL.bat lên Git/public repo khi chưa
  xóa secrets.

============================================================
