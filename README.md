# SEB Lite — app iOS, xuất IPA

Một app iPhone/iPad tối giản, tự build thành **IPA không ký**, cài qua Sideloadly/AltStore.
Không cần máy Mac: GitHub Actions dùng runner macOS để build.

> Đây là bản cá nhân, **không phải SEB chính thức** và không có đầy đủ tính năng
> chống gian lận như SEB Windows/macOS.

## App làm được gì

- Đọc tệp cấu hình `.seb` (plist XML) và lấy `startURL`, `URLFilterEnable`, `URLFilterRules`.
- Mở bài thi bằng WKWebView, **chặn mọi URL ngoài danh sách cho phép**.
- Mở nhanh một URL thủ công (không lọc).
- Hướng dẫn bật Guided Access để khoá máy khi thi.
- Chạy trên iPhone/iPad, iOS 16 trở lên.

## Không làm được (giới hạn của iOS)

- Không tự khoá máy, không chặn chuyển app/chụp màn hình — cần **ASAM entitlement** do Apple cấp riêng, chỉ dành cho tổ chức được duyệt.
- Không chặn bàn phím, không phát hiện máy ảo, không quản lý app ngoài.
- Chưa hỗ trợ `.seb` nén gzip hoặc mã hoá mật khẩu.
- IPA không ký chỉ cài được sau khi được ký lại bằng Apple ID của bạn.

## Build IPA trên GitHub (không cần Mac)

1. Tạo repository mới trên GitHub (có thể để Private).
2. Upload toàn bộ thư mục `iphone-app/` vào repo (kéo-thả trên web cũng được).
3. Vào tab **Actions** → chọn **Build unsigned IPA** → **Run workflow**.
4. Đợi ~3–5 phút. Vào mục **Artifacts**, tải `SEBLite-unsigned-ipa`.
5. Giải nén được `SEBLite-unsigned.ipa`.

## Cài lên iPhone từ Windows

Chuẩn bị: cáp Lightning/USB-C, [iTunes](https://www.apple.com/itunes/) (bản Microsoft Store hoặc web), [Sideloadly](https://sideloadly.io/).

1. Cài iTunes và Sideloadly trên PC.
2. Cắm iPhone, bấm **Trust** trên máy.
3. Mở Sideloadly, kéo `SEBLite-unsigned.ipa` vào.
4. Nhập **Apple ID** của bạn (dùng Apple ID miễn phí cũng được).
5. Bấm **Start**. Khi được hỏi mật khẩu, nhập mật khẩu Apple ID (Sideloadly dùng để tạo chứng chỉ).
6. Trên iPhone: **Cài đặt > Cài đặt chung > VPN & Quản lý thiết bị** → tin cậy chứng chỉ của bạn.
7. Mở app.

### Lưu ý khi dùng Apple ID miễn phí

| | Miễn phí | Có trả phí ($99/năm) |
|---|---|---|
| Thời hạn chứng chỉ | **7 ngày** (phải ký lại) | 1 năm |
| Số app cùng lúc | 3 | 100 |
| ASAM / quyền đặc biệt | Không | Cần Apple duyệt thêm |
| Phát hành App Store | Không | Có |

Nếu muốn cài lâu dài, dùng **AltStore** (tự ký lại qua Wi-Fi mỗi 7 ngày) hoặc tài khoản Developer trả phí.

## Build trên Mac (nếu có)

```bash
brew install xcodegen
xcodegen generate
xcodebuild -project SEBLite.xcodeproj -scheme SEBLite \
  -configuration Release -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
```

## Cấu trúc

```
project.yml              # định nghĩa project cho XcodeGen
Sources/
  SEBLiteApp.swift       # entry point, nhận tệp mở từ Files
  ContentView.swift      # màn hình chính + trình duyệt
  ConfigStore.swift      # trạng thái cấu hình
  SEBConfig.swift        # parser .seb + bộ lọc URL
  WebView.swift          # WKWebView + chặn điều hướng
  DocumentPicker.swift   # chọn tệp .seb
samples/demo.seb         # cấu hình mẫu để thử
```

## Đổi Bundle ID / tên app

Sửa trong `project.yml`:

```yaml
PRODUCT_BUNDLE_IDENTIFIER: org.seblite.app
```

Bundle ID phải là duy nhất trên máy bạn. Nếu Sideloadly báo trùng, đổi thành
`com.tenban.seblite`.

## Thử cấu hình mẫu

Gửi `samples/demo.seb` vào iPhone (AirDrop hoặc iCloud Drive), mở bằng SEB Lite.
App sẽ mở `https://example.com`; mọi liên kết ra ngoài `example.com`/`example.org`
đều bị chặn.

## Bước tiếp theo (nếu muốn gần SEB thật hơn)

1. Hỗ trợ `.seb` nén gzip (dùng zlib) và mã hoá.
2. Đọc thêm `quitURL`, mật khẩu thoát, thời lượng kỳ thi.
3. Tích hợp ASAM khi có entitlement.
4. Ghép giao diện với mã nguồn `seb-mac` (xem `../seb-ios-port/`).
