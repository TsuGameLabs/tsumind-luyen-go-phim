// Ảnh chụp app cho trang giới thiệu - không phải test (nằm ngoài test/). Hai bộ: điện thoại Android (`1-man-chinh.png`…, 1080x2340)
// và cửa sổ Windows 1200x800 (`windows-1-man-chinh.png`…). Bộ Windows dùng trên trang lấy từ windows.yml (artifact
// luyen-go-phim-anh-trang): vẽ bằng phông Segoe UI thật.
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

const haiNenTang = TargetPlatformVariant({TargetPlatform.android, TargetPlatform.windows});

/// Tên tệp ảnh: bộ Windows thêm tiền tố.
String tepAnh(String ten) => 'anh/${laWindows ? 'windows-' : ''}$ten.png';

void main() {
  setUpAll(napPhong);

  NoiLuuBoNho noi() {
    final n = NoiLuuBoNho();
    CaiDat(n, thongTinGame.id).daXemHuongDan = true;
    return n;
  }

  void manHinh(WidgetTester t) {
    t.view.physicalSize = laWindows ? const Size(1200, 800) : const Size(1080, 2340);
    t.view.devicePixelRatio = laWindows ? 1 : 2.625;
    addTearDown(t.view.reset);
  }

  testWidgets('1-man-chinh', (t) async {
    manHinh(t);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noi(), manDau: (_) => const ManChinh()));
    await t.pumpAndSettle();
    await choAnh(t);
    await chup(t, tepAnh('1-man-chinh'));
  }, variant: haiNenTang);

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
    await chup(t, tepAnh('2-dang-go'));
  }, variant: haiNenTang);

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
    await chup(t, tepAnh('3-tien-bo-ban-do-phim'));
  }, variant: haiNenTang);

  testWidgets('4-chon-bai', (t) async {
    manHinh(t);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noi(), manDau: (_) => const ManChonBai()));
    await t.pumpAndSettle();
    await choAnh(t);
    await chup(t, tepAnh('4-chon-bai'));
  }, variant: haiNenTang);

  // Ảnh rà soát (không đưa lên trang): Tối, cỡ chữ lớn, màn nhỏ nhất, màn rộng.
  Future<void> raSoat(WidgetTester t, String ten, Widget man, {bool toi = false, Size? co, double chu = 1}) async {
    manHinh(t);
    if (co != null) {
      t.view.physicalSize = co;
      t.view.devicePixelRatio = 1;
    }
    if (!laWindows) t.view.padding = FakeViewPadding(top: 24 * t.view.devicePixelRatio, bottom: 24 * t.view.devicePixelRatio);
    t.platformDispatcher.textScaleFactorTestValue = chu;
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
    await chup(t, tepAnh('ra-soat/$ten').replaceFirst('windows-ra-soat/', 'ra-soat/windows-'));
  }

  Size nho() => laWindows ? const Size(640, 520) : const Size(320, 568);
  Size rong() => laWindows ? const Size(1920, 1080) : const Size(1280, 800);
  testWidgets('rs chinh-toi', (t) => raSoat(t, 'chinh-toi', const ManChinh(), toi: true), variant: haiNenTang);
  testWidgets('rs chinh-chu-2', (t) => raSoat(t, 'chinh-chu-2', const ManChinh(), co: nho(), chu: 2), variant: haiNenTang);
  testWidgets('rs chinh-nho', (t) => raSoat(t, 'chinh-nho', const ManChinh(), co: nho()), variant: haiNenTang);
  testWidgets('rs chinh-rong', (t) => raSoat(t, 'chinh-rong', const ManChinh(), co: rong()), variant: haiNenTang);
  testWidgets('rs go-rong', (t) => raSoat(t, 'go-rong', const ManGo(hatGiong: 1), co: rong()), variant: haiNenTang);
  testWidgets('rs go-nho', (t) => raSoat(t, 'go-nho', const ManGo(hatGiong: 1), co: nho()), variant: haiNenTang);
  testWidgets('rs chon', (t) => raSoat(t, 'chon', const ManChonBai()), variant: haiNenTang);
  testWidgets('rs chon-toi-chu-2', (t) => raSoat(t, 'chon-toi-chu-2', const ManChonBai(), toi: true, chu: 2), variant: haiNenTang);
  testWidgets('rs go-toi', (t) => raSoat(t, 'go-toi', const ManGo(hatGiong: 1), toi: true), variant: haiNenTang);
  testWidgets('rs tien-bo-toi', (t) => raSoat(t, 'tien-bo-toi', const ManTienBo(), toi: true), variant: haiNenTang);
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
