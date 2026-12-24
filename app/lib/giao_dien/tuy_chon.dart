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

/// Tuỳ chọn riêng của Luyện Gõ Phím: bài gần nhất, chế độ chấm dấu, lịch sử 50 phiên.
class TuyChon {
  TuyChon._(this._kho) {
    final d = _kho.doc();
    loai = LoaiBai.values.asNameMap()[d['loai']] ?? LoaiBai.tu;
    muc = MucDo.values.asNameMap()[d['muc']] ?? MucDo.moi;
    giay = thoiLuongCho.contains(d['giay']) ? d['giay']! as int : 60;
    sach = d['sach'] as int? ?? 0;
    _batBuocDau = d['bat_buoc_dau'] as bool? ?? false;
    _lichSu = [for (final m in (d['lich_su'] as List<Object?>? ?? const [])) ?BanGhi.tuMap(m)];
  }

  static const soLichSu = 50;
  static final _bo = Expando<TuyChon>();

  static TuyChon cua(NoiLuu noi) => _bo[noi] ??= TuyChon._(KhoLuu(noi: noi, tienTo: 'luyen-go-phim.tuy-chon', phienBan: 1));

  final KhoLuu _kho;
  late LoaiBai loai;
  late MucDo muc;
  late int giay;
  late int sach;
  late bool _batBuocDau;
  late List<BanGhi> _lichSu;

  bool get batBuocDau => _batBuocDau;
  set batBuocDau(bool v) {
    _batBuocDau = v;
    luu();
  }

  List<BanGhi> get lichSu => List.unmodifiable(_lichSu);

  void them(BanGhi b) {
    _lichSu = [..._lichSu, b];
    if (_lichSu.length > soLichSu) _lichSu = _lichSu.sublist(_lichSu.length - soLichSu);
    luu();
  }

  void xoaLichSu() {
    _lichSu = [];
    luu();
  }

  void luu() => _kho.ghi({
        'loai': loai.name,
        'muc': muc.name,
        'giay': giay,
        'sach': sach,
        'bat_buoc_dau': _batBuocDau,
        'lich_su': [for (final b in _lichSu) b.thanhMap()],
      });
}

/// Ô kỷ lục của một tổ hợp (loại, mức): 5 loại x 4 mức.
int oKyLuc(LoaiBai loai, MucDo muc) => loai.index * MucDo.values.length + muc.index;
