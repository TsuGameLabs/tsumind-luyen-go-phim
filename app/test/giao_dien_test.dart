import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:luyen_go_phim/giao_dien/ban_phim.dart';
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
    expect(find.bySemanticsLabel('Luyện Gõ Phím'), findsOneWidget);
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
    await t.scrollUntilVisible(find.text('30 giây'), 80, scrollable: find.byType(Scrollable).first);
    await t.tap(find.text('30 giây'));
    await t.scrollUntilVisible(find.text('Bắt buộc gõ dấu tiếng Việt'), 80, scrollable: find.byType(Scrollable).first);
    await t.ensureVisible(find.text('Bắt buộc gõ dấu tiếng Việt'));
    await t.pumpAndSettle();
    await t.tap(find.text('Bắt buộc gõ dấu tiếng Việt'));
    await t.pumpAndSettle();
    final tc = TuyChon.cua(n);
    expect(tc.loai.name, 'cau');
    expect(tc.muc.name, 'nangCao');
    expect(tc.giay, 30);
    expect(tc.batBuocDau, isTrue);
  });

  testWidgets('bàn phím ảo mở, chữ 2,0: vẫn thấy dòng đang gõ và phím kế tiếp', (t) async {
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(375, 667);
    t.view.padding = const FakeViewPadding(top: 24);
    t.view.viewInsets = const FakeViewPadding(bottom: 260);
    t.platformDispatcher.textScaleFactorTestValue = 2;
    final n = noiDaXemHuongDan();
    final tc = TuyChon.cua(n);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManGo(hatGiong: 1)));
    await t.pumpAndSettle();
    final mau = taoVanBan(tc.loai, tc.muc, giay: tc.giay, ngauNhien: Random(1));
    // Gõ tới giữa bài, có một lỗi: vị trí đang gõ phải nằm trong vùng thấy được.
    await t.enterText(find.byKey(const ValueKey('o-nhap')), '${mau.substring(0, 100)}~');
    await t.pump();
    expect(t.takeException(), isNull);
    expect(find.bySemanticsLabel(RegExp('^Phím kế tiếp: ')), findsOneWidget);
    // Ký tự đang gõ được tô nền vàng, nằm trên bàn phím ảo, không mang kiểu chữ lỗi mặc định (gạch chân vàng).
    var thay = false;
    for (final e in find.byWidgetPredicate((w) => w is Text && w.textSpan != null).evaluate()) {
      (e.widget as Text).textSpan!.visitChildren((sp) {
        if (sp is TextSpan && sp.style?.backgroundColor == MauPhim.vang.$1) {
          thay = true;
          expect(sp.style?.decoration, isNot(TextDecoration.underline));
          expect(t.getRect(find.byWidget(e.widget)).bottom, lessThan(667 - 260));
        }
        return true;
      });
    }
    expect(thay, isTrue);
    expect(t.getRect(find.byKey(const ValueKey('phim-101'))).bottom, lessThan(667 - 260));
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

  // Cổng ADR-0002 mục 3.3: 4,7 inch, máy tính bảng dọc/ngang, cỡ chữ hệ thống 1,3 và 2,0, Sáng/Tối.
  for (final (ten, co) in const [('4,7 inch', Size(375, 667)), ('nhỏ 320', Size(320, 568)), ('dài', Size(412, 915)), ('bảng dọc', Size(800, 1280)), ('bảng ngang', Size(1280, 800))]) {
    for (final chu in const [1.0, 1.3, 2.0]) {
      testWidgets('không tràn: $ten, chữ $chu', (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = co;
        t.view.padding = const FakeViewPadding(top: 24, bottom: 24);
        t.platformDispatcher.textScaleFactorTestValue = chu;
        t.platformDispatcher.platformBrightnessTestValue = chu == 1.3 ? Brightness.dark : Brightness.light;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearAllTestValues);
        final n = noiDaXemHuongDan();
        await SoKyLuc(n, thongTinGame.id).ghi(0, KetQuaLuot(diem: 1234, sao: 2, giay: 65, luot: 7, ngay: DateTime(2026)));
        for (final man in <Widget>[const ManChinh(), const ManChonBai(), const ManTienBo(), const ManGo(hatGiong: 1)]) {
          await t.pumpWidget(UngDungGame(key: UniqueKey(), thongTin: thongTinGame, noi: n, manDau: (_) => man));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: '${man.runtimeType}');
          // Màn 320 dp nhỏ hơn mức hỗ trợ (4,7 inch): chỉ cần không tràn.
          if (co.width >= 360) await expectLater(t, meetsGuideline(androidTapTargetGuideline));
          await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        }
      });
    }
  }

  testWidgets('tiến bộ: bản đồ phím và nút luyện đúng phím hay sai', (t) async {
    final n = noiDaXemHuongDan();
    TuyChon.cua(n).them(
      BanGhi(ngay: DateTime(2026), loai: LoaiBai.cau, muc: MucDo.moi, giay: 60, wpm: 20, chinhXac: 0.9),
      phim: {'k'.codeUnitAt(0): (20, 6), 'a'.codeUnitAt(0): (40, 0)},
    );
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManTienBo()));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Luyện phím hay sai: K'), 200);
    expect(find.bySemanticsLabel('Bản đồ phím. Phím hay sai: K'), findsOneWidget);
    await t.ensureVisible(find.text('Luyện phím hay sai: K'));
    await t.pumpAndSettle();
    await t.tap(find.text('Luyện phím hay sai: K'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const ValueKey('o-nhap')), findsOneWidget);
    expect(TuyChon.cua(n).loai, LoaiBai.phimSai);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('giảm chuyển động: màn chính hiện đủ ngay, không chờ hoạt ảnh', (t) async {
    final n = noiDaXemHuongDan();
    CaiDat(n, thongTinGame.id).giamChuyenDong = true;
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChinh()));
    await t.pump();
    await t.pump();
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('màn 384x592: nút chơi thấy ngay, không phải cuộn', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(384, 592);
    t.view.padding = const FakeViewPadding(top: 24);
    addTearDown(t.view.reset);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManChinh()));
    await t.pumpAndSettle();
    expect(t.getRect(find.text('Tiến bộ')).bottom, lessThanOrEqualTo(592));
  });
}
