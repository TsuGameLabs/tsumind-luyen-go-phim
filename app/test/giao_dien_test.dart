import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:luyen_go_phim/giao_dien/man_go.dart';
import 'package:luyen_go_phim/giao_dien/man_phu.dart';
import 'package:luyen_go_phim/giao_dien/tuy_chon.dart';
import 'package:luyen_go_phim/loi/phien_go.dart';
import 'package:luyen_go_phim/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

NoiLuuBoNho noiDaXemHuongDan() {
  final n = NoiLuuBoNho();
  CaiDat(n, thongTinGame.id).daXemHuongDan = true;
  return n;
}

void main() {
  testWidgets('màn chính: tên app, nút luyện, nút phụ', (t) async {
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManChinh()));
    await t.pumpAndSettle();
    expect(find.text('Luyện Gõ Phím'), findsOneWidget);
    expect(find.text('Bắt đầu luyện'), findsOneWidget);
    expect(find.text('Chọn bài'), findsOneWidget);
    expect(find.text('Tiến bộ'), findsOneWidget);
  });

  testWidgets('chọn bài: đổi loại, mức, thời lượng, chế độ dấu được lưu', (t) async {
    final n = noiDaXemHuongDan();
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChonBai()));
    await t.pumpAndSettle();
    await t.tap(find.text('Câu'));
    await t.tap(find.text('Nâng cao'));
    await t.tap(find.text('30 giây'));
    await t.tap(find.text('Bắt buộc gõ dấu tiếng Việt'));
    await t.pumpAndSettle();
    final tc = TuyChon.cua(n);
    expect(tc.loai.name, 'cau');
    expect(tc.muc.name, 'nangCao');
    expect(tc.giay, 30);
    expect(tc.batBuocDau, isTrue);
  });

  testWidgets('gõ hết thời gian: kết quả, lưu lịch sử và kỷ lục', (t) async {
    final n = noiDaXemHuongDan();
    final tc = TuyChon.cua(n)..giay = 30;
    var gio = DateTime(2026, 12, 25, 8);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => ManGo(hatGiong: 1, bayGio: () => gio)));
    await t.pumpAndSettle();
    final mau = taoVanBan(tc.loai, tc.muc, giay: 30, ngauNhien: Random(1));
    await t.enterText(find.byKey(const ValueKey('o-nhap')), '${mau.substring(0, 39)}x');
    await t.pump();
    for (var i = 0; i < 160 && find.textContaining('Kết quả').evaluate().isEmpty; i++) {
      gio = gio.add(const Duration(milliseconds: 200));
      await t.pump(const Duration(milliseconds: 200));
    }
    await t.pumpAndSettle();
    expect(find.textContaining('Kết quả · Từ · Người mới'), findsOneWidget);
    expect(tc.lichSu, hasLength(1));
    expect(tc.lichSu.single.wpm, 16); // 39 ký tự đúng / 5 / 0,5 phút ≈ 15,6
    expect(tc.lichSu.single.chinhXac, closeTo(39 / 40, 1e-9));
    expect(SoKyLuc(n, thongTinGame.id).tot(oKyLuc(tc.loai, tc.muc))?.diem, 16);
  });
}
