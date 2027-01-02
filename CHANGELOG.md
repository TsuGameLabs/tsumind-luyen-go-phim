# Nhật ký thay đổi

Định dạng theo `.standards/docs/VERSIONING.md` mục 3.

## [Chưa phát hành]

## [1.3.1] - 02/01/2027

### Sửa

- Hình không còn khựng mỗi khi phát tiếng (Android; bản Windows không đổi).
- Gõ mượt hơn: mỗi phím chỉ vẽ lại phần màn hình thay đổi.
- Bộ cài Windows dùng logo của game và bớt một màn xác nhận.

## [1.3.0] - 02/01/2027

### Thêm
- Dải đèn dưới hàng phím: càng gõ đúng liên tiếp dải càng dài và sáng, đủ 30 phím thì sáng trọn; gõ sai thì tắt.
- Phím vừa gõ đúng loé viền vàng rồi tắt dần.

### Đổi
- Mục Quyền riêng tư ở màn Giới thiệu chỉ nói nơi lưu tiến độ và các kết nối mạng.
- Mặt phím có độ cong, hứng sáng ở mép trên như phím cơ thật.
- Bật giảm chuyển động thì đèn đổi ngay, không loé.

## [1.2.2] - 01/01/2027

### Đổi
- Có bản mới khi đang gõ thì màn "Cần cập nhật ứng dụng" chờ tới hết bài (tối đa 10 phút), không làm mất bài và kết quả.
- Kết quả luôn được ghi xuống máy trước khi màn này hiện.

## [1.2.1] - 01/01/2027

### Sửa
- Android: gõ được dấu tiếng Việt (Telex, VNI) trong ô gõ. Từ bản 1.0.0 ô này bị hệ thống coi là ô mật khẩu nên Laban Key, Gboard và
  bàn phím Samsung tắt bộ gõ tiếng Việt.
- Bộ gõ gửi chữ dạng Unicode tổ hợp không còn làm lệch vị trí chấm.

## [1.2.0] - không đăng (thay bằng 1.2.1)

Từ bản này Luyện Gõ Phím có bản Windows 10 và 11, 64-bit, phát triển song song với bản Android, chung số phiên bản (ADR-0005 của
`tsumind-game-kit`).

### Thêm
- Bộ cài Windows theo người dùng, không cần quyền quản trị, có lối tắt trong Start Menu. Gỡ app vẫn giữ tiến độ.
- Tự cập nhật trên Windows: tải, kiểm chữ ký và SHA-256, cài im lặng rồi mở lại; có nút Huỷ khi đang tải.
- Dùng trọn bằng bàn phím: Enter bắt đầu, F5 hoặc Ctrl+R ra bài mới, Esc tạm dừng hoặc quay lại; nút đang chọn có viền rõ.
- Nút "Bài mới" trên thanh của màn gõ.
- Mục "Phím tắt trên bàn phím rời" trong hướng dẫn.

### Đổi
- Bố cục cho cửa sổ máy tính: chữ bài gõ lớn hơn, nội dung gọn giữa cửa sổ rộng, cửa sổ nhỏ nhất 640x520.
- Mốc WPM để đạt sao trên máy tính: 20, 30, 40, 55 cho bốn mức. Điện thoại giữ 15, 20, 25, 30.
- Trên Windows, mở app lần hai thì cửa sổ đang mở hiện lên trước, không ra cửa sổ thứ hai.

### Sửa
- Sau khi tạm dừng rồi tiếp tục, gõ nối ngay vào phần đã gõ, không phải bấm chuột vào ô nhập.

## [1.1.1] - 31/12/2026

### Thêm
- Cổng cập nhật: có bản mới thì app tải, kiểm chữ ký rồi cài (gói chung `tsumind_game_kit`).

## [1.1.0] - không phát hành, gộp vào 1.1.1

### Thêm
- Thống kê tỉ lệ gõ đúng của từng phím, xem trên bản đồ phím ở mục Tiến bộ; loại bài mới "Phím hay sai" ra các từ có phím đó.
- Nội dung nhiều hơn hẳn: 56 câu, 14 đoạn văn, hơn 250 từ và thêm mẫu mã; mỗi lần ra bài một thứ tự khác, không lặp câu trước khi dùng hết.
- Bộ âm thanh riêng tự tổng hợp cho chạm, đúng, sai, thắng thay tiếng "tách" của hệ thống; tắt được trong Cài đặt.

### Đổi
- Giao diện riêng (phiếu game-kit BG-0043): bàn phím cơ. Tên app ghép bằng phím tự gõ một lần, mọi lựa chọn là phím nổi bấm xuống được.
- Khi gõ: hàng phím cho biết phím kế tiếp (vàng) và phím gõ sai (đỏ, gạch ngang). Văn bản mẫu giữ nguyên dòng, dòng đang gõ luôn ở hàng thứ hai, không nhảy chỗ sau mỗi phím.
- Màu con trỏ và màu lỗi tách hẳn nhau; lỗi có thêm nét gạch để không chỉ dựa vào màu.
- Địa chỉ trang trong mục Giới thiệu là `game.tsumind.com/luyen-go-phim/`.

### Sửa
- Chế độ Tối: chữ và nút màu nhấn đạt tương phản 4,5:1. Cỡ chữ hệ thống 2,0 không còn tràn, kể cả khi bàn phím ảo mở.
- Gõ bằng bàn phím rời: không còn viền xanh của hệ thống quanh màn hình.
- Hộp kết quả ghi mốc sao kế tiếp (2 sao, rồi 3 sao); đã đủ ba sao thì không nhắc mốc nữa.

### Gỡ bỏ
- Bản máy tính Tauri (26/12/2026): gỡ `src-tauri/`, `client/`, `desktop-web/`, `.github/workflows/desktop.yml`, `packaging/package.json`,
  `packaging/tools/phat-hanh.sh`. Lý do: bộ quy ước >= 13.125.0 bắt cổng cài đặt (`APP_INTEGRITY.md` mục 8.1) mà vỏ React cũ chưa có
  cổng phiên bản; ADR-0002 game-kit định bản Windows dựng lại từ cùng mã Flutter. Bản cuối `v26.12.2601` vẫn ở repo phát hành.
  Nội dung bài `app/lib/loi/noi_dung_sinh.dart` thành nguồn sự thật (bỏ bước sinh từ `client/`).

### Thêm
- App Android `app/` (Flutter 3.50.3, `com.tsumind.luyengophim`, ADR-0002 game-kit Phase G6): 5 loại bài (Từ, Câu, Đoạn văn,
  Code, Sách) x 4 mức x 30/60/120 giây, nội dung sinh từ `client/` (CI kiểm khớp). Chạy với bàn phím ảo và bàn phím rời: chấm
  theo từ đã chốt nên bộ gõ Telex/VNI sửa dấu không bị tính lỗi oan; mặc định chấm như bản web (bỏ dấu, không phân biệt hoa
  thường), tuỳ chọn bắt buộc gõ dấu. WPM ròng, chính xác, ổn định, sao theo mức, kỷ lục theo bài, tiến bộ 50 phiên có biểu đồ,
  tự dừng khi rời app, không quyền mạng. Code bỏ thụt lề (bàn phím ảo không có Tab). 17 test. CI `android.yml`.

### Đổi
- Đổi tên TsuDEV → TsuMIND (TM7, 01/12/2026): khung `tsumind-*` (chân trang, lõi game, biểu tượng TsuMIND), `<head>` sinh bởi `chuan-hoa-tsumind.py` (tiêu đề `| TsuMIND`), README / giấy phép / `package.json` `@tsumind/*`, kiểm tên nghiêm thoát 0 (ngoại lệ ở `allowlist-legacy.txt`). Tên miền giữ `*.tsudev.com` tới khi `tsumind.com` trả 200 (`docs/PLAN.md` Phase TM7b).

### Sửa
- Nút viền (`btn-outline`, 10 chỗ, vd "Luyện với sách" ở trang chủ) chữ trắng trên nền sáng: `.btn` của
  `shared/ui-system.css` đặt chữ trắng, nay `.btn-outline` đặt màu chữ tường minh (sáng / tối) (13/11/2026).
- Tiêu đề trang chủ `line-height: 1` (Tailwind `text-5xl`) quá chật cho dấu tiếng Việt chồng - nay 1,25 (13/11/2026).

### Bảo mật
- CSP bỏ `'unsafe-inline'` (script-src + style-src) (12/11/2026): gỡ `react-hot-toast` (Toaster không được gọi ở đâu, thư viện goober của nó chèn thẻ `<style>`), build lại `web/`.
- `kiem-tra` (khung): chặn `'unsafe-inline'` trong `_headers`, `<script>` / `<style>` / `style=""` / `on*=""` nội tuyến
  trong HTML và chuỗi `style=""` trong mã nguồn JS.

### Thêm
- Phát hành bản cài công khai qua repo `TsuGameLabs/tsudev-luyen-go-phim-releases` (12/11/2026):
  `packaging/package.json` đủ khuôn kho `pkg.tsudev.com`, `packaging/tools/phat-hanh.sh`, workflow đặt tên tệp phát
  hành (Linux build trên ubuntu-22.04, tar.gz + AppImage; Windows setup + zip).
- Bản cài máy tính thí điểm bằng Tauri 2 (`src-tauri/`, ADR-0001 của tsudev-game-kit) (12/11/2026): nạp nguyên
  `web/`, không lệnh IPC, CSP như `_headers`, liên kết ngoài mở bằng trình duyệt hệ thống; `npm run desktop:build`
  (Linux deb / rpm), workflow chạy tay `desktop.yml` (Linux, Windows, macOS); `packaging/package.json`.
- Khung: `web/shared/tsudev-game-core.js` (lõi game dùng chung) (12/11/2026).
- Triển khai production https://luyen-go-phim.tsudev.com (Cloudflare Pages `tsudev-luyen-go-phim`) (12/11/2026).
- Repo độc lập trong hệ sinh thái tsudev (12/11/2026): bộ quy ước tsudev v3.5.0, nhận diện tsudev (siêu dữ liệu,
  chân trang, token, bộ favicon / og-image / manifest), CSP, cổng kiểm `kiem-tra` + CI + hook gitleaks.

### Bảo mật
- Nâng phụ thuộc `client/` (12/11/2026): `react-router-dom` 6 -> `react-router` 7.18, `vite` 5 -> 8,
  `@vitejs/plugin-react` 6, `postcss` 8.5.32, `tailwindcss` 3.4.19; `npm audit` 0 lỗi (trước: 66 cảnh báo Dependabot).

### Sửa
- `ThemeContext` đặt `data-theme` trên `<html>` theo chế độ Sáng / Tối, `<body data-platform="web">`: token màu tsudev có giá trị (12/11/2026).
- `kiem-tra`: trong bản build bỏ qua `http://localhost` trần (không cổng, không đường dẫn) - thư viện dùng làm URL gốc
  để phân tích đường dẫn, không gọi mạng; mã nguồn vẫn bắt mọi dạng (12/11/2026).

### Gỡ bỏ
- ESLint 8 (hết hỗ trợ, repo không có tệp cấu hình nên `npm run lint` vốn không chạy) cùng script `lint`.
