import 'dart:math';

import 'package:flutter/services.dart';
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

/// Vùng vẽ nhỏ nhất của cửa sổ, khớp `kMinWidth`, `kMinHeight` trong `windows/runner/win32_window.cpp`.
const cuaSoNhoNhat = Size(640, 520);

/// App phát hành cho Android và Windows (ADR-0005 game-kit): mỗi test chạy ở cả hai nền tảng, trừ khi [nenTang] ghi rõ một.
void thu(String ten, WidgetTesterCallback f, {Set<TargetPlatform> nenTang = const {TargetPlatform.android, TargetPlatform.windows}}) =>
    testWidgets(ten, f, variant: TargetPlatformVariant(nenTang));

const chiAndroid = {TargetPlatform.android};
const chiWindows = {TargetPlatform.windows};

void main() {
  thu('màn chính: tên app, nút luyện, nút phụ', (t) async {
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManChinh()));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('Luyện Gõ Phím'), findsOneWidget);
    expect(find.text('Bắt đầu luyện'), findsOneWidget);
    expect(find.text('Chọn bài'), findsOneWidget);
    expect(find.text('Tiến bộ'), findsOneWidget);
  });

  thu('chọn bài: đổi loại, mức, thời lượng, chế độ dấu được lưu', (t) async {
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

  // Android: `enableSuggestions: false` hoặc kiểu mật khẩu/địa chỉ làm bàn phím tắt Telex/VNI.
  for (final loai in LoaiBai.values) {
    thu('ô gõ ${loai.name}: khai là ô văn bản thường để bộ gõ tiếng Việt hoạt động', (t) async {
      final n = noiDaXemHuongDan();
      TuyChon.cua(n).loai = loai;
      await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManGo(hatGiong: 1)));
      await t.pumpAndSettle();
      final o = t.testTextInput.setClientArgs!;
      expect(o['enableSuggestions'], isTrue);
      expect(o['obscureText'], isFalse);
      expect(o['autocorrect'], isFalse);
      expect((o['inputType'] as Map)['name'], loai == LoaiBai.ma ? 'TextInputType.multiline' : 'TextInputType.text');
      await t.pumpWidget(const SizedBox());
    });
  }

  thu('bộ gõ Telex đang soạn: chữ có dấu vào ô nguyên vẹn, app không ghi đè', (t) async {
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManGo(hatGiong: 1)));
    await t.pumpAndSettle();
    final oNhap = find.byKey(const ValueKey('o-nhap'));
    await t.showKeyboard(oNhap);
    for (final chu in const ['t', 'ti', 'tie', 'tiê', 'tiên', 'tiêng', 'tiếng']) {
      t.testTextInput.updateEditingValue(TextEditingValue(text: chu, selection: TextSelection.collapsed(offset: chu.length), composing: TextRange(start: 0, end: chu.length)));
      await t.pump();
      final v = t.widget<TextField>(oNhap).controller!.value;
      expect(v.text, chu);
      expect(v.composing, TextRange(start: 0, end: chu.length));
    }
    await t.pumpWidget(const SizedBox());
  });

  // Vùng thấy được: cửa sổ Windows nhỏ nhất, hoặc điện thoại nhỏ khi bàn phím ảo cao 260 đang mở.
  for (final (ten, nenTang, co, banPhimAo) in const [('cửa sổ nhỏ nhất', chiWindows, cuaSoNhoNhat, 0.0), ('bàn phím ảo mở', chiAndroid, Size(375, 667), 260.0)]) {
    thu('$ten, chữ 2,0: vẫn thấy dòng đang gõ và phím kế tiếp', nenTang: nenTang, (t) async {
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = co;
      if (banPhimAo > 0) {
        t.view.padding = const FakeViewPadding(top: 24);
        t.view.viewInsets = FakeViewPadding(bottom: banPhimAo);
      }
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
      // Ký tự đang gõ được tô nền vàng, nằm trong vùng thấy được, không mang kiểu chữ lỗi mặc định (gạch chân vàng).
      var thay = false;
      for (final e in find.byWidgetPredicate((w) => w is Text && w.textSpan != null).evaluate()) {
        (e.widget as Text).textSpan!.visitChildren((sp) {
          if (sp is TextSpan && sp.style?.backgroundColor == MauPhim.vang.$1) {
            thay = true;
            expect(sp.style?.decoration, isNot(TextDecoration.underline));
            expect(t.getRect(find.byWidget(e.widget)).bottom, lessThan(co.height - banPhimAo));
          }
          return true;
        });
      }
      expect(thay, isTrue);
      expect(t.getRect(find.byKey(const ValueKey('phim-101'))).bottom, lessThan(co.height - banPhimAo));
    });
  }

  thu('gõ hết thời gian: kết quả, lưu lịch sử và kỷ lục', (t) async {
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

  // Cửa sổ máy tính (trừ thanh tiêu đề): nhỏ nhất cho phép, mặc định, nửa màn hình, toàn màn. Android: điện thoại, máy tính bảng.
  // Cỡ chữ hệ thống 1,0/1,3/2,0; Sáng/Tối.
  for (final (ten, nenTang, co) in const [
    ('nhỏ nhất', chiWindows, cuaSoNhoNhat),
    ('mặc định', chiWindows, Size(1100, 720)),
    ('nửa màn Full HD', chiWindows, Size(960, 1040)),
    ('laptop', chiWindows, Size(1366, 728)),
    ('toàn màn Full HD', chiWindows, Size(1920, 1040)),
    ('điện thoại 4,7 inch', chiAndroid, Size(375, 667)),
    ('điện thoại 320', chiAndroid, Size(320, 568)),
    ('điện thoại dài', chiAndroid, Size(412, 915)),
    ('bảng dọc', chiAndroid, Size(800, 1280)),
    ('bảng ngang', chiAndroid, Size(1280, 800)),
  ]) {
    for (final chu in const [1.0, 1.3, 2.0]) {
      thu('không tràn: $ten, chữ $chu', nenTang: nenTang, (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = co;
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
          await expectLater(t, meetsGuideline(androidTapTargetGuideline));
          await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        }
      });
    }
  }

  thu('tiến bộ: bản đồ phím và nút luyện đúng phím hay sai', (t) async {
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

  thu('giảm chuyển động: màn chính hiện đủ ngay, không chờ hoạt ảnh', (t) async {
    final n = noiDaXemHuongDan();
    CaiDat(n, thongTinGame.id).giamChuyenDong = true;
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChinh()));
    await t.pump();
    await t.pump();
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  for (final (nenTang, co) in const [(chiWindows, cuaSoNhoNhat), (chiAndroid, Size(384, 592))]) {
    thu('màn ${co.width.toInt()}x${co.height.toInt()}: nút chính và nút phụ thấy ngay, không phải cuộn', nenTang: nenTang, (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = co;
      addTearDown(t.view.reset);
      await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManChinh()));
      await t.pumpAndSettle();
      expect(t.getRect(find.text('Tiến bộ')).bottom, lessThanOrEqualTo(co.height));
    });
  }

  thu('chỉ dùng bàn phím: Enter bắt đầu, F5 bài mới, Esc tạm dừng rồi gõ tiếp, Esc về màn chính', nenTang: chiWindows, (t) async {
    final n = noiDaXemHuongDan();
    final oNhap = find.byKey(const ValueKey('o-nhap'));
    String chu() => t.widget<TextField>(oNhap).controller!.text;
    bool coTieuDiem() => t.widget<TextField>(oNhap).focusNode!.hasFocus;
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChinh()));
    await t.pumpAndSettle();
    // Nút chính nhận tiêu điểm sẵn và có vòng viền cho biết Enter sẽ bấm nút nào.
    expect(find.byKey(const ValueKey('vien-tieu-diem')), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(oNhap, findsOneWidget);
    expect(coTieuDiem(), isTrue);

    expect(t.widget<GiuVan>(find.byType(GiuVan)).ban, isFalse, reason: 'chưa gõ thì không hoãn khoá cập nhật');
    await t.enterText(oNhap, 'abc');
    await t.pump();
    expect(t.widget<GiuVan>(find.byType(GiuVan)).ban, isTrue, reason: 'đang gõ');
    // Enter ở bài một dòng không làm mất tiêu điểm.
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pump();
    expect(coTieuDiem(), isTrue);

    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.text('Tạm dừng'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.text('Tạm dừng'), findsNothing);
    expect(chu(), 'abc');
    expect(coTieuDiem(), isTrue);
    // Con trỏ ở cuối, không bôi đen: phím kế tiếp nối vào chứ không xoá phần đã gõ.
    expect(t.widget<TextField>(oNhap).controller!.selection, const TextSelection.collapsed(offset: 3));

    await t.sendKeyEvent(LogicalKeyboardKey.f5);
    await t.pumpAndSettle();
    expect(chu(), '');
    expect(coTieuDiem(), isTrue);
    expect(TuyChon.cua(n).lichSu, isEmpty);

    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(oNhap, findsNothing);
    expect(find.text('Bắt đầu luyện'), findsOneWidget);
  });
}
