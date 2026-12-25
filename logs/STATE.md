# STATE.md - Trạng thái project

> **Quyết định 26/12/2026 (chủ dự án):** chưa có người dùng thật ⇒ bỏ mọi ràng buộc tương thích (cầu nối, chuyển dữ liệu,
> updater đã cài, giữ tên cũ). Xem `docs/PLAN.md` mục "Quyết định 26/12/2026". Khuôn thẻ/tên tệp mới áp NGAY ở bản kế tiếp.

> **Phiên kế tiếp (phiếu toàn hệ 20261117-P2):** đọc `~/projects/logs/handover/20261117-P2_ke-hoach-phan-phoi-tin-cay-da-nen-tang.md` hàng 11 (`tsugamelabs`) ở mục 3
> + `.standards/docs/DISTRIBUTION_TRUST.md` (chuẩn v3.7.0) + `.standards/docs/VERSIONING.md` mục 2. Khuôn thẻ/tên tệp mới áp
> ở bản phát hành KẾ TIẾP (không cần giữ tương thích updater - quyết định 26/12/2026 ở trên).

> Agent đọc file này ở đầu mỗi phiên và cập nhật ở cuối mỗi phiên.
> Quy trình: `.standards/docs/AGENT_PROTOCOL.md`.

## Hàng đợi task (làm từ trên xuống)

- [ ] **Phát hành bản máy tính 26.12.2601** (định danh tsumind, #44 đã gộp) - CHỜ chủ dự án đồng ý: chạy `desktop.yml` trên `main`,
  rồi `packaging/tools/phat-hanh.sh <run-id>` (thử) và `--that` (đăng `v26.12.2601` lên `tsumind-luyen-go-phim-releases`, đồng bộ README mới).
  Sau đó báo `tsumind-org/linux-packages` tên gói mới `tsumind-luyen-go-phim` bằng phiếu.
- [ ] **Đồng bộ khung sau game-kit #34** (chờ chủ dự án gộp): `node tools/dong-bo-khung.mjs --apply --chi luyen-go-phim` từ game-kit
  (`client/public/shared/gioi-thieu.css` đang lệch, `SECURITY.md` bản mới cho repo chỉ-app), commit `chore(khung): đồng bộ từ tsumind-game-kit <sha>`.
- [ ] Chủ dự án: gỡ project Pages cũ `tsudev-luyen-go-phim` (chuyển hướng 301 đã chạy ở tầng zone; phiên agent bị chặn `wrangler ... delete`).
- [ ] Chủ dự án quyết: sửa vòng lặp `http://` ở quy tắc chung `37444c77…` zone `tsudev.com` (14 host; thuộc phiên điều phối),
  đổi mẫu `https://*.tsudev.com/*` → `*://*.tsudev.com/*`. Rồi XOÁ token tạm `tsumind-game-bulk-redirects-tam` (Dashboard + `secret-tool clear dich-vu cloudflare muc bulk-redirects`; hết hạn 02/01/2027).
- [ ] **Phase G6 (ADR-0002 game-kit, chủ dự án 25/12/2026)**: bỏ chơi trên trình duyệt, game thành app Android Flutter - xem `docs/PLAN.md` Phase G6.
- [ ] **Phase G6 (ADR-0002 game-kit, 25/12/2026)**: app Android `app/` - xong mã + 17 test + CI `android.yml` (PR `lm/feat/app-android-flutter`).
  Còn: thử với Gboard/Laban Key (Telex, VNI) và bàn phím rời trên máy thật, ảnh chụp app, khoá ký phát hành (chủ dự án).
- [ ] Chơi thử app Android trên máy thật (Gboard / Laban Key Telex-VNI, bàn phím rời) - sửa thẳng ở bản kế tiếp.
- [ ] Chuyển màu cứng trong CSS của game sang token tsudev (`DESIGN_SYSTEM.md`).
- [ ] Chờ `linux-packages` thêm `products.json` + CI cài thử xanh (phiếu
  `~/projects/linux-packages/logs/handover/20261112-01_yeu-cau-goi-tro-choi-tsugamelabs.md` mục 4), rồi chuyển `apt` / `rpm`
  từ `planned` sang `channels` trong `packaging/package.json` và phát hành lại manifest (`phat-hanh.sh` đồng bộ khi có bản mới,
  hoặc sửa thẳng `packaging/package.json` ở repo công khai qua PR). Winget / Scoop / macOS: chưa làm (`planned`).

## Đang thực hiện

| Task | Agent | Bắt đầu |
| --- | --- | --- |

## Đã hoàn thành (mới nhất trên cùng)

- 26/12/2026 - Đổi định danh bản máy tính sang `tsumind` (B8+B10, #44): `com.tsumind.luyengophim`, `tsumind-luyen-go-phim`, bản 26.12.2601,
  không cầu nối; `desktop.yml` dựng Windows + Linux xanh (run 51823126126). Gỡ `web/` (#45) + đồng bộ khung game-kit 8aeac92.
- 26/12/2026 - Chuyển hướng 301 `luyen-go-phim.tsumind.com` / `.tsudev.com` → `game.tsumind.com/luyen-go-phim/` (Single Redirect; quy tắc
  zone tsumind.com `444f30fb…` + host trong `0e73666b…`, zone tsudev.com `f0f12281…` + host trong `a3901ee5…`; 4 đường SPA cũ về trang chính).
  Id + cách lùi ghi ở STATE game-kit (#32). Bulk Redirects tạm đã gỡ.
- 26/12/2026 - Quyết định chủ dự án: chưa có người dùng thật, đổi thẳng không giữ tương thích (#43).
- 25/12/2026 - Phát hành APK 1.0.0 (ký ngoại tuyến, vân tay SHA-256 `62:90:1F:D8:…:54:3E:B8:B3`): https://github.com/TsuGameLabs/tsumind-luyen-go-phim-releases/releases/tag/v1.0.0
  (arm64-v8a + armeabi-v7a + SHA256SUMS). game-kit PR #30: `da-phat-hanh` + `apk_url`, nút Windows ghim thẻ `v26.11.1201` (`releases/latest` nay là APK).
- 25/12/2026 - Gỡ chặn G2: bản SPA cho Tauri tách sang `desktop-web/` (PR #40); `desktop.yml` dựng thử Windows + Linux xanh (run 51811585291).
- 01/12/2026 - TM7b B9 (phiếu game-kit 20261201-TM7H): tên miền chính `https://luyen-go-phim.tsumind.com` (canonical / og / og-image), khung đồng bộ game-kit 217011c, deploy Pages `tsudev-luyen-go-phim`; `luyen-go-phim.tsudev.com` giữ song song tới TM11.
- 01/12/2026 - TM7 lên production: Pages `tsudev-luyen-go-phim` deploy từ main (token `~/.config/tsumind/cloudflare.env`); `https://luyen-go-phim.tsudev.com` tiêu đề `| TsuMIND`, chân trang TsuMIND, Chromium 0 CSP / 0 lỗi console. Ảnh: `docs/anh-chup/tm7-luyen-go-phim.webp`.
- 01/12/2026 - TM7 (phiếu 20261130-TM7 mục 9): đổi tên TsuDEV → TsuMIND, khung `tsumind-*`, kiểm tên nghiêm 0; phần chờ ở `docs/PLAN.md` Phase TM7b.
- 13/11/2026 - Sửa giao diện: nút viền chữ trắng trên nền sáng (do `.btn` của khung), tiêu đề trang chủ line-height 1.
  Chromium đo cả giao diện sáng / tối, `csp-test` 0 vi phạm. Bản cài máy tính nhận bản sửa ở lần phát hành sau.

- 13/11/2026 - Phát hành công khai v26.11.1201: https://github.com/TsuGameLabs/tsudev-luyen-go-phim-releases/releases/tag/v26.11.1201
  (Linux tar.gz + AppImage, Windows setup + zip, `SHA256SUMS.txt`); kiểm ẩn danh khớp SHA-256; kho `pkg.tsudev.com`
  nhận diện được gói (`dung_kho.plan_product`).

- 12/11/2026 - Game có trong mục "Trò chơi" ở `tsudev.com/apps#tro-choi` (repo `tsudev` PR #223, đã deploy).
- 12/11/2026 - Quy trình phát hành công khai (phương án A): PR #7, workflow đặt tên tệp, `packaging/tools/phat-hanh.sh`.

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

- 26/12/2026 - Chủ dự án: chưa có người dùng thật, đổi thẳng không giữ tương thích (`docs/PLAN.md` mục Quyết định 26/12/2026).
- 12/11/2026 - Game thuộc hệ sinh thái tsudev, repo private ở org `TsuGameLabs`; hạng C, dữ liệu D0; nơi khác tích hợp
  bằng liên kết. Khung dùng chung đồng bộ một chiều từ `TsuGameLabs/tsudev-game-kit`.

## Sự cố bảo mật

> Ghi theo `.standards/docs/SECURITY_BASELINE.md` mục 9. Để trống nếu chưa có.

- (chưa có)
