// Ảnh chụp app cho trang giới thiệu (Phase G2) - KHÔNG phải test CI (nằm ngoài test/).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:luyen_go_phim/giao_dien/man_go.dart';
import 'package:luyen_go_phim/giao_dien/man_phu.dart';
import 'package:luyen_go_phim/giao_dien/tuy_chon.dart';
import 'package:luyen_go_phim/loi/phien_go.dart';
import 'package:luyen_go_phim/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import 'phong_chup.dart';

void main() {
  setUpAll(napPhong);

  NoiLuuBoNho noi() {
    final n = NoiLuuBoNho();
    CaiDat(n, thongTinGame.id).daXemHuongDan = true;
    return n;
  }

  void manHinh(WidgetTester t) {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
  }

  testWidgets('1-man-chinh', (t) async {
    manHinh(t);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noi(), manDau: (_) => const ManChinh()));
    await t.pumpAndSettle();
    await choAnh(t);
    await expectLater(find.byType(UngDungGame), matchesGoldenFile('anh/1-man-chinh.png'));
  });

  testWidgets('2-dang-go', (t) async {
    manHinh(t);
    final n = noi();
    final tc = TuyChon.cua(n)
      ..loai = LoaiBai.cau
      ..giay = 60;
    var gio = DateTime(2026, 12, 25, 8);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => ManGo(hatGiong: 2, bayGio: () => gio)));
    await t.pumpAndSettle();
    final mau = taoVanBan(tc.loai, tc.muc, giay: 60, ngauNhien: Random(2));
    final go = '${mau.substring(0, 60)}x${mau.substring(61, 96)}';
    await t.enterText(find.byKey(const ValueKey('o-nhap')), go);
    for (var i = 0; i < 90; i++) {
      gio = gio.add(const Duration(milliseconds: 200));
      await t.pump(const Duration(milliseconds: 200));
    }
    await expectLater(find.byType(UngDungGame), matchesGoldenFile('anh/2-dang-go.png'));
  });

  testWidgets('3-tien-bo', (t) async {
    manHinh(t);
    final n = noi();
    final tc = TuyChon.cua(n);
    final r = Random(5);
    for (var i = 0; i < 16; i++) {
      tc.them(BanGhi(
        ngay: DateTime(2026, 12, 10 + i, 20),
        loai: LoaiBai.values[i % 3],
        muc: MucDo.moi,
        giay: 60,
        wpm: 14 + i + r.nextInt(5),
        chinhXac: 0.9 + i * 0.005,
      ));
    }
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManTienBo()));
    await t.pumpAndSettle();
    await expectLater(find.byType(UngDungGame), matchesGoldenFile('anh/3-tien-bo.png'));
  });
}
