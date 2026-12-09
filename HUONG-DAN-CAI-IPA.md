# Hướng dẫn cài IPA lên iPhone (từ Windows)

Áp dụng cho file `SEBLite-unsigned.ipa` tải từ GitHub Actions.

## 0. Chuẩn bị

| Thứ cần | Ghi chú |
|---|---|
| iPhone / iPad | iOS 16 trở lên |
| Cáp USB | Lightning hoặc USB-C |
| Windows 10/11 | |
| iTunes bản từ **apple.com** | Không dùng bản Microsoft Store — thiếu driver |
| Sideloadly | Tải tại https://sideloadly.io |
| Apple ID | Miễn phí cũng được |

## 1. Cài driver và iTunes

1. Gỡ iTunes bản Microsoft Store nếu đã cài (để tránh xung đột driver).
2. Tải iTunes tại https://www.apple.com/itunes/download/win64 → cài đặt.
3. Cắm iPhone, mở iTunes, bấm **Trust** trên iPhone và **Continue** trên PC.
4. Xác nhận iTunes nhận được thiết bị (biểu tượng điện thoại góc trái).

## 2. Tải IPA

1. Vào repo GitHub → tab **Actions** → chọn lần chạy **Build unsigned IPA** mới nhất.
2. Kéo xuống mục **Artifacts** → tải `SEBLite-unsigned-ipa`.
3. Giải nén file zip vừa tải → được `SEBLite-unsigned.ipa`.

> Nếu trong file tải về không có đuôi `.ipa`, đổi tên `SEBLite-unsigned` thành
> `SEBLite-unsigned.ipa`.

## 3. Cài bằng Sideloadly

1. Mở **Sideloadly**.
2. Cắm iPhone, đợi Sideloadly hiện tên thiết bị ở ô **iDevice**.
3. Kéo `SEBLite-unsigned.ipa` vào ô **IPA** (hoặc bấm biểu tượng thư mục).
4. Nhập **Apple ID** vào ô **Apple account**.
5. Bấm **Start**.
6. Nhập mật khẩu Apple ID khi được hỏi.
   - Nếu bật xác thực 2 lớp: tạo **mật khẩu ứng dụng** tại
     https://account.apple.com → Sign-In and Security → App-Specific Passwords,
     rồi dùng mật khẩu đó thay cho mật khẩu chính.
7. Đợi đến khi Sideloadly báo **Done**.

## 4. Tin cậy chứng chỉ trên iPhone

1. Mở **Cài đặt → Cài đặt chung → VPN & Quản lý thiết bị**.
2. Trong mục **Ứng dụng của nhà phát triển**, chọn Apple ID của bạn.
3. Bấm **Tin cậy "..."** → **Tin cậy**.

## 5. Bật Developer Mode (iOS 16+)

Nếu mở app mà báo cần Developer Mode:

1. **Cài đặt → Quyền riêng tư & Bảo mật → Chế độ nhà phát triển**.
2. Bật **Chế độ nhà phát triển** → **Khởi động lại**.
3. Sau khi khởi động lại, bấm **Bật** và nhập mật khẩu máy.

Sau đó mở app **SEB Lite**.

## 6. Đưa tệp `.seb` vào iPhone

Chọn một cách:

- **AirDrop** từ Mac (nếu có).
- Gửi qua **iCloud Drive / Google Drive**, rồi mở bằng app Files.
- Gửi qua **Zalo/Telegram** trên iPhone → **Lưu vào Tệp**.

Trong app: bấm **Chọn tệp .seb** → chọn tệp → bài thi mở ra.

Để thử nhanh, dùng `samples/demo.seb` trong repo.

## 7. Khoá máy khi thi (Guided Access)

1. **Cài đặt → Trợ năng → Guided Access** → bật.
2. Đặt mật khẩu Guided Access.
3. Vào bài thi trong SEB Lite → **nhấn ba lần nút bên hông** (hoặc nút Home).
4. Bấm **Bắt đầu**.

Thoát: nhấn ba lần → nhập mật khẩu → **Kết thúc**.

## Lỗi thường gặp

| Lỗi | Cách xử lý |
|---|---|
| `Unable to install ...` | Kiểm tra cáp, driver iTunes, thử cổng USB khác |
| `iDevice not found` | Cài lại iTunes bản apple.com, tin cậy lại máy |
| `Invalid Apple ID or password` | Dùng mật khẩu ứng dụng (app-specific password) |
| `Maximum number of apps` | Đã đủ 3 app miễn phí — xoá bớt app đã cài |
| App mở rồi thoát ngay | Chưa tin cậy chứng chỉ, hoặc chưa bật Developer Mode |
| Hết hạn sau 7 ngày | Chạy lại Sideloadly để ký lại, hoặc dùng AltStore |

## Cài lại tự động mỗi 7 ngày (AltStore)

Nếu không muốn cắm cáp mỗi tuần:

1. Cài **AltServer** trên Windows (cùng máy với iTunes bản apple.com).
2. Cài **AltStore** lên iPhone qua AltServer.
3. Trong AltStore, thêm IPA và đăng nhập Apple ID.
4. Giữ PC và iPhone cùng Wi-Fi; AltStore tự ký lại khi hết hạn.

## Lưu ý

- IPA từ CI là **chưa ký** — bắt buộc phải qua Sideloadly/AltStore, không cài trực tiếp bằng AirDrop.
- Apple ID miễn phí: **7 ngày**, tối đa **3 app**.
- Tài khoản Apple Developer trả phí: **1 năm**, không giới hạn 3 app.
- Nếu chỉ cần dùng SEB cho kỳ thi thật, có thể cài **SEB chính thức** miễn phí trên App Store — ổn định và có đầy đủ tính năng hơn bản tự build này.
