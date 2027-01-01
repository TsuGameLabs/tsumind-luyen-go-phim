/// Một phiên luyện gõ - Dart thuần, không phụ thuộc Flutter.
///
/// Nhận TOÀN BỘ văn bản đang có trong ô nhập sau mỗi thay đổi (không nghe từng phím), vì bộ gõ tiếng Việt (Telex/VNI: UniKey,
/// EVKey, bộ gõ của Windows, bàn phím ảo của điện thoại) sửa lại chữ trước đó: "toi" + "s" thành "tói", "tooi" thành "tôi". Vì vậy một ký tự chỉ được CHẤM khi từ
/// chứa nó đã chốt (người dùng gõ dấu cách/xuống dòng sau nó), và không chấm phần đang soạn của bộ gõ.
///
/// Chấm như bản web cũ (`client/src/components/TypingTest`, nay trong lịch sử git) mặc định: bỏ dấu, không phân biệt hoa thường; dấu cách và xuống dòng
/// phải đúng. Chế độ "bắt buộc gõ dấu" so khớp nguyên ký tự.
library;

import 'dart:math';

import 'noi_dung_sinh.dart';

enum LoaiBai { tu, cau, doanVan, ma, sach, phimSai }

enum MucDo { moi, trungCap, nangCao, chuyenNghiep }

const tenLoaiBai = {LoaiBai.tu: 'Từ', LoaiBai.cau: 'Câu', LoaiBai.doanVan: 'Đoạn văn', LoaiBai.ma: 'Code', LoaiBai.sach: 'Sách', LoaiBai.phimSai: 'Phím hay sai'};
const tenMucDo = {MucDo.moi: 'Người mới', MucDo.trungCap: 'Trung cấp', MucDo.nangCao: 'Nâng cao', MucDo.chuyenNghiep: 'Chuyên nghiệp'};
const _khoaLoai = {LoaiBai.tu: 'words', LoaiBai.cau: 'sentences', LoaiBai.doanVan: 'paragraphs', LoaiBai.ma: 'code'};
const _khoaMuc = {MucDo.moi: 'beginner', MucDo.trungCap: 'intermediate', MucDo.nangCao: 'advanced', MucDo.chuyenNghiep: 'professional'};
const thoiLuongCho = [30, 60, 120];

/// WPM mục tiêu cho 2 sao theo mức, gõ tiếng Việt; 3 sao cần gấp rưỡi. Gõ trên điện thoại chậm hơn bàn phím máy tính nên mốc thấp hơn.
const wpmMayTinh = {MucDo.moi: 20, MucDo.trungCap: 30, MucDo.nangCao: 40, MucDo.chuyenNghiep: 55};
const wpmDienThoai = {MucDo.moi: 15, MucDo.trungCap: 20, MucDo.nangCao: 25, MucDo.chuyenNghiep: 30};

/// Sao: chính xác ≥ 90% một sao; ≥ 95% và đạt WPM mục tiêu hai sao; ≥ 98% và gấp rưỡi mục tiêu ba sao.
int tinhSao({required int wpm, required double chinhXac, required MucDo muc, required bool mayTinh}) {
  final t = (mayTinh ? wpmMayTinh : wpmDienThoai)[muc]!;
  if (chinhXac >= 0.98 && wpm >= (t * 1.5).ceil()) return 3;
  if (chinhXac >= 0.95 && wpm >= t) return 2;
  return chinhXac >= 0.9 && wpm > 0 ? 1 : 0;
}

/// Mốc sao kế tiếp để hiện ở hộp kết quả; đã đủ ba sao thì không còn mốc.
(String, String)? mocSaoToi(int sao, MucDo muc, {required bool mayTinh}) {
  final t = (mayTinh ? wpmMayTinh : wpmDienThoai)[muc]!;
  if (sao >= 3) return null;
  return sao == 2 ? ('3 sao', '≥ 98% và ≥ ${(t * 1.5).ceil()} WPM') : ('2 sao', '≥ 95% và ≥ $t WPM');
}

const _coDau = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ'
    'ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ';
const _khongDau = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd'
    'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
final _bangBoDau = {for (var i = 0; i < _coDau.length; i++) _coDau.codeUnitAt(i): _khongDau.codeUnitAt(i)};

/// Ký tự về dạng so khớp lỏng: bỏ dấu tiếng Việt, chữ thường.
int boDau(int ma) {
  final b = _bangBoDau[ma];
  if (b != null) return b;
  return (ma >= 0x41 && ma <= 0x5A) ? ma + 32 : ma;
}

/// Mỗi hàng: nguyên âm không thanh rồi năm thanh theo thứ tự của [_thanh].
const _hangThanh = ['aàáạảã', 'âầấậẩẫ', 'ăằắặẳẵ', 'eèéẹẻẽ', 'êềếệểễ', 'iìíịỉĩ', 'oòóọỏõ', 'ôồốộổỗ', 'ơờớợởỡ', 'uùúụủũ', 'ưừứựửữ', 'yỳýỵỷỹ'];
const _thanh = [0x300, 0x301, 0x323, 0x309, 0x303]; // huyền, sắc, nặng, hỏi, ngã
const _mu = [('a', 0x302, 'â'), ('a', 0x306, 'ă'), ('e', 0x302, 'ê'), ('o', 0x302, 'ô'), ('o', 0x31B, 'ơ'), ('u', 0x31B, 'ư')];

/// (chữ dựng sẵn, dấu rời) -> chữ dựng sẵn; đủ mọi thứ tự dấu mũ/móc và dấu thanh.
final _bangGop = () {
  final b = <(int, int), int>{};
  for (final hoa in const [false, true]) {
    final hang = {for (final h in _hangThanh) h[0]: (hoa ? h.toUpperCase() : h).codeUnits};
    for (final h in hang.values) {
      for (var t = 0; t < _thanh.length; t++) {
        b[(h[0], _thanh[t])] = h[t + 1];
      }
    }
    for (final (goc, dau, ra) in _mu) {
      for (var t = 0; t <= _thanh.length; t++) {
        b[(hang[goc]![t], dau)] = hang[ra]![t];
      }
    }
  }
  return b;
}();

/// Gộp dấu rời (Unicode tổ hợp) thành chữ dựng sẵn như văn bản mẫu: có bộ gõ gửi "ế" thành hai hoặc ba mã, không gộp thì mọi ký tự
/// sau đó lệch vị trí và bị chấm sai hết.
String gopDau(String s) {
  if (!s.codeUnits.any((c) => c >= 0x300 && c <= 0x36F)) return s;
  final ra = <int>[];
  for (final c in s.codeUnits) {
    final g = ra.isEmpty ? null : _bangGop[(ra.last, c)];
    g == null ? ra.add(c) : ra.last = g;
  }
  return String.fromCharCodes(ra);
}

bool _laKhoang(int ma) => ma == 0x20 || ma == 0x0A;

/// Số lần gõ và số lần sai của từng chữ cái (đã bỏ dấu), khoá là mã ký tự thường.
typedef ThongKePhim = Map<int, (int go, int sai)>;

bool _laChu(int ma) => ma >= 0x61 && ma <= 0x7A;

/// Tối đa [soPhim] chữ cái có tỉ lệ sai cao nhất, chỉ xét phím đã gõ đủ nhiều để con số có nghĩa.
List<int> phimHaySai(ThongKePhim tk, {int soPhim = 4, int toiThieu = 8}) {
  final ds = tk.entries.where((e) => e.value.$1 >= toiThieu && e.value.$2 > 0).toList();
  ds.sort((a, b) {
    final s = (b.value.$2 / b.value.$1).compareTo(a.value.$2 / a.value.$1);
    return s != 0 ? s : a.key - b.key;
  });
  return ds.take(soPhim).map((e) => e.key).toList();
}

String tenPhim(Iterable<int> ds, String noi) => ds.map((c) => String.fromCharCode(c).toUpperCase()).join(noi);

/// Văn bản bài luyện đủ dài cho thời lượng (người gõ rất nhanh ~150 WPM vẫn không hết bài). Các mẩu được xáo và chỉ lặp lại khi
/// đã dùng hết. [phimYeu]: chữ cái cần luyện cho bài "Phím hay sai"; trống thì ra từ của mức đang chọn.
String taoVanBan(LoaiBai loai, MucDo muc, {required int giay, Random? ngauNhien, int chiSoSach = 0, List<int> phimYeu = const []}) {
  final r = ngauNhien ?? Random();
  final can = max(400, giay * 15);
  final b = StringBuffer();

  // Ghép các mẩu theo thứ tự xáo; vòng sau không mở đầu bằng mẩu vừa kết thúc vòng trước.
  void ghep(List<String> manh, String noi) {
    String? cuoi;
    while (b.length < can) {
      final ds = List.of(manh);
      ds.shuffle(r);
      if (ds.length > 1 && ds.first == cuoi) ds.add(ds.removeAt(0));
      for (final m in ds) {
        if (b.length >= can) break;
        if (b.isNotEmpty) b.write(noi);
        b.write(m);
        cuoi = m;
      }
    }
  }

  switch (loai) {
    case LoaiBai.tu:
      ghep(_tuCua(muc), ' ');
    case LoaiBai.phimSai:
      final hop = MucDo.values.expand(_tuCua).toSet().where((t) => t.codeUnits.any((c) => phimYeu.contains(boDau(c)))).toList();
      ghep(hop.length < 6 ? _tuCua(muc) : hop, ' ');
    case LoaiBai.cau:
    case LoaiBai.doanVan:
      ghep(vanBanLuyen[_khoaLoai[loai]]![_khoaMuc[muc]]!, ' ');
    case LoaiBai.ma:
      // Tab chuyển tiêu điểm giữa các nút, bàn phím ảo thì không có Tab: bỏ thụt lề đầu dòng, bỏ dòng trống.
      final manh = vanBanLuyen['code']![_khoaMuc[muc]]!;
      ghep(manh.map((m) => m.split('\n').map((d) => d.trim()).where((d) => d.isNotEmpty).join('\n')).toList(), '\n');
    case LoaiBai.sach:
      // Sách đọc theo đúng thứ tự chương.
      final noi = dsSach[chiSoSach % dsSach.length].chuong.map((c) => c.$2).join(' ');
      while (b.length < can) {
        if (b.isNotEmpty) b.write(' ');
        b.write(noi);
      }
  }
  return b.toString();
}

List<String> _tuCua(MucDo m) => vanBanLuyen['words']![_khoaMuc[m]]!.expand((d) => d.split(' ')).toSet().toList();

class PhienGo {
  PhienGo({required this.mau, required this.giay, this.batBuocDau = false});

  final String mau;
  final int giay;
  final bool batBuocDau;

  String _go = '';

  /// Ranh giới đã chốt xa nhất (số ký tự đầu đã chấm). Sửa lùi rồi gõ lại không chấm lại phần đã chấm.
  int _daChot = 0;
  int soLoi = 0;

  /// Thống kê theo chữ cái của phiên này, để tìm phím hay sai.
  final ThongKePhim theoPhim = {};
  int msDaChoi = 0;
  bool daBatDau = false;
  bool xong = false;

  /// WPM mỗi giây (cho độ ổn định và biểu đồ).
  final List<int> wpmTheoGiay = [];
  int _msGiayKe = 1000;

  String get go => _go;
  int get msConLai => max(0, giay * 1000 - msDaChoi);
  int get giayConLai => (msConLai / 1000).ceil();

  bool khop(int i) {
    final a = _go.codeUnitAt(i), b = mau.codeUnitAt(i);
    if (a == b) return true;
    if (batBuocDau || _laKhoang(a) || _laKhoang(b)) return false;
    return boDau(a) == boDau(b);
  }

  int get soDung {
    var n = 0;
    for (var i = 0; i < _go.length; i++) {
      if (khop(i)) n++;
    }
    return n;
  }

  /// Số ký tự đúng / 5 / phút (WPM ròng - ký tự sai không tính).
  int get wpm => msDaChoi < 1000 ? 0 : (soDung / 5 / (msDaChoi / 60000)).round();

  double get chinhXac => _daChot == 0 ? 1 : (_daChot - soLoi) / _daChot;

  /// 100 - hệ số biến thiên của WPM theo giây (bản web), bỏ 3 giây đầu còn khởi động.
  int get onDinh {
    final ds = wpmTheoGiay.length > 5 ? wpmTheoGiay.sublist(3) : wpmTheoGiay;
    if (ds.length < 2) return 100;
    final tb = ds.reduce((a, b) => a + b) / ds.length;
    if (tb <= 0) return 100;
    final ps = ds.map((w) => (w - tb) * (w - tb)).reduce((a, b) => a + b) / ds.length;
    return max(0, (100 - sqrt(ps) / tb * 100).round());
  }

  /// Cập nhật toàn bộ văn bản ô nhập. `batDauSoan`: vị trí bắt đầu phần bộ gõ đang soạn (null nếu không soạn).
  void capNhat(String vanBan, {int? batDauSoan}) {
    if (xong) return;
    if (batDauSoan != null) batDauSoan = gopDau(vanBan.substring(0, min(batDauSoan, vanBan.length))).length;
    vanBan = gopDau(vanBan);
    final moi = vanBan.length > mau.length ? vanBan.substring(0, mau.length) : vanBan;
    if (moi.isNotEmpty) daBatDau = true;
    _go = moi;
    // Chốt tới sau khoảng trắng cuối cùng, không vượt phần đang soạn.
    final gioiHan = batDauSoan == null ? _go.length : min(batDauSoan, _go.length);
    var ranh = 0;
    for (var i = gioiHan - 1; i >= 0; i--) {
      if (_laKhoang(_go.codeUnitAt(i))) {
        ranh = i + 1;
        break;
      }
    }
    if (_go.length == mau.length && batDauSoan == null) ranh = _go.length; // gõ hết bài
    _chotToi(ranh);
    if (_go.length == mau.length && batDauSoan == null) xong = true;
  }

  void _chotToi(int ranh) {
    for (var i = _daChot; i < ranh; i++) {
      final dung = khop(i);
      if (!dung) soLoi++;
      final c = boDau(mau.codeUnitAt(i));
      if (_laChu(c)) {
        final (g, s) = theoPhim[c] ?? (0, 0);
        theoPhim[c] = (g + 1, s + (dung ? 0 : 1));
      }
    }
    _daChot = max(_daChot, ranh);
  }

  /// Tiến đồng hồ (chỉ chạy sau ký tự đầu). Hết giờ thì chấm nốt phần đã gõ và kết thúc.
  void troiThoiGian(int ms) {
    if (!daBatDau || xong) return;
    msDaChoi = min(giay * 1000, msDaChoi + ms);
    while (msDaChoi >= _msGiayKe) {
      wpmTheoGiay.add(wpm);
      _msGiayKe += 1000;
    }
    if (msDaChoi >= giay * 1000) ketThuc();
  }

  void ketThuc() {
    if (xong && _daChot >= _go.length) return;
    _chotToi(_go.length);
    xong = true;
  }
}
