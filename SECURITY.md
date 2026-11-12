# Chính sách bảo mật

## Báo lỗ hổng

KHÔNG mở issue công khai cho lỗ hổng. Gửi báo cáo riêng cho chủ sở hữu org TsuGameLabs qua GitHub
(Security Advisory riêng của repo, hoặc nhắn trực tiếp chủ org). Kèm: mô tả, bước tái hiện, phạm vi ảnh hưởng.

## Nguyên tắc của mọi repo trò chơi TsuGameLabs

- Trò chơi là webapp TĨNH, chạy độc lập: không dùng chung DB / API / phiên đăng nhập với hệ thống UBND
  (`xanuicam/ubnd`). Tích hợp vào cổng / kiosk bằng LIÊN KẾT.
- Không tải tài nguyên từ máy chủ ngoài (CDN, phông web, analytics). Mọi tệp đi kèm repo.
- CSP nghiêm trong `web/_headers` - không `unsafe-eval`; không nới CSP để chữa lỗi.
- Không thu thập dữ liệu cá nhân. Điểm số / lịch sử chỉ lưu `localStorage` trên máy người chơi.
- Bí mật (token, khoá) không bao giờ vào repo. Org dùng gói Free nên repo private KHÔNG có secret scanning /
  push protection phía GitHub - lớp chặn là hook `.githooks/pre-commit` (gitleaks) + `npm run kiem-tra`.
  Cài gitleaks: tải binary chính thức theo phiên bản ghim và đối chiếu sha256 trước khi dùng.
- Phụ thuộc npm (nếu có) ghim bằng lockfile, cài bằng `npm ci`; chạy `npm audit` trước phát hành.
