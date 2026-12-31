// Ảnh chụp app Windows cho trang giới thiệu, cửa sổ 1200x800 - không phải test (nằm ngoài test/).
// Bản dùng trên trang lấy từ windows.yml (artifact luyen-go-phim-anh-trang): vẽ trên Windows bằng phông Segoe UI thật.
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

/// Thống kê phím mẫu: phần lớn vững, Y và K hay sai, vài phím chưa gõ.
final phimMau = <int, (int, int)>{
  for (final (i, c) in 'qertyuiopasdghklxcvbnm'.codeUnits.indexed) c: (90, i % 5 == 4 ? 5 : i % 3),
  'y'.codeUnitAt(0): (60, 11),
  'k'.codeUnitAt(0): (50, 7),
};

final windows = TargetPlatformVariant.only(TargetPlatform.windows);

void main() {
  setUpAll(napPhong);

  NoiLuuBoNho noi() {
    final n = NoiLuuBoNho();
    CaiDat(n, thongTinGame.id).daXemHuongDan = true;
    return n;
  }

  void manHinh(WidgetTester t) {
    t.view.physicalSize = const Size(1200, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  testWidgets('1-man-chinh', (t) async {
    manHinh(t);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noi(), manDau: (_) => const ManChinh()));
    await t.pumpAndSettle();
    await choAnh(t);
    await chup(t, 'anh/1-man-chinh.png');
  }, variant: windows);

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
    final go = '${mau.substring(0, 62)}x${mau.substring(63, 96)}';
    await t.enterText(find.byKey(const ValueKey('o-nhap')), go);
    for (var i = 0; i < 90; i++) {
      gio = gio.add(const Duration(milliseconds: 200));
      await t.pump(const Duration(milliseconds: 200));
    }
    await chup(t, 'anh/2-dang-go.png');
  }, variant: windows);

  testWidgets('3-tien-bo-ban-do-phim', (t) async {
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
      ), phim: i == 0 ? phimMau : const {});
    }
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManTienBo()));
    await t.pumpAndSettle();
    await chup(t, 'anh/3-tien-bo-ban-do-phim.png');
  }, variant: windows);

  testWidgets('4-chon-bai', (t) async {
    manHinh(t);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noi(), manDau: (_) => const ManChonBai()));
    await t.pumpAndSettle();
    await choAnh(t);
    await chup(t, 'anh/4-chon-bai.png');
  }, variant: windows);

  // Ảnh rà soát (không đưa lên trang): Tối, cỡ chữ lớn, cửa sổ nhỏ nhất, màn rộng.
  Future<void> raSoat(WidgetTester t, String ten, Widget man, {bool toi = false, Size co = const Size(1200, 800), double chu = 1}) async {
    t.view.physicalSize = co;
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = chu;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    final n = noi();
    CaiDat(n, thongTinGame.id).cheDoSang = toi ? CheDoSang.toi : CheDoSang.sang;
    for (var i = 0; i < 3; i++) {
      await SoKyLuc(n, thongTinGame.id).ghi(i, KetQuaLuot(diem: 320 - i * 40, sao: 3 - i, giay: 65, luot: 9, ngay: DateTime(2026, 12, 27)));
    }
    TuyChon.cua(n).them(BanGhi(ngay: DateTime(2026, 12, 27), loai: LoaiBai.cau, muc: MucDo.moi, giay: 60, wpm: 24, chinhXac: 0.95), phim: phimMau);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => man));
    await t.pumpAndSettle();
    await choAnh(t);
    await chup(t, 'anh/ra-soat/$ten.png');
  }

  testWidgets('rs chinh-toi', (t) => raSoat(t, 'chinh-toi', const ManChinh(), toi: true), variant: windows);
  testWidgets('rs chinh-chu-2', (t) => raSoat(t, 'chinh-chu-2', const ManChinh(), co: const Size(640, 520), chu: 2), variant: windows);
  testWidgets('rs chinh-nho', (t) => raSoat(t, 'chinh-nho', const ManChinh(), co: const Size(640, 520)), variant: windows);
  testWidgets('rs go-rong', (t) => raSoat(t, 'go-rong', const ManGo(hatGiong: 1), co: const Size(1920, 1080)), variant: windows);
  testWidgets('rs go-nho', (t) => raSoat(t, 'go-nho', const ManGo(hatGiong: 1), co: const Size(640, 520)), variant: windows);
  testWidgets('rs chon', (t) => raSoat(t, 'chon', const ManChonBai()), variant: windows);
  testWidgets('rs chon-toi-chu-2', (t) => raSoat(t, 'chon-toi-chu-2', const ManChonBai(), toi: true, chu: 2), variant: windows);
  testWidgets('rs go-toi', (t) => raSoat(t, 'go-toi', const ManGo(hatGiong: 1), toi: true), variant: windows);
  testWidgets('rs tien-bo-toi', (t) => raSoat(t, 'tien-bo-toi', const ManTienBo(), toi: true), variant: windows);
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
