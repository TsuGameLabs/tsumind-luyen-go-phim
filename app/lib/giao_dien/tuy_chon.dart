import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import '../loi/phien_go.dart';

/// Một phiên đã xong, lưu để vẽ tiến bộ.
class BanGhi {
  const BanGhi({required this.ngay, required this.loai, required this.muc, required this.giay, required this.wpm, required this.chinhXac});

  final DateTime ngay;
  final LoaiBai loai;
  final MucDo muc;
  final int giay;
  final int wpm;
  final double chinhXac;

  Map<String, Object> thanhMap() => {
        'ngay': ngay.toIso8601String(),
        'loai': loai.name,
        'muc': muc.name,
        'giay': giay,
        'wpm': wpm,
        'cx': chinhXac,
      };

  static BanGhi? tuMap(Object? m) {
    if (m is! Map) return null;
    try {
      return BanGhi(
        ngay: DateTime.parse(m['ngay'] as String),
        loai: LoaiBai.values.byName(m['loai'] as String),
        muc: MucDo.values.byName(m['muc'] as String),
        giay: m['giay'] as int,
        wpm: m['wpm'] as int,
        chinhXac: (m['cx'] as num).toDouble(),
      );
    } on Object {
      return null;
    }
  }
}

/// Tuỳ chọn riêng của Luyện Gõ Phím: bài gần nhất, chế độ chấm dấu, lịch sử 50 phiên, thống kê từng phím.
class TuyChon {
  TuyChon._(this._kho) {
    final d = _kho.doc();
    loai = LoaiBai.values.asNameMap()[d['loai']] ?? LoaiBai.tu;
    muc = MucDo.values.asNameMap()[d['muc']] ?? MucDo.moi;
    giay = thoiLuongCho.contains(d['giay']) ? d['giay']! as int : 60;
    sach = d['sach'] as int? ?? 0;
    _batBuocDau = d['bat_buoc_dau'] as bool? ?? false;
    _lichSu = [for (final m in (d['lich_su'] as List<Object?>? ?? const [])) ?BanGhi.tuMap(m)];
    if (d['phim'] case final Map<String, Object?> p) {
      for (final MapEntry(:key, :value) in p.entries) {
        if (key.length != 1 || value is! List || value.length != 2) continue;
        final g = value.first, s = value.last;
        if (g is int && s is int && s >= 0 && g >= s) _phim[key.codeUnitAt(0)] = (g, s);
      }
    }
  }

  static const soLichSu = 50;

  /// Quá số lần gõ này thì chia đôi thống kê của phím, để số liệu theo sát tay nghề hiện tại.
  static const tranPhim = 300;
  static final _bo = Expando<TuyChon>();

  static TuyChon cua(NoiLuu noi) => _bo[noi] ??= TuyChon._(KhoLuu(noi: noi, tienTo: 'luyen-go-phim.tuy-chon', phienBan: 1));

  final KhoLuu _kho;
  late LoaiBai loai;
  late MucDo muc;
  late int giay;
  late int sach;
  late bool _batBuocDau;
  late List<BanGhi> _lichSu;
  final ThongKePhim _phim = {};

  ThongKePhim get phim => Map.unmodifiable(_phim);

  bool get batBuocDau => _batBuocDau;
  set batBuocDau(bool v) {
    _batBuocDau = v;
    luu();
  }

  List<BanGhi> get lichSu => List.unmodifiable(_lichSu);

  void them(BanGhi b, {ThongKePhim phim = const {}}) {
    for (final MapEntry(key: k, value: (g, s)) in phim.entries) {
      final (g0, s0) = _phim[k] ?? (0, 0);
      final gm = g0 + g, sm = s0 + s;
      _phim[k] = gm > tranPhim ? (gm ~/ 2, sm ~/ 2) : (gm, sm);
    }
    _lichSu = [..._lichSu, b];
    if (_lichSu.length > soLichSu) _lichSu = _lichSu.sublist(_lichSu.length - soLichSu);
    luu();
  }

  void xoaLichSu() {
    _lichSu = [];
    _phim.clear();
    if (loai == LoaiBai.phimSai) loai = LoaiBai.tu;
    luu();
  }

  void luu() => _kho.ghi({
        'loai': loai.name,
        'muc': muc.name,
        'giay': giay,
        'sach': sach,
        'bat_buoc_dau': _batBuocDau,
        'phim': {for (final e in _phim.entries) String.fromCharCode(e.key): [e.value.$1, e.value.$2]},
        'lich_su': [for (final b in _lichSu) b.thanhMap()],
      });
}

/// Ô kỷ lục của một tổ hợp (loại, mức): 6 loại x 4 mức.
int oKyLuc(LoaiBai loai, MucDo muc) => loai.index * MucDo.values.length + muc.index;
