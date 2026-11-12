# CLAUDE.md - Luyện Gõ Phím (`TsuGameLabs/luyen-go-phim`)

Repo private ĐỘC LẬP của hệ trò chơi TsuGameLabs, tách từ `xanuicam/ubnd` (xem `NOTICE.md`). KHÔNG nối lại sang ubnd:
không gọi API ubnd, không dùng chung DB / phiên / build. Tích hợp vào cổng / kiosk chỉ bằng liên kết.

## Chạy và kiểm
- `npm run dev` -> http://127.0.0.1:4100/ (CSP thật từ `web/_headers`). `npm run kiem-tra` = cổng DUY NHẤT trước
  commit / phát hành (không có CI: org gói Free, Actions không dùng). Hook pre-commit chạy gitleaks + kiem-tra.
- Mã nguồn ở `client/` (React/Vite); `web/` là bản build - sửa `client/` rồi `npm run build`, đừng sửa tay `web/assets/`.

## Luật
- Khung dùng chung (`tools/`, `.githooks/`, `.gitattributes`, `.gitignore`, `.editorconfig`, `SECURITY.md`) là bản
  đồng bộ từ `TsuGameLabs/game-kit/khung/` - sửa ở game-kit rồi `node tools/dong-bo-khung.mjs --apply`.
- Không tải tài nguyên ngoài (CDN, phông web, analytics); không `unsafe-eval`; không nới CSP để chữa lỗi.
- Không thu thập dữ liệu cá nhân; điểm / lịch sử chỉ ở `localStorage`.
- Đồ hoạ, âm thanh, tên gọi phải là của riêng mình: không dùng tên, nhân vật, hình ảnh, âm nhạc của trò chơi
  thương mại khác (cơ chế chơi theo thể loại thì được).
- Gạch nối chỉ ASCII `-`. Conventional Commits, tiêu đề <= 95 ký tự. Tài liệu, giao diện: tiếng Việt có dấu.
- GitHub: org `TsuGameLabs`. Trước gh / push chạy `gh api user -q .login` (tài khoản dùng chung giữa các phiên).
