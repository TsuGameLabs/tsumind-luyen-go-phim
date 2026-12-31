<img src="app/assets/logo.png" alt="Luyện Gõ Phím" width="48" height="48" />

# Luyện Gõ Phím

Luyện gõ phím ngoại tuyến: đo WPM, độ chính xác, theo dõi tiến bộ cục bộ. Phát triển từ dự án mã nguồn mở giấy phép MIT.

Một sản phẩm của [TsuMIND](https://tsudev.com) (thương hiệu trò chơi: TsuGameLabs). <!-- TMNC-EXCEPTION: tên miền cũ còn phục vụ tới khi tsumind.com trả 200 (TM4/TM6) -->

- **Hạng sản phẩm**: C - ngoại tuyến (`AUTH_AND_ACCOUNT.md` mục 1): mở ra là chơi, không tài khoản, không máy chủ.
- **Thể loại**: Công cụ luyện tập
- **Trang giới thiệu**: https://game.tsumind.com/luyen-go-phim/ (`luyen-go-phim.tsumind.com` / `.tsudev.com` chuyển 301 về đây) <!-- TMNC-EXCEPTION: nêu tên miền cũ đang chuyển hướng 301 -->
- **Nền tảng**: Android 7.0 trở lên; Windows 10 và 11, 64-bit. Hai bản phát triển song song, chung số phiên bản (ADR-0005 game-kit).
- **Repo**: `TsuGameLabs/tsumind-luyen-go-phim` - danh mục chung ở `TsuGameLabs/tsumind-game-kit`.

## App

App Flutter 3.50.3 trong `app/`, một mã nguồn cho cả hai nền tảng. App chỉ nối mạng để kiểm bản mới và tải tệp cài đặt.

- **Android** (`com.tsumind.luyengophim`): bàn phím ảo (Gboard, Laban Key…) và bàn phím rời, Telex/VNI.
- **Windows**: Unikey, EVKey và bộ gõ có sẵn (Telex/VNI). Dùng được hoàn toàn bằng bàn phím: Enter bắt đầu, F5 hoặc Ctrl+R ra bài mới, Esc
  tạm dừng hoặc quay lại.
- Mốc WPM để đạt sao khác nhau: máy tính 20, 30, 40, 55; điện thoại 15, 20, 25, 30.

```bash
cd app
flutter pub get
flutter analyze --fatal-infos && flutter test          # lõi chấm điểm + giao diện
flutter run                                            # máy thật hoặc giả lập Android 7.0+
flutter run -d windows                                 # chỉ trên máy Windows có Visual Studio 2022 (C++)
```

| Phần | Nơi |
| --- | --- |
| Lõi chấm điểm Dart thuần | `app/lib/loi/phien_go.dart` - nhận cả văn bản ô nhập (hợp bộ gõ Telex/VNI), chấm theo từ đã chốt, WPM ròng, độ ổn định |
| Nội dung bài | `app/lib/loi/noi_dung_sinh.dart` - nguồn sự thật, sửa trực tiếp (chuyển nguyên văn từ bản web cũ) |
| Giao diện | `app/lib/giao_dien/` - màn gõ, chọn bài (5 loại x 4 mức x 3 thời lượng, chế độ dấu), tiến bộ (biểu đồ, 50 phiên) |
| Khung chung (chép từ game-kit, KHÔNG sửa) | `app/goi/tsumind_game_kit/` |
| Vỏ Android | `app/android/` |
| Vỏ Windows | `app/windows/` - một cửa sổ, nhỏ nhất 640x520, chạy bằng quyền người dùng |
| Bộ cài | `packaging/windows/` - Inno Setup theo người dùng, script kiểm cài, cập nhật, gỡ |
| CI Android | `.github/workflows/android.yml` - phân tích, test, APK tách ABI + AAB, kiểm quyền, tải ≤ 10 MiB |
| CI Windows | `.github/workflows/windows.yml` - phân tích, test, dựng bộ cài (≤ 25 MiB), cài thử trên Windows |

| Trên máy Windows của người dùng | Nơi |
| --- | --- |
| Chương trình | `%LOCALAPPDATA%\Programs\TsuMIND\LuyenGoPhim` |
| Tiến độ và cài đặt (gỡ app vẫn giữ) | `%APPDATA%\TsuMIND\LuyenGoPhim` |
| Bộ cài tải về khi cập nhật | `%LOCALAPPDATA%\TsuMIND\LuyenGoPhim\Cache` |

## Cổng kiểm

Yêu cầu: Node >= 22, `gitleaks` (hook pre-commit bắt buộc), bash.

```bash
npm run prepare           # bật hook .githooks/pre-commit (một lần sau khi clone)
npm run kiem-tra          # cổng kiểm game: tham chiếu, nhận diện TsuMIND, gitleaks
npm run check-standards   # cổng kiểm quy ước TsuMIND
```

## Cấu trúc

```
app/                 app Android và Windows (Flutter)
brand/               ảnh gốc logo + mô tả (nguồn sinh tài sản thương hiệu ở game-kit)
packaging/windows/   bộ cài Inno Setup + script kiểm
packaging/cong-khai/ README của repo công khai tsumind-luyen-go-phim-releases
docs/                tài liệu riêng của repo
logs/                STATE.md, LOCKS.md, handover/ - phối hợp giữa các phiên
.standards/          bản sao CHỈ-ĐỌC bộ quy ước TsuMIND
tools/, .githooks/   công cụ + hook (đồng bộ từ tsumind-game-kit)
```

Bản chơi web và bản máy tính Tauri (cuối cùng `v26.12.2601`) đã gỡ khỏi mã nguồn, vẫn còn trong lịch sử git và ở repo phát hành nhưng
không còn cập nhật.

## Phát hành

Mỗi phiên bản là một bản phát hành chứa cả APK và bộ cài Windows (`tsumind-game-kit/docs/PHAT_HANH.md`). APK và mô tả gói cập nhật do chủ
dự án ký ngoại tuyến. Bộ cài Windows chưa có chữ ký Authenticode. Releases nằm ở repo CÔNG KHAI
`TsuGameLabs/tsumind-luyen-go-phim-releases` (thẻ `v1.x.y`). Phiên bản và CHANGELOG theo `.standards/docs/VERSIONING.md`.

Không còn bản web để deploy: `luyen-go-phim.tsumind.com` / `.tsudev.com` chuyển 301 sang `https://game.tsumind.com/luyen-go-phim/` <!-- TMNC-EXCEPTION: nêu tên miền cũ đang chuyển hướng 301 -->
(Single Redirect, ADR-0003 game-kit).

Bảo mật: `SECURITY.md`. Ghi công: `NOTICE.md`. Giấy phép: `LICENSE`.
