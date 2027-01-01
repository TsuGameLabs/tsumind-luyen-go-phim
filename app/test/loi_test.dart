import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:luyen_go_phim/loi/noi_dung_sinh.dart';
import 'package:luyen_go_phim/loi/phien_go.dart';

void main() {
  test('bảng bỏ dấu đủ cặp và đúng', () {
    expect('ắ'.codeUnits.map(boDau), 'a'.codeUnits);
    expect('Ố'.codeUnits.map(boDau), 'o'.codeUnits);
    expect('đ'.codeUnits.map(boDau), 'd'.codeUnits);
    expect('Ữ'.codeUnits.map(boDau), 'u'.codeUnits);
    expect('ỹ'.codeUnits.map(boDau), 'y'.codeUnits);
    expect('B'.codeUnits.map(boDau), 'b'.codeUnits);
    // Mọi chữ có dấu trong nội dung bài đều về chữ cái Latin thường.
    final tatCa = vanBanLuyen.values.expand((m) => m.values).join();
    for (final ma in tatCa.codeUnits) {
      final b = boDau(ma);
      if (ma > 0x7F) expect(b, lessThan(0x80), reason: 'thiếu "${String.fromCharCode(ma)}" trong bảng bỏ dấu');
    }
  });

  test('gõ đúng hết: 100% chính xác, xong khi gõ hết bài', () {
    final p = PhienGo(mau: 'tôi đi học', giay: 60);
    for (var i = 1; i <= p.mau.length; i++) {
      p.capNhat(p.mau.substring(0, i));
    }
    expect(p.xong, isTrue);
    expect(p.soLoi, 0);
    expect(p.chinhXac, 1);
  });

  test('mặc định: không dấu, không phân biệt hoa thường vẫn đúng (như bản web)', () {
    final p = PhienGo(mau: 'Tôi đi học ', giay: 60)..capNhat('toi di hoc ');
    expect(p.soLoi, 0);
    expect(p.soDung, p.mau.length);
  });

  test('bắt buộc dấu: thiếu dấu là lỗi', () {
    final p = PhienGo(mau: 'tôi đi ', giay: 60, batBuocDau: true)..capNhat('toi di ');
    expect(p.soLoi, 2);
  });

  test('dấu cách phải đúng chỗ, kể cả ở chế độ lỏng', () {
    final p = PhienGo(mau: 'ab cd ', giay: 60)..capNhat('abxcd ');
    expect(p.soLoi, 1);
  });

  test('bộ gõ sửa dấu chữ trong từ đang gõ: không tính lỗi oan', () {
    final p = PhienGo(mau: 'tối nay ', giay: 60, batBuocDau: true);
    // Telex: t, o, o -> tô, i -> tôi, s -> tối (bộ gõ thay cả từ), rồi dấu cách.
    for (final s in ['t', 'to', 'tô', 'tôi', 'tối', 'tối ']) {
      p.capNhat(s);
    }
    expect(p.soLoi, 0);
    expect(p.chinhXac, 1);
  });

  test('phần đang soạn của bộ gõ không bị chốt', () {
    final p = PhienGo(mau: 'a b ', giay: 60, batBuocDau: true)..capNhat('a x', batDauSoan: 2);
    expect(p.soLoi, 0);
    p.capNhat('a b ');
    expect(p.soLoi, 0);
  });

  test('sai rồi xoá sửa: lỗi đã chấm vẫn giữ, không chấm lại phần đã chấm', () {
    final p = PhienGo(mau: 'ab cd ', giay: 60)..capNhat('ax ');
    expect(p.soLoi, 1);
    p
      ..capNhat('a')
      ..capNhat('ab ');
    expect(p.soLoi, 1);
    expect(p.soDung, 3);
  });

  test('WPM ròng: ký tự đúng / 5 / phút; đồng hồ chỉ chạy sau ký tự đầu', () {
    final p = PhienGo(mau: 'a' * 200, giay: 60);
    p.troiThoiGian(5000);
    expect(p.msDaChoi, 0);
    p.capNhat('a' * 50);
    p.troiThoiGian(30000);
    expect(p.wpm, 20); // 50/5 = 10 từ trong nửa phút
    expect(p.wpmTheoGiay, hasLength(30));
  });

  test('hết giờ: chấm nốt phần đã gõ, kết thúc, không nhận thêm', () {
    final p = PhienGo(mau: 'abc def', giay: 30)..capNhat('abx');
    p.troiThoiGian(30000);
    expect(p.xong, isTrue);
    expect(p.soLoi, 1);
    p.capNhat('abc def');
    expect(p.go, 'abx');
  });

  test('không cho gõ vượt bài', () {
    final p = PhienGo(mau: 'ab', giay: 30)..capNhat('abcdef');
    expect(p.go, 'ab');
    expect(p.xong, isTrue);
  });

  // Mốc của từng nền tảng: 2 sao ở mức mới, 3 sao ở mức mới.
  for (final (mayTinh, hai, ba) in const [(true, 20, 30), (false, 15, 23)]) {
    final noi = mayTinh ? 'máy tính' : 'điện thoại';
    test('sao theo chính xác và WPM mục tiêu của mức, $noi', () {
      int sao(int wpm, double cx, [MucDo muc = MucDo.moi]) => tinhSao(wpm: wpm, chinhXac: cx, muc: muc, mayTinh: mayTinh);
      expect(sao(10, 0.85), 0);
      expect(sao(10, 0.92), 1);
      expect(sao(hai - 1, 0.96), 1);
      expect(sao(hai, 0.96), 2);
      expect(sao(ba - 1, 0.99), 2);
      expect(sao(ba, 0.99), 3);
      expect(sao(ba - 1, 0.99, MucDo.chuyenNghiep), 1);
    });

    test('mốc sao kế tiếp khớp cách tính sao, đủ ba sao thì không còn mốc, $noi', () {
      expect(mocSaoToi(1, MucDo.moi, mayTinh: mayTinh), ('2 sao', '≥ 95% và ≥ $hai WPM'));
      expect(mocSaoToi(2, MucDo.moi, mayTinh: mayTinh), ('3 sao', '≥ 98% và ≥ $ba WPM'));
      expect(mocSaoToi(3, MucDo.moi, mayTinh: mayTinh), isNull);
    });
  }

  test('văn bản bài đủ dài cho mọi loại, mức, thời lượng; code bỏ thụt lề', () {
    for (final l in LoaiBai.values) {
      for (final m in MucDo.values) {
        for (final g in thoiLuongCho) {
          final vb = taoVanBan(l, m, giay: g, ngauNhien: Random(1));
          expect(vb.length, greaterThanOrEqualTo(max(400, g * 15)));
          if (l == LoaiBai.ma) expect(vb.split('\n').every((d) => d == d.trimLeft() && d.isNotEmpty), isTrue);
        }
      }
    }
    expect(dsSach, hasLength(4));
  });

  test('Unicode tổ hợp: gộp thành chữ dựng sẵn, vị trí chấm không lệch', () {
    expect(gopDau('tie\u0302\u0301ng Vie\u0323\u0302t U\u031B\u0301ng'), 'tiếng Việt Ứng');
    expect(gopDau('tiếng Việt'), 'tiếng Việt');
    expect(gopDau('\u0301x'), '\u0301x');
    final p = PhienGo(mau: 'tiếng Việt nam', giay: 30, batBuocDau: true);
    p.capNhat('tie\u0302\u0301ng Vie\u0323\u0302', batDauSoan: 8);
    expect(p.go, 'tiếng Việ');
    p.capNhat('tie\u0302\u0301ng Vie\u0323\u0302t ');
    expect((p.soLoi, p.chinhXac, p.go.length), (0, 1.0, 11));
  });

  test('ổn định 100 khi WPM đều', () {
    final p = PhienGo(mau: 'a' * 2000, giay: 60);
    for (var s = 1; s <= 20; s++) {
      p.capNhat('a' * (s * 5));
      p.troiThoiGian(1000);
    }
    expect(p.onDinh, greaterThanOrEqualTo(90));
  });

  test('câu: không lặp câu nào trước khi dùng hết danh sách, mỗi lần ra bài một khác', () {
    for (final (khoa, muc) in const [('beginner', MucDo.moi), ('intermediate', MucDo.trungCap), ('advanced', MucDo.nangCao), ('professional', MucDo.chuyenNghiep)]) {
      final vb = taoVanBan(LoaiBai.cau, muc, giay: 30, ngauNhien: Random(1));
      for (final c in vanBanLuyen['sentences']![khoa]!) {
        expect(c.allMatches(vb).length, lessThanOrEqualTo(1), reason: c);
      }
    }
    expect(taoVanBan(LoaiBai.cau, MucDo.moi, giay: 30, ngauNhien: Random(1)), isNot(taoVanBan(LoaiBai.cau, MucDo.moi, giay: 30, ngauNhien: Random(2))));
  });

  test('thống kê phím: bỏ dấu, đếm sai, tìm phím hay sai, ra bài đúng phím', () {
    final d = 'd'.codeUnitAt(0);
    final p = PhienGo(mau: 'đi đi đi gà gà ', giay: 30)..capNhat('di xi xi ga ga ');
    expect(p.theoPhim[d], (3, 2));
    expect(p.theoPhim['g'.codeUnitAt(0)], (2, 0));
    expect(phimHaySai(p.theoPhim, toiThieu: 2), [d]);
    expect(phimHaySai(p.theoPhim), isEmpty, reason: 'chưa gõ đủ nhiều');
    final vb = taoVanBan(LoaiBai.phimSai, MucDo.moi, giay: 60, ngauNhien: Random(1), phimYeu: [d]);
    for (final t in vb.split(' ')) {
      expect(t.codeUnits.map(boDau), contains(d), reason: t);
    }
  });
}
