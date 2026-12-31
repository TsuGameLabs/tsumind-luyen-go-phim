# AGENTS.md - tsumind-luyen-go-phim

> **ĐỌC FILE NÀY ĐẦU TIÊN trong mọi phiên làm việc mới.**

## Phần A - Quy ước chung của hệ sinh thái (KHÔNG SỬA Ở ĐÂY)

Toàn bộ quy ước chung nằm trong bản sao chỉ-đọc tại
[`.standards/AGENTS.md`](.standards/AGENTS.md). `MUST` đọc file đó trước.

Bản quy ước repo này đang dùng: xem [`.standards-version`](.standards-version).

| Cần gì | Đọc file nào |
| --- | --- |
| Điểm vào, nguyên tắc chung | `.standards/AGENTS.md` |
| Quy trình phiên, khóa file, bàn giao | `.standards/docs/AGENT_PROTOCOL.md` |
| Bảo mật bắt buộc | `.standards/docs/SECURITY_BASELINE.md` |
| Quy tắc `.gitignore` | `.standards/docs/GITIGNORE_POLICY.md` |
| Nhánh, commit, PR, phát hành | `.standards/docs/GIT_WORKFLOW.md` |
| Giao diện và token | `.standards/docs/DESIGN_SYSTEM.md` |
| Logo, favicon, icon ứng dụng | `.standards/docs/BRAND_ASSETS.md` |
| Trang chủ hệ sinh thái, siêu dữ liệu, chân trang | `.standards/docs/ECOSYSTEM_IDENTITY.md` |
| Cấu trúc thư mục | `.standards/docs/PROJECT_STRUCTURE.md` |
| Khả năng truy cập | `.standards/docs/ACCESSIBILITY.md` |
| Kiểm thử và chất lượng mã | `.standards/docs/TESTING_QUALITY.md` |
| Phiên bản và CHANGELOG | `.standards/docs/VERSIONING.md` |

`MUST NOT` sửa bất kỳ file nào trong `.standards/`. Cần đổi quy ước thì mở đề
xuất tại repo `tsumind-standards` theo `.standards/docs/SYNC.md` mục 1.

## Phần B - Riêng của repo này

### B.1. Repo này là gì

- **Loại**: app Android và Windows từ một mã Flutter (`app/`), phát triển song song, chung số phiên bản (ADR-0005 game-kit). Không còn bản chơi trên trình duyệt và bản Tauri
- **Stack**: Flutter 3.50.3 (Dart), lõi luật chơi Dart thuần `app/lib/loi/`
- **Hạng sản phẩm**: C - ngoại tuyến. **Mức phân loại dữ liệu cao nhất**: D0 (không dữ liệu cá nhân; điểm chỉ lưu trên máy)
- **Hình trạng thư mục**: A - ứng dụng đơn; trang giới thiệu ở `game.tsumind.com/luyen-go-phim/` (game-kit `trang/`)
- **Người liên hệ khi có sự cố**: chủ project TsuMIND

### B.2. Chạy trong 5 phút

```bash
cd app && flutter pub get && flutter analyze --fatal-infos && flutter test   # test chạy ở cả hai nền tảng; dựng exe cần Windows
npm run prepare && npm run kiem-tra && npm run check-standards
```

### B.3. Ranh giới sở hữu file

| Vùng | Chủ sở hữu |
| --- | --- |
| `app/` (trừ `app/goi/`), `packaging/cong-khai/`, `packaging/windows/`, `.github/workflows/android.yml`, `.github/workflows/windows.yml`, `docs/`, `logs/` | phiên làm việc của repo này |
| `app/goi/tsumind_game_kit/` | `TsuGameLabs/tsumind-game-kit` (`goi/`) - chỉ đồng bộ bằng `tools/dong-bo-goi-flutter.mjs` |
| `tools/serve.mjs`, `tools/kiem-tra.mjs`, `.githooks/`, `.github/workflows/standards.yml`, `.gitignore`, `.gitattributes`, `.editorconfig`, `SECURITY.md` | `TsuGameLabs/tsumind-game-kit` (khung/) - sửa ở đó rồi `dong-bo-khung --apply` |
| `.standards/`, `scripts/*-standards.sh`, `.standards-version` | `tsumind-org/tsumind-standards` - chỉ đồng bộ |

### B.4. Điểm lệch chuẩn đã biết

| Lệch ở đâu | Vì sao | Kế hoạch |
| --- | --- | --- |
| Repo ở org `TsuGameLabs`, không ở `tsumind-org` (`AGENTS.md` mục 4) | Chủ project chọn org riêng cho mảng game (chat 12/11/2026) | Giữ; ghi nhận ở `tsumind-game-kit/README.md` |

### B.5. Việc riêng của repo cần biết trước khi sửa

- Game ĐỘC LẬP: không gọi API của hệ thống khác, không dùng chung DB / phiên / build; nơi khác tích hợp bằng LIÊN KẾT.
- Không tải tài nguyên ngoài (CDN, phông web, analytics). Không thu dữ liệu cá nhân.
- Đồ hoạ, âm thanh, tên gọi phải là của riêng mình: không dùng tên, nhân vật, hình ảnh, âm nhạc của trò chơi
  thương mại khác (cơ chế chơi theo thể loại thì được).
- `client/`, `web/`, `desktop-web/`, `src-tauri/` đã gỡ (ADR-0002/0003 game-kit; Tauri ngừng 26/12/2026 vì cổng cài đặt
  `APP_INTEGRITY.md` 8.1) - còn trong lịch sử git. Bản Windows hiện tại dựng từ mã Flutter, cổng phiên bản ở gói khung game-kit.
- Khác nhau theo nền tảng thì rẽ nhánh bằng `laWindows` (gói khung), không tách tệp hay nhánh git. Test giao diện dùng `thu(...)`: mặc định
  chạy cả hai nền tảng. Mốc WPM có hai bảng (`wpmMayTinh`, `wpmDienThoai`).
- Máy Linux không dựng được exe: `windows.yml` dựng bộ cài, cài thử, cập nhật thử và gỡ thử ở mọi PR (`packaging/windows/kiem-bo-cai.ps1`).
- Tên phải khớp nhau, đổi một chỗ là đổi hết: exe `LuyenGoPhim.exe` (`app/windows/CMakeLists.txt`), `ProductName` trong `Runner.rc`
  (thư mục dữ liệu), mutex `TsuMIND.LuyenGoPhim` (`main.cpp` và tệp `.iss`), `AppId` trong `.iss` và `kiem-bo-cai.ps1`.
- Kích thước cửa sổ nhỏ nhất 640x520: `win32_window.cpp` và `cuaSoNhoNhat` trong `app/test/giao_dien_test.dart`.
- `app/lib/loi/noi_dung_sinh.dart` là nguồn sự thật của nội dung bài (chuyển nguyên văn từ bản web cũ): sửa trực tiếp.
- GitHub: trước `gh` / push chạy `gh api user -q .login` (tài khoản `gh` dùng chung giữa các phiên).
