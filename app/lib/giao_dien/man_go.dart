import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import '../loi/phien_go.dart';
import 'tuy_chon.dart';

/// Màn gõ: văn bản mẫu tô màu theo từng ký tự, ô nhập thật (bàn phím ảo hoặc bàn phím rời, mọi bộ gõ tiếng Việt).
class ManGo extends StatefulWidget {
  const ManGo({super.key, this.hatGiong, this.bayGio = DateTime.now});

  /// Cho test: cố định văn bản.
  final int? hatGiong;

  /// Nguồn giờ (test thay bằng giờ giả).
  final DateTime Function() bayGio;

  @override
  State<ManGo> createState() => _ManGoState();
}

class _ManGoState extends State<ManGo> {
  late PhienGo _phien;
  late TuyChon _tc;
  final _o = TextEditingController();
  final _tieuDiem = FocusNode();
  Timer? _dongHo;
  bool _tamDung = false;
  bool _dangMoHop = false;
  bool _daKhoiTao = false;
  DateTime? _lanTic;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_daKhoiTao) return;
    _daKhoiTao = true;
    _tc = TuyChon.cua(DichVuGame.cua(context).noi);
    _batDau();
    _o.addListener(_khiDoi);
    if (!DichVuGame.cua(context).caiDat.daXemHuongDan) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) moHuongDan(context);
      });
    }
  }

  void _batDau() {
    _phien = PhienGo(
      mau: taoVanBan(_tc.loai, _tc.muc, giay: _tc.giay, chiSoSach: _tc.sach, ngauNhien: widget.hatGiong == null ? null : Random(widget.hatGiong)),
      giay: _tc.giay,
      batBuocDau: _tc.batBuocDau,
    );
    _o.removeListener(_khiDoi);
    _o.clear();
    _o.addListener(_khiDoi);
    _tamDung = false;
    _lanTic = null;
    _dongHo?.cancel();
    _dongHo = Timer.periodic(const Duration(milliseconds: 200), (_) => _tic());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _tieuDiem.requestFocus();
    });
  }

  @override
  void dispose() {
    _dongHo?.cancel();
    _o.dispose();
    _tieuDiem.dispose();
    super.dispose();
  }

  void _tic() {
    final bayGio = widget.bayGio();
    final truoc = _lanTic;
    _lanTic = bayGio;
    if (!mounted || truoc == null || _tamDung || _dangMoHop || !_phien.daBatDau || _phien.xong) return;
    // Đo bằng đồng hồ thật, không đếm nhịp: máy bận vẫn tính đúng thời gian.
    _phien.troiThoiGian(min(1000, bayGio.difference(truoc).inMilliseconds));
    setState(() {});
    if (_phien.xong) unawaited(_ketThuc());
  }

  void _khiDoi() {
    if (_tamDung || _dangMoHop || _phien.xong) return;
    final v = _o.value;
    final soan = v.composing.isValid && !v.composing.isCollapsed ? v.composing.start : null;
    final truoc = _phien.go.length;
    _phien.capNhat(v.text, batDauSoan: soan);
    if (v.text.length > _phien.mau.length) {
      // Không cho gõ vượt bài.
      _o.value = TextEditingValue(text: _phien.go, selection: TextSelection.collapsed(offset: _phien.go.length));
    }
    _lanTic ??= widget.bayGio();
    if (_phien.go.length > truoc && _phien.go.isNotEmpty && !_phien.khop(_phien.go.length - 1) && soan == null) {
      DichVuGame.cua(context).phanHoi.sai();
    }
    setState(() {});
    if (_phien.xong) unawaited(_ketThuc());
  }

  Future<void> _ketThuc() async {
    if (_dangMoHop) return;
    _dangMoHop = true;
    _dongHo?.cancel();
    _tieuDiem.unfocus();
    final dv = DichVuGame.cua(context);
    _phien.ketThuc();
    final wpm = _phien.wpm;
    final cx = _phien.chinhXac;
    final sao = tinhSao(wpm: wpm, chinhXac: cx, muc: _tc.muc);
    final giayDaGo = max(1, (_phien.msDaChoi / 1000).round());
    _tc.them(BanGhi(ngay: DateTime.now(), loai: _tc.loai, muc: _tc.muc, giay: giayDaGo, wpm: wpm, chinhXac: cx));
    final kq = KetQuaLuot(diem: wpm, sao: sao, giay: giayDaGo, luot: 100 - (cx * 100).round(), ngay: DateTime.now());
    final moi = await dv.kyLuc.ghi(oKyLuc(_tc.loai, _tc.muc), kq);
    if (!mounted) return;
    if (sao > 0) dv.phanHoi.thang();
    final chon = await moKetQua(
      context,
      tieuDe: 'Kết quả · ${tenLoaiBai[_tc.loai]} · ${tenMucDo[_tc.muc]}',
      sao: sao,
      kyLucMoi: moi,
      coCapTiep: false,
      soLieu: [
        ('Tốc độ', '$wpm WPM'),
        ('Chính xác', '${(cx * 100).toStringAsFixed(1)}%'),
        ('Lỗi', '${_phien.soLoi}'),
        ('Ổn định', '${_phien.onDinh}%'),
        ('Thời gian', dinhDangGiay(giayDaGo)),
        ('2 sao', '≥ 95% và ≥ ${wpmMucTieu[_tc.muc]} WPM'),
      ],
    );
    _dangMoHop = false;
    if (!mounted) return;
    switch (chon) {
      case LuaChonKetQua.choiLai:
      case LuaChonKetQua.capTiep:
        setState(_batDau);
      case LuaChonKetQua.veManChinh:
        Navigator.of(context).pop();
    }
  }

  Future<void> _moTamDung() async {
    if (_dangMoHop || _phien.xong) return;
    setState(() => _tamDung = true);
    _dangMoHop = true;
    _tieuDiem.unfocus();
    final chon = await moTamDung(context);
    _dangMoHop = false;
    if (!mounted) return;
    switch (chon) {
      case LuaChonTamDung.tiepTuc:
        setState(() => _tamDung = false);
        _lanTic = widget.bayGio();
        _tieuDiem.requestFocus();
      case LuaChonTamDung.choiLai:
        setState(_batDau);
      case LuaChonTamDung.veManChinh:
        Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final mau = Theme.of(context).colorScheme;
    final dangGo = _phien.daBatDau && !_phien.xong;
    return TuTamDung(
      khiAn: () {
        if (dangGo && !_tamDung && !_dangMoHop) unawaited(_moTamDung());
      },
      child: PopScope(
        canPop: !dangGo,
        onPopInvokedWithResult: (daPop, _) {
          if (!daPop) unawaited(_moTamDung());
        },
        child: Scaffold(
          appBar: AppBar(
            title: Column(
              children: [
                Text('${tenLoaiBai[_tc.loai]} · ${_tc.loai == LoaiBai.sach ? 'Sách' : tenMucDo[_tc.muc]}'),
                Text('${_tc.giay} giây · ${_tc.batBuocDau ? 'bắt buộc gõ dấu' : 'không cần dấu'}', style: tt.bodySmall),
              ],
            ),
            actions: [
              IconButton(tooltip: 'Tạm dừng', onPressed: dangGo ? _moTamDung : null, icon: const Icon(Icons.pause_rounded)),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      OSoLieu(nhan: 'Còn', giaTri: dinhDangGiay(_phien.giayConLai), bieuTuong: Icons.timer_outlined),
                      OSoLieu(nhan: 'WPM', giaTri: '${_phien.wpm}', bieuTuong: Icons.speed_rounded),
                      OSoLieu(nhan: 'Chính xác', giaTri: '${(_phien.chinhXac * 100).round()}%', bieuTuong: Icons.gps_fixed_rounded),
                      OSoLieu(nhan: 'Lỗi', giaTri: '${_phien.soLoi}', bieuTuong: Icons.error_outline_rounded),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _phien.msConLai / (_tc.giay * 1000),
                      minHeight: 5,
                      semanticsLabel: 'Thời gian còn lại ${_phien.giayConLai} giây',
                      semanticsValue: '${(_phien.msConLai * 100 / (_tc.giay * 1000)).round()}',
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _tieuDiem.requestFocus(),
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: mau.surfaceContainerLow, borderRadius: BorderRadius.circular(16)),
                      child: SingleChildScrollView(child: _vanBanMau(tt, mau)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: TextField(
                    key: const ValueKey('o-nhap'),
                    controller: _o,
                    focusNode: _tieuDiem,
                    autofocus: true,
                    enabled: !_phien.xong && !_tamDung,
                    autocorrect: false,
                    enableSuggestions: false,
                    enableIMEPersonalizedLearning: false,
                    smartDashesType: SmartDashesType.disabled,
                    smartQuotesType: SmartQuotesType.disabled,
                    textCapitalization: TextCapitalization.none,
                    keyboardType: _tc.loai == LoaiBai.ma ? TextInputType.multiline : TextInputType.text,
                    maxLines: _tc.loai == LoaiBai.ma ? 3 : 1,
                    minLines: 1,
                    style: tt.titleMedium,
                    decoration: InputDecoration(
                      hintText: _phien.daBatDau ? null : 'Gõ vào đây để bắt đầu - đồng hồ chạy từ ký tự đầu',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      prefixIcon: const Icon(Icons.keyboard_rounded),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Văn bản mẫu: chỉ dựng một cửa sổ quanh vị trí đang gõ (bài dài vẫn nhẹ), tô đúng/sai từng ký tự.
  Widget _vanBanMau(TextTheme tt, ColorScheme mau) {
    final go = _phien.go;
    final mauVb = _phien.mau;
    final viTri = go.length;
    var dau = max(0, viTri - 80);
    if (dau > 0) {
      final k = mauVb.lastIndexOf(RegExp(r'[ \n]'), dau);
      dau = k < 0 ? 0 : k + 1;
    }
    final cuoi = min(mauVb.length, viTri + 260);
    final kieu = (tt.headlineSmall ?? const TextStyle(fontSize: 24)).copyWith(height: 1.5, fontFamily: _tc.loai == LoaiBai.ma ? 'monospace' : null);
    final cho = kieu.copyWith(color: mau.onSurfaceVariant.withValues(alpha: 0.75));
    final dung = kieu.copyWith(color: mau.onSurface, fontWeight: FontWeight.w600);
    final sai = kieu.copyWith(color: mau.onError, backgroundColor: mau.error);
    final hienTai = kieu.copyWith(color: mau.primary, fontWeight: FontWeight.w800, decoration: TextDecoration.underline, decorationThickness: 2);
    final doan = <InlineSpan>[];
    var i = dau;
    while (i < cuoi) {
      // Gộp các ký tự liên tiếp cùng trạng thái thành một đoạn để ít span.
      final tt0 = i < viTri ? (_phien.khop(i) ? 0 : 1) : (i == viTri ? 2 : 3);
      var j = i + 1;
      while (j < cuoi && tt0 != 2) {
        final t = j < viTri ? (_phien.khop(j) ? 0 : 1) : (j == viTri ? 2 : 3);
        if (t != tt0) break;
        j++;
      }
      var chu = mauVb.substring(i, j);
      if (tt0 == 1) chu = chu.replaceAll(' ', '·').replaceAll('\n', '↵\n');
      if (tt0 == 2 && chu == ' ') chu = '␣';
      if (tt0 == 2 && chu == '\n') chu = '↵\n';
      doan.add(TextSpan(text: chu, style: [dung, sai, hienTai, cho][tt0]));
      i = j;
    }
    return Semantics(
      label: 'Văn bản cần gõ: ${mauVb.substring(viTri, min(mauVb.length, viTri + 60))}',
      child: ExcludeSemantics(child: Text.rich(TextSpan(children: doan))),
    );
  }
}
