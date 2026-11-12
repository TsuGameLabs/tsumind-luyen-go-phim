# STATE.md - Trạng thái project

> Agent đọc file này ở đầu mỗi phiên và cập nhật ở cuối mỗi phiên.
> Quy trình: `.standards/docs/AGENT_PROTOCOL.md`.

## Hàng đợi task (làm từ trên xuống)

> Kế hoạch chung của mảng game (CSP, deploy, danh mục, token): `../tsudev-game-kit/logs/handover/20261112-02_ban-giao-gd3-gd5-mang-tro-choi.md`.

- [ ] Đưa game vào trang danh mục sản phẩm ở tsudev.com (cần phiên repo `tsudev`).
- [ ] Chuyển màu cứng trong CSS của game sang token tsudev (`DESIGN_SYSTEM.md`).

- [ ] Bản cài máy tính: chạy workflow `Bản cài máy tính` (desktop.yml) kiểm Windows (WebView2) / macOS; công bố kênh cài
  chờ phiếu `~/projects/tsudev/logs/handover/20261112-03_yeu-cau-kenh-phan-phoi-ban-cai-tro-choi.md`.

## Đang thực hiện

| Task | Agent | Bắt đầu |
| --- | --- | --- |

## Đã hoàn thành (mới nhất trên cùng)

- 12/11/2026 - Thí điểm Tauri 2 (ADR-0001 của tsudev-game-kit): deb / rpm 3,4 MiB (`tsudev-luyen-go-phim`), chạy thử
  trên Linux (WebKitGTK) hiển thị đủ giao diện; CSP như `_headers` + `dangerousDisableAssetCspModification` (để Tauri
  tự chèn nonce thì React không chạy). Khung: thêm `web/shared/tsudev-game-core.js`.

- 12/11/2026 - Lên production https://luyen-go-phim.tsudev.com (Cloudflare Pages `tsudev-luyen-go-phim`, tài khoản tsudev, CNAME proxied) (`_redirects` SPA: `/test`, `/books`, `/dashboard`, `/leaderboard` 200); header CSP / HSTS / nosniff / X-Frame-Options đúng `_headers`, og-image / favicon / manifest 200, chơi thử Chromium không lỗi. Deploy lại: `README.md` của `tsudev-game-kit` mục "Triển khai".
- 12/11/2026 - CSP bỏ `'unsafe-inline'` (script-src + style-src): gỡ `react-hot-toast` (Toaster không được gọi ở đâu, thư viện goober của nó chèn thẻ `<style>`), build lại `web/`. Kiểm Chromium headless (CSP thật qua `tools/serve.mjs`) khi chơi: 0 vi phạm, 0 lỗi console; computed style khớp bản cũ.
- 12/11/2026 - Nâng phụ thuộc client (react-router 7, vite 8, tailwindcss 3.4.19), gỡ ESLint 8 không cấu hình; `npm audit` 0 lỗi, đóng 66 cảnh báo Dependabot.
- 12/11/2026 - Dựng repo độc lập trong hệ sinh thái tsudev, chuẩn hoá theo bộ quy ước tsudev v3.5.0 (xem `CHANGELOG.md`).

## Quyết định quan trọng

> Quyết định kiến trúc lớn thì viết ADR riêng theo `docs/templates/ADR.md` và chỉ
> ghi một dòng tham chiếu ở đây.

- 12/11/2026 - Game thuộc hệ sinh thái tsudev, repo private ở org `TsuGameLabs`; hạng C, dữ liệu D0; nơi khác tích hợp
  bằng liên kết. Khung dùng chung đồng bộ một chiều từ `TsuGameLabs/tsudev-game-kit`.

## Sự cố bảo mật

> Ghi theo `.standards/docs/SECURITY_BASELINE.md` mục 9. Để trống nếu chưa có.

- (chưa có)
