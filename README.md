<img src="app/assets/logo.png" alt="Luyện Gõ Phím" width="48" height="48" />

# Luyện Gõ Phím

Luyện gõ phím ngoại tuyến: đo WPM, độ chính xác, theo dõi tiến bộ cục bộ. Phát triển từ dự án mã nguồn mở giấy phép MIT.

Một sản phẩm của [TsuMIND](https://tsudev.com) (thương hiệu trò chơi: TsuGameLabs). <!-- TMNC-EXCEPTION: tên miền cũ còn phục vụ tới khi tsumind.com trả 200 (TM4/TM6) -->

- **Hạng sản phẩm**: C - ngoại tuyến (`AUTH_AND_ACCOUNT.md` mục 1): mở ra là chơi, không tài khoản, không máy chủ.
- **Thể loại**: Công cụ luyện tập
- **Trang giới thiệu**: https://game.tsumind.com/luyen-go-phim/ (`luyen-go-phim.tsumind.com` / `.tsudev.com` chuyển 301 về đây) <!-- TMNC-EXCEPTION: nêu tên miền cũ đang chuyển hướng 301 -->
- **Nền tảng**: Android (APK). Bản máy tính Tauri đã ngừng từ 26/12/2026; bản Windows sau này dựng từ cùng mã Flutter (ADR-0002 game-kit mục 3.1).
- **Repo**: `TsuGameLabs/tsumind-luyen-go-phim` (private) - danh mục chung ở `TsuGameLabs/tsumind-game-kit`.

## App Android (ADR-0002 game-kit: app cài đặt, Android trước)

App Flutter 3.50.3 trong `app/`, `applicationId` `com.tsumind.luyengophim`, không quyền mạng. Chạy với bàn phím ảo (Telex/VNI) và bàn phím rời.

```bash
cd app
flutter pub get
flutter analyze --fatal-infos && flutter test          # lõi chấm điểm + giao diện
flutter run                                            # máy thật / giả lập Android 7.0+ (bàn phím ảo hoặc rời)
```

| Phần | Nơi |
| --- | --- |
| Lõi chấm điểm Dart thuần | `app/lib/loi/phien_go.dart` - nhận cả văn bản ô nhập (hợp bộ gõ Telex/VNI), chấm theo từ đã chốt, WPM ròng, độ ổn định |
| Nội dung bài | `app/lib/loi/noi_dung_sinh.dart` - nguồn sự thật, sửa trực tiếp (chuyển nguyên văn từ bản web cũ) |
| Giao diện | `app/lib/giao_dien/` - màn gõ, chọn bài (5 loại x 4 mức x 3 thời lượng, chế độ dấu), tiến bộ (biểu đồ, 50 phiên) |
| Khung chung (chép từ game-kit, KHÔNG sửa) | `app/goi/tsumind_game_kit/` |
| CI | `.github/workflows/android.yml` - phân tích, test, APK tách ABI + AAB, kiểm quyền, tải ≤ 10 MiB |

## Cổng kiểm

Yêu cầu: Node >= 22, `gitleaks` (hook pre-commit bắt buộc), bash.

```bash
npm run prepare           # bật hook .githooks/pre-commit (một lần sau khi clone)
npm run kiem-tra          # cổng kiểm game: tham chiếu, nhận diện TsuMIND, gitleaks
npm run check-standards   # cổng kiểm quy ước TsuMIND
```

## Cấu trúc

```
app/                 app Android (Flutter)
brand/               ảnh gốc logo + mô tả (nguồn sinh tài sản thương hiệu ở game-kit)
packaging/cong-khai/ README của repo công khai tsumind-luyen-go-phim-releases
docs/                tài liệu riêng của repo
logs/                STATE.md, LOCKS.md, handover/ - phối hợp giữa các phiên
.standards/          bản sao CHỈ-ĐỌC bộ quy ước TsuMIND
tools/, .githooks/   công cụ + hook (đồng bộ từ tsumind-game-kit)
```

Bản chơi web (`client/`, `web/`) và bản máy tính Tauri (`desktop-web/`, `src-tauri/`, `desktop.yml`, `packaging/tools/phat-hanh.sh`)
đã gỡ, vẫn còn trong lịch sử git. Bản máy tính cuối cùng là `v26.12.2601`, vẫn tải được ở repo phát hành nhưng không còn cập nhật.

## Phát hành

APK ký ngoại tuyến (chỉ chủ dự án giữ khoá): `tsumind-game-kit/docs/PHAT_HANH.md`. Releases nằm ở repo CÔNG KHAI
`TsuGameLabs/tsumind-luyen-go-phim-releases` (thẻ `v1.x.y`), mã nguồn vẫn private. Phiên bản và CHANGELOG theo `.standards/docs/VERSIONING.md`.

Không còn bản web để deploy: `luyen-go-phim.tsumind.com` / `.tsudev.com` chuyển 301 sang `https://game.tsumind.com/luyen-go-phim/` <!-- TMNC-EXCEPTION: nêu tên miền cũ đang chuyển hướng 301 -->
(Single Redirect, ADR-0003 game-kit).

Bảo mật: `SECURITY.md`. Ghi công: `NOTICE.md`. Giấy phép: `LICENSE`.
