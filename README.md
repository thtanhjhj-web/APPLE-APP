# Zaka Optimize (iOS)

App companion tối ưu iPhone để chơi Free Fire mượt hơn — **không chạm vào Free Fire**, không inject, không hook, không đọc/ghi dữ liệu game. Vì vậy rủi ro ban = 0 (game không quan tâm máy bạn có app nào khác).

Viết bằng SwiftUI, chạy iOS 16 trở lên, test target: iPhone 15 Pro / iOS 26.4.1.

## App có gì

| Tab | Chức năng |
|---|---|
| **Máy** | Đọc `thermalState` (nhiệt), % pin, Low Power Mode, tần số quét màn hình, độ sáng, dung lượng trống, Background App Refresh → chấm điểm 0–100 và liệt kê đúng cái đang bóp FPS |
| **Ping** | Đo ping thật tới máy chủ Garena/Free Fire bằng bắt tay TCP, 12 lần → min / avg / max / jitter. Phân biệt rõ "lag do máy" hay "lag do mạng" |
| **Sens** | Bộ số sens gợi ý theo số ngón + súng chủ lực (General / Red Dot / 2x / 4x / AWM / Free Look), có slider tinh chỉnh |
| **Luyện** | Bài tập 10 phút/ngày chia 4 phase: khởi động tay → tap đầu → pre-aim → nghỉ. Có rung báo chuyển phase |
| **Checklist** | Danh sách setting iOS + trong FF + thiết bị, tick được, lưu trạng thái |

## Build ra IPA (không cần Mac)

Máy build của mình là Linux nên không biên dịch trực tiếp ra `.ipa` được. Cách chuẩn cộng đồng đang dùng: để GitHub Actions build hộ (runner macOS miễn phí cho repo public).

### 1. Tạo repo
- Vào github.com → **New repository** → đặt tên gì cũng được (vd `zaka-opt`) → Public (để dùng macOS runner miễn phí) → Create.
- Giải nén file zip này ra, rồi upload **toàn bộ nội dung bên trong** (thư mục `ZakaOptimize`, file `project.yml`, thư mục `.github`) lên repo. Kéo-thả trên web GitHub là nhanh nhất.

### 2. Bật workflow
- Vào tab **Actions** → nếu GitHub hỏi "I understand my workflows, go ahead" thì bấm đồng ý.
- Chọn workflow **Build unsigned IPA** → **Run workflow** → Run.
- Đợi khoảng **5–8 phút**. Xong sẽ có artifact tên `ZakaOptimize-unsigned-ipa`.

### 3. Tải IPA
- Bấm vào lần chạy vừa xong → kéo xuống mục **Artifacts** → tải `ZakaOptimize-unsigned-ipa` (file .zip).
- Giải nén ra được `ZakaOptimize-unsigned.ipa`.

### 4. Ký bằng eSign
- Mở **eSign** → tab **Files/文件** → import file `.ipa` vừa tải (hoặc share từ Files sang eSign).
- Bấm vào file `.ipa` → **Signature / 签名** → chọn certificate của bạn (.p12 + .mobileprovision) + nhập mật khẩu p12.
- Bấm **Sign** → xong bấm **Install**.
- Nếu cert free (7 ngày) thì hết hạn phải ký lại; cert trả phí thì dùng tới khi cert hết hạn.

### Nếu bạn có Mac
```bash
brew install xcodegen
cd zaka-opt-ios
xcodegen generate
open ZakaOptimize.xcodeproj
```
Chọn team ký của bạn rồi Run trực tiếp lên máy.

## Lưu ý

- App **không** làm tăng FPS của FF bằng cách can thiệp — điều đó chỉ có được bằng cách sửa setting + hạ nhiệt, và app này giúp bạn biết chính xác cái nào đang làm máy yếu.
- Đổi bundle id nếu muốn cài song song nhiều bản: sửa `PRODUCT_BUNDLE_IDENTIFIER` trong `project.yml`.
- eSign tải từ nguồn lạ có thể chứa mã độc — nên dùng bản từ nguồn bạn tin.
- Đây là app đo & hướng dẫn, không phải tool can thiệp game. Không có aim, không có mod, không có gì đụng vào tiến trình FF.
