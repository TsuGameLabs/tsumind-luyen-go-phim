# Nguồn gốc và ghi công

## Nguồn gốc mã

Trò chơi được TÁCH khỏi monorepo `xanuicam/ubnd` (dự án UBND xã Núi Cấm) ngày 30/07/2026, commit
`50f23d3fb` "feat(games)!: gỡ toàn bộ module games khỏi nền tảng lõi". Bản cuối còn trong monorepo:
commit `0715a29e1`, đường dẫn `frontend-kiosk/public/games/library/luyen-go-phim/`. Bản sao nguyên trạng ngoài git: `~/backup-games-20260730/`.
Lịch sử commit trong monorepo KHÔNG được mang sang (repo bắt đầu sạch để không kéo theo lịch sử của hệ thống
điều hành); truy vết bằng hai commit trên.

Ngày nhập vào TsuGameLabs: 12/11/2026 (công cụ `TsuGameLabs/game-kit/tools/nhap-game.py`). Các biến đổi so với
bản gốc:

- web/ = bản build tĩnh; mã nguồn React/Vite ở client/
- -redirects -> _redirects (quy ước Cloudflare Pages); bỏ vercel.json; bỏ trang chuyển hướng vua-go-phim (slug cũ)
- viết lại đường dẫn host cũ trong web/index.html
- viết lại đường dẫn host cũ trong web/assets/index-C3xFEMP2.js
- client: base Vite + basename router "/" (chạy ở gốc tên miền riêng)
- đóng gói tệp host kiosk vào web/vendor/kiosk/: css/ui-system.css, game-kiosk-polish.css, game-kiosk-polish.js
- chuẩn hoá xuống dòng CRLF -> LF, bỏ BOM; thêm khung dùng chung (cổng kiểm, hook, máy chủ dev) và CSP

## Tệp của bên khác đi kèm

- `web/vendor/kiosk/`: CSS / JS giao diện kiosk dịch vụ công xã Núi Cấm (từ `xanuicam/ubnd` cùng commit), đóng
  gói để trò chơi giữ nguyên giao diện khi chạy độc lập. Bản gốc chung: `TsuGameLabs/game-kit/vendor/kiosk-host/`.
- Mã nguồn ứng dụng phát triển từ dự án mã nguồn mở của Daniel-wambua, giấy phép MIT (xem `LICENSE`, giữ
  nguyên dòng bản quyền gốc khi phân phối).
