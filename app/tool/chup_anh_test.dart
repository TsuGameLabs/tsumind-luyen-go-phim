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
    await chup(t, 'anh/1-man-chinh.png');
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
    await chup(t, 'anh/2-dang-go.png');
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
    await chup(t, 'anh/3-tien-bo.png');
  });

  // Ảnh rà soát (không đưa lên trang): Tối, cỡ chữ lớn, màn nhỏ, máy tính bảng ngang.
  Future<void> raSoat(WidgetTester t, String ten, Widget man, {bool toi = false, Size co = const Size(1080, 2340), double dpr = 2.625, double chu = 1}) async {
    t.view.physicalSize = co;
    t.view.devicePixelRatio = dpr;
    t.view.padding = FakeViewPadding(top: 24 * dpr, bottom: 24 * dpr);
    t.platformDispatcher.textScaleFactorTestValue = chu;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    final n = noi();
    CaiDat(n, thongTinGame.id).cheDoSang = toi ? CheDoSang.toi : CheDoSang.sang;
    for (var i = 0; i < 3; i++) {
      await SoKyLuc(n, thongTinGame.id).ghi(i, KetQuaLuot(diem: 320 - i * 40, sao: 3 - i, giay: 65, luot: 9, ngay: DateTime(2026, 12, 27)));
    }
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => man));
    await t.pumpAndSettle();
    await choAnh(t);
    await chup(t, 'anh/ra-soat/$ten.png');
  }

  testWidgets('rs chinh-toi', (t) => raSoat(t, 'chinh-toi', const ManChinh(), toi: true));
  testWidgets('rs chinh-chu-2', (t) => raSoat(t, 'chinh-chu-2', const ManChinh(), co: const Size(750, 1334), dpr: 2, chu: 2));
  testWidgets('rs chinh-ngang', (t) => raSoat(t, 'chinh-ngang', const ManChinh(), co: const Size(1280, 800), dpr: 1));
  testWidgets('rs chon', (t) => raSoat(t, 'chon', const ManChonBai()));
  testWidgets('rs chon-toi-chu-2', (t) => raSoat(t, 'chon-toi-chu-2', const ManChonBai(), toi: true, chu: 2));
  testWidgets('rs go-toi', (t) => raSoat(t, 'go-toi', const ManGo(hatGiong: 1), toi: true));
}

/// Chụp có bóng đổ thật (flutter test mặc định vẽ bóng thành khối đen).
Future<void> chup(WidgetTester t, String tep) async {
  debugDisableShadows = false;
  void veLai(RenderObject o) {
    o.markNeedsPaint();
    o.visitChildren(veLai);
  }

  veLai(t.binding.renderViews.first);
  await t.pump();
  await expectLater(find.byType(UngDungGame), matchesGoldenFile(tep));
  debugDisableShadows = true;
}
