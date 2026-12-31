# Luyện Gõ Phím - bản phát hành

Repo này **chỉ chứa bản phát hành** (Releases) của Luyện Gõ Phím, một sản phẩm của [TsuMIND](https://game.tsumind.com/luyen-go-phim/).
Mã nguồn được phát triển ở repo riêng. Mọi tệp ở đây sinh tự động, đừng mở PR sửa tay.

- Giới thiệu và tải app: https://game.tsumind.com/luyen-go-phim/
- Luyện gõ phím trên máy tính: đo WPM, độ chính xác, theo dõi tiến bộ. Dữ liệu chỉ nằm trên máy của bạn; app chỉ nối mạng để kiểm và
  tải bản mới.

## Tải về

Vào mục [Releases](../../releases), chọn bản mới nhất từ `v1.2.0`:

| Nền tảng | Tệp |
| --- | --- |
| Windows 10 và 11, 64-bit | `tsumind-luyen-go-phim_<phiên bản>_windows-x64-setup.exe` |

Bộ cài không cần quyền quản trị. Tệp chưa có chữ ký số Authenticode nên Windows SmartScreen có thể cảnh báo; hãy kiểm SHA-256 như bên dưới
trước khi chạy.

Từ `v1.2.0`, Luyện Gõ Phím chỉ có bản Windows. Các bản cũ hơn cho nền tảng khác vẫn ở Releases nhưng không còn được cập nhật.

## Kiểm tra tệp tải về

Mỗi bản phát hành có `SHA256SUMS.txt`. Mở PowerShell ở thư mục chứa tệp vừa tải rồi so kết quả với dòng cùng tên tệp:

```powershell
Get-FileHash .\tsumind-luyen-go-phim_*_windows-x64-setup.exe -Algorithm SHA256
```

## Bảo mật và giấy phép

Báo lỗ hổng bảo mật qua mục Quyền riêng tư / Liên hệ ở https://game.tsumind.com/luyen-go-phim/. Đừng đăng chi tiết lỗ hổng công khai.

Giấy phép: [MIT](LICENSE).
