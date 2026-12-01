# Nhật ký thay đổi

Định dạng theo `.standards/docs/VERSIONING.md` mục 3.

## [Chưa phát hành]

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
