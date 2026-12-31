import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import 'giao_dien/man_phu.dart';

// Mã ứng dụng phát triển từ dự án mã nguồn mở của Daniel-wambua (giấy phép MIT) - xem LICENSE và NOTICE.md ở gốc repo.

const thongTinGame = ThongTinGame(
  id: 'luyen-go-phim',
  ten: 'Luyện Gõ Phím',
  moTa: 'Luyện gõ phím trên máy tính và điện thoại, không cần mạng: đo WPM, độ chính xác, độ ổn định và theo dõi tiến bộ.',
  phienBan: '1.2.0',
  logo: 'assets/logo.png',
  mauNhan: Color(0xFF1B4F8F),
  trangWeb: 'game.tsumind.com/luyen-go-phim/',
  cachChoi: [
    ('Gõ theo văn bản mẫu', 'Gõ vào ô nhập đúng văn bản phía trên. Hàng phím cho biết phím kế tiếp (vàng) và phím gõ sai (đỏ). Đồng hồ chạy từ ký tự đầu tiên.', Icons.keyboard_rounded),
    ('Chấm theo từ', 'Mỗi từ được chấm khi bạn gõ dấu cách sau nó, nên bộ gõ Telex/VNI sửa dấu không bị tính lỗi oan. Mặc định không bắt buộc gõ dấu.', Icons.spellcheck_rounded),
    ('WPM và tiến bộ', 'WPM = số ký tự đúng chia 5 mỗi phút. Ưu tiên chính xác trước, tốc độ sẽ tăng dần. Xem biểu đồ ở mục Tiến bộ.', Icons.insights_rounded),
    ('Luyện phím hay sai', 'App ghi lại phím nào bạn gõ sai nhiều. Mở Tiến bộ để xem bản đồ phím và luyện riêng các phím đó.', Icons.gps_fixed_rounded),
    ('Phím tắt trên bàn phím rời', 'Enter: bắt đầu bài. Esc: tạm dừng khi đang gõ, quay lại ở các màn khác. F5 hoặc Ctrl+R: làm bài mới ngay. Tab: chuyển giữa các nút.', Icons.keyboard_command_key_rounded),
  ],
);

Future<void> main() => chayGame(thongTin: thongTinGame, manDau: (_) => const ManChinh());
