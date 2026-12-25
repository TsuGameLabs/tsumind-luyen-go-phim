# PLAN.md - tsumind-luyen-go-phim

> Kế hoạch theo Phase (`.standards/docs/AGENT_PROTOCOL.md` mục 4.2). Phase TM7 (đổi tên TsuDEV → TsuMIND) đã xong ở
> PR `chore(brand): đổi tên TsuDEV → TsuMIND (TM7)`; phần dưới là phần chờ, làm ngay khi điều kiện đạt.

## Phase TM7b - Phần chờ của TM7 (làm ngay khi điều kiện đạt, không chờ phiếu mới)

- [x] **B9 bật tên miền mới** (01/12/2026, phiếu game-kit TM7H: canonical/og/og-image sang `tsumind.com`, đã deploy) - mở khoá khi `curl -sI https://luyen-go-phim.tsumind.com` trả `200` VÀ game-kit đã đặt
      `danh-muc.json` `mien.hien_hanh = "tsumind.com"` (TM7b game-kit). Việc: chạy lại `chuan-hoa-tsumind.py luyen-go-phim`
      (canonical / og:url / og:image), README mục Tên miền, gỡ các dòng `tsudev\.com` khỏi `allowlist-legacy.txt`,
      deploy Pages. Pages project `tsudev-luyen-go-phim` giữ tên (hạ tầng, D-07); `luyen-go-phim.tsudev.com` còn 301 tới TM11.
- [x] **B7 CI kiểm tên nghiêm** - bước `NAMING_LEGACY=full NAMING_STRICT=1 .standards/scripts/check-naming.sh` thêm ở
      `khung/.github/workflows/standards.yml` của game-kit rồi đồng bộ về (không sửa tại đây). Repo này đã thoát 0 khi TM7 xong.
      - Xong 01/12/2026: game-kit #13 thêm bước nghiêm vào `khung/` CI, đồng bộ về repo này ở #27.
- [ ] **Email `@tsumind.com`** - mở khoá khi TM10 báo xong; repo hiện không có địa chỉ email riêng.
- [ ] **B8 + B10 định danh app / gói đã phát hành** - làm CÙNG MỘT bản (không đổi lẻ): `identifier`
      `com.tsudev.luyengophim` → `com.tsumind.luyengophim`; `productName` / `mainBinaryName` / Cargo `name`
      `tsudev-luyen-go-phim` → `tsumind-luyen-go-phim`; `publisher` / `startMenuFolder` (khoá registry NSIS
      `Software\<publisher>\<sản phẩm>`); winget `tsudev.LuyenGoPhim` → `tsumind.LuyenGoPhim`; tên tệp phát hành trong
      `packaging/package.json` + `desktop.yml` + `phat-hanh.sh`. Kèm: bước chuyển dữ liệu lần chạy đầu (Rust: thư mục dữ
      liệu mới trống thì chép `localStorage` / WebView data từ thư mục `com.tsudev.luyengophim`, không xoá chỗ cũ tới TM11)
      + test; bản cầu nối ở tên gói cũ (deb/rpm `Replaces/Provides`, winget manifest cũ trỏ ID mới) theo
      `TSUMIND_MIGRATION.md` mục 0.5. Mở khoá khi kênh `pkg.tsumind.com` phục vụ được (TM9). Khoá ký: KHÔNG đổi.
      Lý do chưa làm ở TM7: đổi `identifier` / `publisher` một mình làm bản cài mới không nhận ra bản cũ (Windows cài
      song song, mất tiến độ đã lưu) - phải đi cùng cầu nối.
- [ ] Repo công khai `TsuGameLabs/tsumind-luyen-go-phim-releases`: README đã đổi chữ trong
      `packaging/cong-khai/README.md`, đẩy sang ở lần `phat-hanh.sh --that` kế tiếp.

## Phase G6 - App Android, bỏ chơi trên trình duyệt (ADR-0002 game-kit, chủ dự án 25/12/2026)

Nguồn: TsuGameLabs/tsumind-game-kit `docs/adr/0002-tro-choi-la-app-android-truoc-bo-choi-tren-trinh-duyet.md`. Thứ tự toàn mảng: G1 Lật Mảnh Ghép → G2 trang giới thiệu 6 game → G3 Nối Hình → G4 Chú Chim → G5 Xin Chào Núi Cấm → G6 Luyện Gõ Phím.

- [ ] Thư mục `app/`: Flutter 3.50.3, `applicationId` `com.tsumind.luyengophim`, lõi luật chơi Dart thuần ở `app/lib/loi/` (không import
      Flutter) + test đơn vị phủ mọi luật; giao diện: widget Flutter (văn bản, đo WPM); khung chung qua gói `tsumind_game_kit` chép một chiều vào `app/goi/` (`tools/dong-bo-goi-flutter.mjs` của game-kit; repo riêng tư nên CI không kéo git dependency được).
- [ ] Bản Windows (Tauri, `src-tauri/`) giữ và bảo trì. Bản Android chạy cả bàn phím ảo và bàn phím rời; đo WPM, độ chính xác, tiến bộ cục bộ.
- [ ] Đủ màn: mở đầu, chọn cấp/chặng, hướng dẫn lần đầu, tạm dừng/tiếp tục (tự dừng khi rời app), kết quả + sao, kỷ lục, cài đặt âm thanh/rung,
      giới thiệu + quyền riêng tư; toàn bộ tiếng Việt.
- [ ] Không quyền `INTERNET`; APK mỗi ABI tải ≤ 10 MiB (thô ≤ 20 MiB); khởi động lạnh ≤ 2 giây; 60 khung hình/giây không khung > 32 ms (ADR-0002 mục 3.3).
- [ ] Workflow CI `android.yml`: phân tích, test, dựng APK tách ABI + AAB ở mọi PR, kiểm quyền và kích thước; action ghim SHA.
- [x] Bản SPA cho Tauri tách sang `desktop-web/` (PR #40, 25/12/2026) - `web/` không còn đi vào bản cài.
- [x] Trang giới thiệu: ở site chung `https://game.tsumind.com/luyen-go-phim/`, sinh trong game-kit `trang/luyen-go-phim/` (ADR-0003 game-kit thay G2 cũ "trang ở từng repo").
- [ ] Gỡ `web/` khỏi repo (ADR-0003 mục 4 bước 4): CHỈ sau khi có APK đầu tiên + chuyển hướng 301 `luyen-go-phim.tsumind.com` / `.tsudev.com` → `game.tsumind.com/luyen-go-phim/` đã chạy; giữ trong lịch sử git.
- [ ] Cổng phát hành (ADR-0002 mục 3.4): chơi thử trên máy thật/giả lập, ảnh chụp app thật, `app-integrity.json` `platforms: ["android"]`,
      ghi ngày đạt cổng vào `docs/ARCHITECTURE.md`. Khoá ký phát hành: chỉ chủ dự án (Environment duyệt tay).
