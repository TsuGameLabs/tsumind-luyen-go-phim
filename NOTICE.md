# Ghi công và tài nguyên của bên thứ ba

- `desktop-web/shared/tokens.css`, `client/public/shared/tokens.css`: design token TsuMIND, bản sinh từ `tsumind-org/tsumind-standards` (`tokens/tokens.css`).
- `client/public/favicon*`, `apple-touch-icon.png`, `android-chrome-*`, `og-image.png` (và bản build trong `desktop-web/`):
  tài sản thương hiệu TsuMIND, sinh bởi `TsuGameLabs/tsumind-game-kit` (`tools/sinh-thuong-hieu.mjs`) từ bản đã qua dây
  chuyền chính thức `tsumind-org/tsumind` (`packages/brand/build-assets.js`). Chữ trên ảnh chia sẻ: phông Be Vietnam
  Pro (SIL Open Font License 1.1).
- `desktop-web/shared/tsumind-symbol-*.webp`: biểu tượng TsuMIND (chân trang, README), đồng bộ từ khung
  `TsuGameLabs/tsumind-game-kit` (`khung/web/shared/`).
- Mã nguồn ứng dụng phát triển từ dự án mã nguồn mở của Daniel-wambua, giấy phép MIT (xem `LICENSE`; giữ nguyên
  dòng bản quyền gốc khi phân phối). Phụ thuộc npm: xem `client/package-lock.json`.
