# PLAN.md - tsumind-luyen-go-phim

> Kế hoạch theo Phase (`.standards/docs/AGENT_PROTOCOL.md` mục 4.2). Phase TM7 (đổi tên TsuDEV → TsuMIND) đã xong ở
> PR `chore(brand): đổi tên TsuDEV → TsuMIND (TM7)`; phần dưới là phần chờ, làm ngay khi điều kiện đạt.

## Quyết định 26/12/2026 (chủ dự án): CHƯA CÓ NGƯỜI DÙNG THẬT - bỏ mọi ràng buộc tương thích

Mọi game TsuGameLabs chưa có người chơi thật. Từ nay KHÔNG giữ tương thích cho "người đã cài" và đổi thẳng, mỗi việc một PR:
- Không làm bản cầu nối, không chuyển dữ liệu lần chạy đầu, không giữ tên gói / định danh / thư mục dữ liệu cũ.
- Không chờ "có APK rồi mới chuyển hướng", không giữ project Pages cũ 12 tháng (gỡ khi chủ dự án tiện).
- Cổng chất lượng (test, CI, chơi thử trên máy thật) VẪN giữ: cổng này bảo vệ chất lượng, không phải tương thích.
Khi có người dùng thật đầu tiên (APK lên Google Play, hoặc có người ngoài cài) thì quay lại quy tắc tương thích của
`TSUMIND_MIGRATION.md` mục 0.5 và ghi ngày vào đây.

## Phase TM7b - Phần chờ của TM7 (làm ngay khi điều kiện đạt, không chờ phiếu mới)

- [x] **B9 bật tên miền mới** (01/12/2026, phiếu game-kit TM7H: canonical/og/og-image sang `tsumind.com`, đã deploy) - mở khoá khi `curl -sI https://luyen-go-phim.tsumind.com` trả `200` VÀ game-kit đã đặt
      `danh-muc.json` `mien.hien_hanh = "tsumind.com"` (TM7b game-kit). Việc: chạy lại `chuan-hoa-tsumind.py luyen-go-phim`
      (canonical / og:url / og:image), README mục Tên miền, gỡ các dòng `tsudev\.com` khỏi `allowlist-legacy.txt`,
      deploy Pages. Pages project `tsudev-luyen-go-phim` giữ tên (hạ tầng, D-07); `luyen-go-phim.tsudev.com` còn 301 tới TM11.
- [x] **B7 CI kiểm tên nghiêm** - bước `NAMING_LEGACY=full NAMING_STRICT=1 .standards/scripts/check-naming.sh` thêm ở
      `khung/.github/workflows/standards.yml` của game-kit rồi đồng bộ về (không sửa tại đây). Repo này đã thoát 0 khi TM7 xong.
      - Xong 01/12/2026: game-kit #13 thêm bước nghiêm vào `khung/` CI, đồng bộ về repo này ở #27.
- [ ] **Email `@tsumind.com`** - mở khoá khi TM10 báo xong; repo hiện không có địa chỉ email riêng.
- [x] **B8 + B10 định danh bản máy tính - LÀM NGAY, một PR (rút gọn theo quyết định 26/12/2026)**: `identifier`
      `com.tsudev.luyengophim` → `com.tsumind.luyengophim`; `productName` / `mainBinaryName` / Cargo `name` → `tsumind-luyen-go-phim`;
      `publisher` TsuMIND, `startMenuFolder` `TsuMIND`, `homepage` → `https://game.tsumind.com/luyen-go-phim/`; tên tệp phát hành trong
      `packaging/package.json` + `desktop.yml` + `phat-hanh.sh`; winget `tsumind.LuyenGoPhim`. BỎ: bản cầu nối, bước chuyển dữ liệu,
      chờ TM9 `pkg.tsumind.com`. Kèm build lại `desktop-web/` (PR #34 nâng phụ thuộc). Dựng thử Windows + Linux qua `desktop.yml`,
      rồi phát hành bản máy tính mới. Báo `tsumind-org/linux-packages` tên gói mới bằng phiếu (gói chưa lên kho).
- [x] (26/12/2026, #44 + phát hành `v26.12.2601`) Repo công khai `TsuGameLabs/tsumind-luyen-go-phim-releases`: README (`packaging/cong-khai/README.md`) viết lại theo app Android +
      bản máy tính, bỏ dòng "chơi trên trình duyệt", đẩy sang ở lần `phat-hanh.sh --that` kế tiếp (cùng B8 + B10).

## Phase G6 - App Android, bỏ chơi trên trình duyệt (ADR-0002 game-kit, chủ dự án 25/12/2026)

Nguồn: TsuGameLabs/tsumind-game-kit `docs/adr/0002-tro-choi-la-app-android-truoc-bo-choi-tren-trinh-duyet.md`. Thứ tự toàn mảng: G1 Lật Mảnh Ghép → G2 trang giới thiệu 6 game → G3 Nối Hình → G4 Chú Chim → G5 Xin Chào Núi Cấm → G6 Luyện Gõ Phím.

- [x] (APK 1.0.0, 25/12/2026) Thư mục `app/`: Flutter 3.50.3, `applicationId` `com.tsumind.luyengophim`, lõi luật chơi Dart thuần ở `app/lib/loi/` (không import
      Flutter) + test đơn vị phủ mọi luật; giao diện: widget Flutter (văn bản, đo WPM); khung chung qua gói `tsumind_game_kit` chép một chiều vào `app/goi/` (`tools/dong-bo-goi-flutter.mjs` của game-kit; repo riêng tư nên CI không kéo git dependency được).
- [x] Bản Android chạy cả bàn phím ảo và bàn phím rời; đo WPM, độ chính xác, tiến bộ cục bộ (APK 1.0.0).
- [x] Bản máy tính Tauri NGỪNG 26/12/2026 (chủ dự án uỷ quyền chọn hướng): bộ quy ước >= 13.125.0 bắt cổng cài đặt `APP_INTEGRITY.md` 8.1,
      vỏ React cũ chưa có cổng phiên bản; ADR-0002 mục 3.1 định Windows dựng từ cùng mã Flutter sau khi Android đạt cổng 3.4.
      Gỡ `src-tauri/`, `client/`, `desktop-web/`, `desktop.yml`, `packaging/` (trừ `cong-khai/`). Bản cuối `v26.12.2601` giữ ở repo phát hành.
- [x] (chuyển sang Phase G9) Bản Windows Flutter: cần cổng phiên bản `APP_INTEGRITY.md` (bản kê ký, modal khoá, cập nhật một chạm,
      `app-integrity.json`) - làm chung ở khung game-kit cho mọi game.
- [x] Đủ màn: mở đầu, chọn cấp/chặng, hướng dẫn lần đầu, tạm dừng/tiếp tục (tự dừng khi rời app), kết quả + sao, kỷ lục, cài đặt âm thanh/rung,
      giới thiệu + quyền riêng tư; toàn bộ tiếng Việt.
- [ ] (rà 29/12/2026: quyền và kích thước ĐẠT, CI kiểm ở mọi PR; còn khởi động lạnh và khung hình, cần máy thật) Không quyền `INTERNET`; APK mỗi ABI tải ≤ 10 MiB (thô ≤ 20 MiB); khởi động lạnh ≤ 2 giây; 60 khung hình/giây không khung > 32 ms (ADR-0002 mục 3.3).
- [x] Workflow CI `android.yml`: phân tích, test, dựng APK tách ABI + AAB ở mọi PR, kiểm quyền và kích thước; action ghim SHA.
- [x] Bản SPA cho Tauri tách sang `desktop-web/` (PR #40, 25/12/2026) - `web/` không còn đi vào bản cài.
- [x] Trang giới thiệu: ở site chung `https://game.tsumind.com/luyen-go-phim/`, sinh trong game-kit `trang/luyen-go-phim/` (ADR-0003 game-kit thay G2 cũ "trang ở từng repo").
- [x] Gỡ `web/` khỏi repo (ADR-0003 mục 4 bước 4, 26/12/2026): CHỈ sau khi có APK đầu tiên + chuyển hướng 301 `luyen-go-phim.tsumind.com` / `.tsudev.com` → `game.tsumind.com/luyen-go-phim/` đã chạy; giữ trong lịch sử git.
- [x] (thay bằng Phase G9) Cổng phát hành (ADR-0002 mục 3.4): chơi thử trên máy thật/giả lập, ảnh chụp app thật, `app-integrity.json` `platforms: ["android"]`,
      ghi ngày đạt cổng vào `docs/ARCHITECTURE.md`. Khoá ký phát hành: chỉ chủ dự án (ký ngoại tuyến, `tsumind-game-kit/docs/PHAT_HANH.md`).
      APK 1.0.0 đã phát hành 25/12/2026; chơi thử máy thật (Gboard / Laban Key Telex-VNI, bàn phím rời) làm ở bản kế tiếp, sửa thẳng không cần giữ tương thích.

## Phase G8 - Giao diện riêng, bản 1.1.0 (phiếu game-kit BG-0043, chủ dự án duyệt 29/12/2026)

- [x] Giao diện bàn phím cơ + test: 5 cỡ màn x 3 cỡ chữ, bàn phím ảo mở ở cỡ chữ 2,0, vùng chạm, nhãn trợ năng, giảm chuyển động (29/12/2026).
- [x] Chạy bản phát hành trên giả lập Android 7.0: thao tác ngẫu nhiên, 0 lỗi (29/12/2026).
- [ ] Máy thật: khởi động lạnh ≤ 2 giây, 60 khung hình/giây, TalkBack.
- [x] Chủ dự án ký + đăng 1.1.1 (gộp 1.1.0), ảnh mới lên `game.tsumind.com` (31/12/2026).

## Phase G9 - Bản Windows song song với Android, bản 1.2.0 (ADR-0005 game-kit, chủ dự án 01/01/2027)

Chủ dự án 31/12/2026 chọn chỉ Windows, tới 01/01/2027 đổi lại: giữ cả hai, phát triển song song.

- [x] Khôi phục `app/android/`, `android.yml` với khoá updater đã ghim; mọi thay đổi giao diện của 1.2.0 chạy đúng ở cả hai nền tảng.
- [x] Vỏ `app/windows/`, giao diện máy tính, phím tắt, test giao diện chạy với nền tảng Windows.
- [x] Bộ cài theo người dùng, tự cập nhật, `windows.yml` cài thử, cập nhật thử, gỡ thử trên Windows của GitHub.
- [x] 1.2.1 sửa lỗi không gõ được dấu trên Android (#66): bỏ `enableSuggestions: false`, gộp Unicode tổ hợp, test khoá cấu hình ô nhập. 1.2.0 không đăng.
- [x] Laban Key trên máy ảo Android 11: Telex gõ ra dấu ở 1.2.1, bản lỗi thì không.
- [x] SM-M325FV (Android 13), APK 1.2.1 đã phát hành: Telex và VNI với Laban Key và bàn phím Samsung ở bài Từ.
- [ ] Trên điện thoại thật: 5 loại bài còn lại.
- [x] Đăng 1.2.1 (01/01/2027) vào MỘT bản nháp: `tools/ky-phat-hanh-apk.sh luyen-go-phim --nhap` rồi `tools/phat-hanh-windows.sh luyen-go-phim --nhap`
      (ở `tsumind-game-kit`), cài thử trên điện thoại và máy Windows thật rồi Publish.
- [ ] Trên máy Windows thật: Unikey/EVKey Telex và VNI, màn 125% và 150%, trình đọc màn hình Narrator, khởi động ≤ 2 giây.
- [x] Đưa 1.2.1 lên `game.tsumind.com`, bản kê hai kênh `github` và `windows` ghi 1.2.1.
- [ ] Khi có chứng chỉ Authenticode: ký exe và bộ cài trước khi tạo mô tả gói, thêm test chữ ký cho Windows vào
      `update_gate.unofficial_test` (hiện chỉ kiểm chứng chỉ APK).
