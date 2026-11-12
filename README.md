# Luyện Gõ Phím

Luyện gõ phím ngoại tuyến: đo WPM, độ chính xác, theo dõi tiến bộ cục bộ. Phát triển từ dự án mã nguồn mở giấy phép MIT.

- Thể loại: Công cụ luyện tập
- Repo: `TsuGameLabs/luyen-go-phim` (private) - thuộc hệ trò chơi TsuGameLabs, danh mục chung ở `TsuGameLabs/game-kit`.
- Kiểu: webapp tĩnh chạy độc lập, không máy chủ, không thu dữ liệu cá nhân (điểm lưu `localStorage`).

## Chạy

Yêu cầu: Node >= 22, `gitleaks` (hook pre-commit bắt buộc).

```bash
npm run prepare     # bật hook .githooks/pre-commit (một lần sau khi clone)
npm run dev         # http://127.0.0.1:4100/ - áp đúng CSP của web/_headers
npm run kiem-tra    # cổng kiểm đầy đủ: tham chiếu, đường dẫn host cũ, tài nguyên ngoài, CSP, LF, gitleaks
```

- `npm run client:dev` - chạy mã nguồn React/Vite trong `client/` (cổng 5173).
- `npm run build` - `npm ci` + build `client/` rồi chép bản build vào `web/` (`tools/chep-ban-build.mjs`).

## Cấu trúc

```
web/                gốc phục vụ (deploy thẳng thư mục này lên Cloudflare Pages)
web/_headers        CSP + tiêu đề bảo mật
web/vendor/kiosk/   giao diện kiosk xã Núi Cấm đóng gói kèm
client/             mã nguồn React + Vite + Tailwind
tools/              serve.mjs, kiem-tra.mjs (đồng bộ từ game-kit/khung - đừng sửa tại đây)
.githooks/          pre-commit: gitleaks + kiem-tra
```

## Phát hành

Chưa gắn tên miền. Khi phát hành: tạo Pages project riêng cho game, deploy `web/` từ đúng `origin/main` sau khi
`npm run kiem-tra` đạt; cổng / kiosk gắn LIÊN KẾT tới tên miền của game (không nhúng mã, không dùng chung API).

Nguồn gốc và ghi công: `NOTICE.md`. Bảo mật: `SECURITY.md`.
