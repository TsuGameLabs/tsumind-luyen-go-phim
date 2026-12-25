<img src="desktop-web/shared/tsumind-symbol-128.webp" alt="TsuMIND" width="48" height="48" />

# Luyện Gõ Phím

Luyện gõ phím ngoại tuyến: đo WPM, độ chính xác, theo dõi tiến bộ cục bộ. Phát triển từ dự án mã nguồn mở giấy phép MIT.

Một sản phẩm của [TsuMIND](https://tsudev.com) (thương hiệu trò chơi: TsuGameLabs). <!-- TMNC-EXCEPTION: tên miền cũ còn phục vụ tới khi tsumind.com trả 200 (TM4/TM6) -->

- **Hạng sản phẩm**: C - ngoại tuyến (`AUTH_AND_ACCOUNT.md` mục 1): mở ra là chơi, không tài khoản, không máy chủ.
- **Thể loại**: Công cụ luyện tập
- **Trang giới thiệu**: https://game.tsumind.com/luyen-go-phim/ (`luyen-go-phim.tsumind.com` / `.tsudev.com` chuyển 301 về đây) <!-- TMNC-EXCEPTION: nêu tên miền cũ đang chuyển hướng 301 -->
- **Bản cài máy tính**: thí điểm Tauri 2 (ADR-0001 của `tsumind-game-kit`) - mục "Bản cài máy tính" bên dưới
- **Repo**: `TsuGameLabs/tsumind-luyen-go-phim` (private) - danh mục chung ở `TsuGameLabs/tsumind-game-kit`.

## App Android (ADR-0002 game-kit: app cài đặt, Android trước)

Từ 25/12/2026 bản dùng chính là **app Android** (`app/`, Flutter 3.50.3, `com.tsumind.luyengophim`); bản chơi trên trình duyệt
đã gỡ (APK 1.0.0, 25/12/2026); trang giới thiệu ở https://game.tsumind.com/luyen-go-phim/ (ADR-0003 game-kit). Bản cài Windows (Tauri, `src-tauri/`) giữ nguyên. App không quyền mạng.

```bash
cd app
flutter pub get
flutter analyze --fatal-infos && flutter test          # lõi chấm điểm + giao diện
flutter run                                            # máy thật / giả lập Android 7.0+ (bàn phím ảo hoặc rời)
node tool/sinh-noi-dung.cjs ..                         # sau khi sửa client/src/data/practiceContent.ts
```

| Phần | Nơi |
| --- | --- |
| Lõi chấm điểm Dart thuần | `app/lib/loi/phien_go.dart` - nhận cả văn bản ô nhập (hợp bộ gõ Telex/VNI), chấm theo từ đã chốt, WPM ròng, độ ổn định |
| Nội dung bài | `app/lib/loi/noi_dung_sinh.dart` - SINH từ `client/src/data/practiceContent.ts` (CI kiểm khớp) |
| Giao diện | `app/lib/giao_dien/` - màn gõ, chọn bài (5 loại x 4 mức x 3 thời lượng, chế độ dấu), tiến bộ (biểu đồ, 50 phiên) |
| Khung chung (chép từ game-kit, KHÔNG sửa) | `app/goi/tsumind_game_kit/` |
| CI | `.github/workflows/android.yml` - phân tích, test, APK tách ABI + AAB, kiểm quyền, tải ≤ 10 MiB |

## Chạy trong 5 phút (bản SPA cho vỏ máy tính)

Yêu cầu: Node >= 22, `gitleaks` (hook pre-commit bắt buộc), bash.

```bash
npm run prepare       # bật hook .githooks/pre-commit (một lần sau khi clone)
npm run dev           # http://127.0.0.1:4100/ - bản SPA desktop-web/, áp CSP của desktop-web/_headers
npm run kiem-tra      # cổng kiểm game: tham chiếu, CSP, nhận diện TsuMIND, tài sản bắt buộc, gitleaks
npm run check-standards   # cổng kiểm quy ước TsuMIND
npm run client:dev    # mã nguồn React/Vite trong client/ (cổng 5173)
npm run build         # npm ci + build client/ rồi chép bản build vào desktop-web/
```

## Cấu trúc

```
app/                 app Android (Flutter) - bản dùng chính
client/              mã nguồn React + Vite + Tailwind (client/public/shared/ đồng bộ từ tsumind-game-kit - đừng sửa tại đây)
desktop-web/         bản SPA cho vỏ máy tính (Tauri frontendDist); _headers giữ CSP khớp tauri.conf.json
src-tauri/           vỏ máy tính Tauri 2 - nạp nguyên desktop-web/, không lệnh IPC
packaging/           package.json khai báo gói (PACKAGING.md mục 3), tools/phat-hanh.sh, cong-khai/ (README repo công khai)
docs/                tài liệu riêng của repo
logs/                STATE.md, LOCKS.md, handover/ - phối hợp giữa các phiên
.standards/          bản sao CHỈ-ĐỌC bộ quy ước TsuMIND
tools/, .githooks/   công cụ + hook (đồng bộ từ tsumind-game-kit)
```

## Bản cài máy tính (Tauri 2)

Bản SPA `desktop-web/` (tách khỏi `web/` ở Phase G2 để gỡ được `web/` sau này), gói thành app cài đặt. Yêu cầu: Rust (rustup), Linux thêm
`libwebkit2gtk-4.1-dev librsvg2-dev patchelf`.

```bash
npm run desktop:dev       # cửa sổ app nạp http://127.0.0.1:4100 (chạy `npm run dev` song song)
npm run desktop:build     # bản cài Linux deb + rpm -> src-tauri/target/release/bundle/
```

- Cửa sổ không được gọi lệnh IPC nào (`src-tauri/capabilities/default.json` rỗng). CSP của app ghi trong
  `src-tauri/tauri.conf.json`, cùng nội dung với `desktop-web/_headers`, với `dangerousDisableAssetCspModification: true`:
  nếu để Tauri tự chèn nonce / hash vào CSP thì trên WebKitGTK bundle React (`<script type="module">`) KHÔNG chạy
  (màn hình trống). App không có IPC nên phần Tauri chèn không cần. Đừng bật `freezePrototype`. Liên kết ra ngoài (trang chủ TsuMIND, chân trang) mở bằng
  trình duyệt hệ thống.
- Tiến độ lưu `localStorage` trong thư mục dữ liệu app (`com.tsumind.luyengophim`). Từ bản 26.12.2601 định danh đổi thẳng từ
  `com.tsudev.luyengophim`, không chuyển dữ liệu cũ (chưa có người dùng thật - quyết định 26/12/2026). <!-- TMNC-EXCEPTION: nêu định danh cũ đã bỏ -->
- Windows / macOS / AppImage: workflow `Bản cài máy tính` (`.github/workflows/desktop.yml`, chạy tay hoặc khi đẩy
  nhãn `v*`), tải bản cài ở mục Artifacts kèm `SHA256SUMS-<hệ>`.
- Phát hành công khai (phương án A, phiếu `linux-packages` 20261112-01): Releases nằm ở repo CÔNG KHAI
  `TsuGameLabs/tsumind-luyen-go-phim-releases`, mã nguồn vẫn private. Quy trình: tăng phiên bản ở
  `src-tauri/tauri.conf.json` + `Cargo.toml`, merge vào main, chạy workflow `Bản cài máy tính` trên main, rồi
  `packaging/tools/phat-hanh.sh <run-id>` (chạy thử) và `... <run-id> --that` (công bố). Script kiểm SHA-256, đồng bộ
  README / LICENSE / `packaging/package.json` sang repo công khai, rồi tạo Release kèm `SHA256SUMS.txt`.
- Kho `pkg.tsudev.com` (repo `tsumind-org/linux-packages`) tự dựng deb / rpm từ `…-linux-x86-64.tar.gz`. Bản Linux <!-- TMNC-EXCEPTION: tên gói/kho đã phát hành, đổi ở B10/TM9 cùng bản cầu nối -->
  build trên ubuntu-22.04 (glibc 2.35). Kênh đã có gói thật mới chuyển từ `planned` sang `channels`.
- Phiên bản app theo `VERSIONING.md` (`{YY}.{M}.{DD}{NN}`) ghi ở `src-tauri/tauri.conf.json` và `src-tauri/Cargo.toml`.

## Phát hành

Không còn bản web để deploy: `luyen-go-phim.tsumind.com` / `.tsudev.com` chuyển 301 sang `https://game.tsumind.com/luyen-go-phim/` <!-- TMNC-EXCEPTION: nêu tên miền cũ đang chuyển hướng 301 -->
(Single Redirect, ADR-0003 game-kit; project Pages cũ giữ tối thiểu 12 tháng). APK: `tsumind-game-kit/docs/PHAT_HANH.md`; bản máy tính: `desktop.yml`. Phiên bản và CHANGELOG theo `.standards/docs/VERSIONING.md`.

Bảo mật: `SECURITY.md`. Ghi công: `NOTICE.md`. Giấy phép: `LICENSE`.
