import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import '../loi/phien_go.dart';
import 'ban_phim.dart';
import 'tuy_chon.dart';

/// Màn gõ: văn bản mẫu tô màu theo từng ký tự, ô nhập thật (bàn phím ảo hoặc bàn phím rời, mọi bộ gõ tiếng Việt).
/// Esc: tạm dừng khi đang gõ, chưa gõ thì về màn trước (`UngDungGame`). F5, Ctrl+R: làm bài mới.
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

  /// Đầu mỗi dòng của văn bản mẫu ở khổ hiện tại; chỉ tính lại khi đổi bài, bề ngang hoặc cỡ chữ.
  List<int> _dauDong = const [0];
  (String, double, double)? _khoaDong;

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

  /// Phần màn hình dựng gần nhất theo tên: (khoá, widget).
  final _daDung = <Object, (Object, Widget)>{};

  /// Khoá không đổi thì trả lại đúng widget cũ để Flutter bỏ qua cả nhánh: màn này dựng lại sau mỗi phím, dựng hết tốn hơn một khung hình.
  Widget _nho(Object ten, Object khoa, Widget Function() tao) {
    if (_daDung[ten] case (final k, final w) when k == khoa) return w;
    final w = tao();
    _daDung[ten] = (khoa, w);
    return w;
  }

  /// Báo riêng cho phần đổi theo phím (văn bản mẫu, hàng phím, dải đèn) và phần đổi theo giờ (dãy số, thanh thời gian).
  /// Khung màn (thanh tiêu đề, nền, ô nhập) không dựng lại theo từng phím.
  final _nhipChu = ValueNotifier(0), _nhipGio = ValueNotifier(0);

  /// Đổi trạng thái bài rồi báo [nhip]; chỉ dựng lại khung màn khi bài vừa bắt đầu hoặc vừa xong.
  void _doi(ValueNotifier<int> nhip, VoidCallback f) {
    final truoc = (_phien.daBatDau, _phien.xong);
    f();
    nhip.value++;
    if (truoc != (_phien.daBatDau, _phien.xong)) setState(() {});
  }

  void _batDau() {
    _daDung.clear();
    _phien = PhienGo(
      mau: taoVanBan(_tc.loai, _tc.muc, giay: _tc.giay, chiSoSach: _tc.sach, phimYeu: phimHaySai(_tc.phim), ngauNhien: widget.hatGiong == null ? null : Random(widget.hatGiong)),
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
    _layTieuDiem();
  }

  /// Chờ dựng lại xong: lúc tạm dừng ô nhập đang tắt nên chưa nhận được tiêu điểm.
  void _layTieuDiem() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _tieuDiem.requestFocus();
      });

  /// Bỏ bài đang gõ, ra bài mới; không tính vào lịch sử.
  void _lamLai() {
    if (_dangMoHop || _phien.xong) return;
    setState(_batDau);
  }

  @override
  void dispose() {
    _dongHo?.cancel();
    _o.dispose();
    _tieuDiem.dispose();
    _nhipChu.dispose();
    _nhipGio.dispose();
    super.dispose();
  }

  void _tic() {
    final bayGio = widget.bayGio();
    final truoc = _lanTic;
    _lanTic = bayGio;
    if (!mounted || truoc == null || _tamDung || _dangMoHop || !_phien.daBatDau || _phien.xong) return;
    // Đo bằng đồng hồ thật, không đếm nhịp: máy bận vẫn tính đúng thời gian.
    _doi(_nhipGio, () => _phien.troiThoiGian(min(1000, bayGio.difference(truoc).inMilliseconds)));
    if (_phien.xong) unawaited(_ketThuc());
  }

  void _khiDoi() {
    if (_tamDung || _dangMoHop || _phien.xong) return;
    final v = _o.value;
    final soan = v.composing.isValid && !v.composing.isCollapsed ? v.composing.start : null;
    final truoc = _phien.go.length;
    final dai = gopDau(v.text).length;
    _doi(_nhipChu, () => _phien.capNhat(v.text, batDauSoan: soan));
    if (dai > _phien.mau.length) {
      // Không cho gõ vượt bài.
      _o.value = TextEditingValue(text: _phien.go, selection: TextSelection.collapsed(offset: _phien.go.length));
    }
    _lanTic ??= widget.bayGio();
    if (_phien.go.length > truoc && _phien.go.isNotEmpty && !_phien.khop(_phien.go.length - 1) && soan == null) {
      DichVuGame.cua(context).phanHoi.sai();
    }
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
    final sao = tinhSao(wpm: wpm, chinhXac: cx, muc: _tc.muc, mayTinh: laWindows);
    final giayDaGo = max(1, (_phien.msDaChoi / 1000).round());
    _tc.them(BanGhi(ngay: DateTime.now(), loai: _tc.loai, muc: _tc.muc, giay: giayDaGo, wpm: wpm, chinhXac: cx), phim: _phien.theoPhim);
    final chuY = phimHaySai(_phien.theoPhim, soPhim: 3, toiThieu: 3);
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
        if (chuY.isNotEmpty) ('Phím cần chú ý', tenPhim(chuY, '  ')),
        ?mocSaoToi(sao, _tc.muc, mayTinh: laWindows),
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
        _layTieuDiem();
      case LuaChonTamDung.choiLai:
        setState(_batDau);
      case LuaChonTamDung.veManChinh:
        Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mau = MauPhim.cua(context);
    final dangGo = _phien.daBatDau && !_phien.xong;
    return GiuVan(
      ban: _phien.daBatDau,
      child: TuTamDung(
        khiAn: () {
          if (dangGo && !_tamDung && !_dangMoHop) unawaited(_moTamDung());
        },
        child: PopScope(
          canPop: !dangGo,
          onPopInvokedWithResult: (daPop, _) {
            if (!daPop) unawaited(_moTamDung());
          },
          child: PhimChoiLai(khiChoiLai: _lamLai, child: VoMay(
            appBar: AppBar(
              title: Column(
                children: [
                  Text('${tenLoaiBai[_tc.loai]} · ${_tc.loai == LoaiBai.sach ? 'Sách' : tenMucDo[_tc.muc]}'),
                  Text('${_tc.giay} giây · ${_tc.batBuocDau ? 'bắt buộc gõ dấu' : 'không cần dấu'}',
                      textScaler: TextScaler.noScaling, style: TextStyle(fontSize: 13, color: mau.chu)),
                ],
              ),
              actions: [
                IconButton(tooltip: laWindows ? 'Bài mới (F5)' : 'Bài mới', onPressed: _lamLai, icon: const Icon(Icons.replay_rounded)),
                IconButton(tooltip: laWindows ? 'Tạm dừng (Esc)' : 'Tạm dừng', onPressed: dangGo ? _moTamDung : null, icon: const Icon(Icons.pause_rounded)),
                const SizedBox(width: 8),
              ],
            ),
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  // Cửa sổ lớn: giữ dòng chữ vừa mắt đọc, không kéo giãn hết màn hình.
                  constraints: const BoxConstraints(maxWidth: 960, maxHeight: 720),
                  child: Column(
                    children: [
                      RepaintBoundary(
                        child: ListenableBuilder(listenable: Listenable.merge([_nhipChu, _nhipGio]), builder: (_, _) => _bangSo(mau)),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _tieuDiem.requestFocus(),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                            child: SizedBox.expand(
                              child: VungLom(
                                dem: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                child: RepaintBoundary(
                                  child: LayoutBuilder(builder: (context, k) => ListenableBuilder(listenable: _nhipChu, builder: (context, _) => _vanBanMau(k.biggest, mau))),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 5), child: RepaintBoundary(child: ListenableBuilder(listenable: _nhipChu, builder: (_, _) => _hangPhim(mau)))),
                      Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: RepaintBoundary(child: ListenableBuilder(listenable: _nhipChu, builder: (_, _) => _daiDen()))),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                        child: RepaintBoundary(child: _nho('o-nhap', (_phien.daBatDau, _phien.xong, _tamDung, _tc.loai, mau), () => MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.5,
                          child: TextField(
                            key: const ValueKey('o-nhap'),
                            // Mặc định trên Windows: nhận lại tiêu điểm là bôi đen hết, phím kế tiếp xoá phần đã gõ.
                            selectAllOnFocus: false,
                            controller: _o,
                            focusNode: _tieuDiem,
                            autofocus: true,
                            // Mặc định Enter ở ô một dòng làm mất tiêu điểm: đang gõ dở thì phím sau rơi mất.
                            onEditingComplete: () {},
                            enabled: !_phien.xong && !_tamDung,
                            // KHÔNG đặt `enableSuggestions: false`: trên Android, Flutter đổi ô thành kiểu mật khẩu (VISIBLE_PASSWORD) nên
                            // Laban Key, Gboard, bàn phím Samsung tắt Telex/VNI, không gõ được dấu. Tắt tự sửa từ là đủ.
                            autocorrect: false,
                            enableIMEPersonalizedLearning: false,
                            smartDashesType: SmartDashesType.disabled,
                            smartQuotesType: SmartQuotesType.disabled,
                            textCapitalization: TextCapitalization.none,
                            keyboardType: _tc.loai == LoaiBai.ma ? TextInputType.multiline : TextInputType.text,
                            maxLines: _tc.loai == LoaiBai.ma ? 2 : 1,
                            minLines: 1,
                            style: TextStyle(fontSize: 18, color: mau.chu),
                            decoration: InputDecoration(
                              hintText: _phien.daBatDau ? null : 'Gõ vào đây để bắt đầu',
                              hintStyle: TextStyle(color: mau.chuCho),
                              filled: true,
                              fillColor: mau.lom,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              prefixIcon: Icon(Icons.keyboard_rounded, color: mau.chu),
                            ),
                          ),
                        ))),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )),
        ),
      ),
    );
  }

  Widget _bangSo(MauPhim mau) => Column(mainAxisSize: MainAxisSize.min, children: [
        // Chữ quá lớn ở đây lấn hết chỗ của văn bản mẫu ở cửa sổ nhỏ hoặc khi bàn phím ảo mở.
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              for (final (nhan, so) in [
                ('Còn', dinhDangGiay(_phien.giayConLai)),
                ('WPM', '${_phien.wpm}'),
                ('Chính xác', '${(_phien.chinhXac * 100).round()}%'),
                ('Lỗi', '${_phien.soLoi}'),
              ])
                _nho(nhan, so, () => SoManHinh(nhan: nhan, so: so)),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _phien.msConLai / (_tc.giay * 1000),
              minHeight: 8,
              color: _phien.daBatDau && _phien.giayConLai <= 10 ? mau.sai : MauPhim.vang.$1,
              backgroundColor: mau.phimToi.$1,
              semanticsLabel: 'Thời gian còn lại ${_phien.giayConLai} giây',
              semanticsValue: '${(_phien.msConLai * 100 / (_tc.giay * 1000)).round()}',
            ),
          ),
        ),
      ]);

  /// Số phím đúng liên tiếp để dải đèn sáng trọn.
  static const _chuoiDay = 30;

  /// Số phím đúng liên tiếp tính ngược từ chỗ đang gõ, tối đa [_chuoiDay].
  int get _chuoiDung {
    var n = 0;
    for (var i = _phien.go.length - 1; i >= 0 && n < _chuoiDay && _phien.khop(i); i--) {
      n++;
    }
    return n;
  }

  Widget _daiDen() {
    final n = _chuoiDung;
    return _nho('dai-den', n, () => DaiDen(key: const ValueKey('dai-den'), muc: n / _chuoiDay));
  }

  /// Từ đang gõ thành một hàng phím: đã gõ thì phím hạ xuống (sai thì đỏ và có dấu gạch), phím kế tiếp màu vàng.
  Widget _hangPhim(MauPhim mau) {
    final vb = _phien.mau;
    final viTri = _phien.go.length;
    if (viTri >= vb.length) return const SizedBox(height: 48);
    bool cach(int i) => vb[i] == ' ' || vb[i] == '\n';
    var dau = viTri;
    while (dau > 0 && !cach(dau - 1)) {
      dau--;
    }
    var cuoi = viTri;
    while (cuoi < vb.length && !cach(cuoi)) {
      cuoi++;
    }
    // Từ rất dài (mã nguồn): chỉ hiện cửa sổ 14 phím quanh chỗ đang gõ.
    if (cuoi - dau > 14) {
      dau = max(dau, min(viTri - 6, cuoi - 14));
      cuoi = min(cuoi, dau + 14);
    }
    final tenKe = vb[viTri] == ' ' ? 'phím cách' : (vb[viTri] == '\n' ? 'phím xuống dòng' : vb[viTri]);
    return Semantics(
      container: true, // nút riêng cho trình đọc màn hình, không gộp vào văn bản mẫu
      label: 'Phím kế tiếp: $tenKe',
      child: ExcludeSemantics(
        child: SizedBox(
          height: 48,
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(children: [
              for (var i = dau; i < min(cuoi + 1, vb.length); i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _nho(('phim', i), (vb, mau, i.compareTo(viTri), i < viTri && _phien.khop(i), i == viTri - 1), () => _phimChu(i, viTri, mau)),
                ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _phimChu(int i, int viTri, MauPhim mau) {
    final k = _phien.mau[i];
    final daGo = i < viTri, sai = daGo && !_phien.khop(i);
    final chu = i == viTri ? MauPhim.muc : (sai ? Colors.white : mau.chu);
    final phim = Phim(
      key: ValueKey('phim-$i'),
      cao: 46,
      rong: k == ' ' ? 92 : (k == '\n' ? 64 : 40),
      bo: 9,
      nhan: daGo,
      mau: sai ? (mau.sai, const Color(0xFF7A1414)) : (i == viTri ? MauPhim.vang : (daGo ? mau.phimToi : mau.phim)),
      child: switch (k) {
        ' ' => Icon(Icons.space_bar_rounded, size: 22, color: chu),
        '\n' => Icon(Icons.keyboard_return_rounded, size: 22, color: chu),
        _ => Text(k, textScaler: TextScaler.noScaling, style: TextStyle(fontSize: 21, height: 1, fontWeight: FontWeight.w800, color: chu, decoration: sai ? TextDecoration.lineThrough : null, decorationColor: chu)),
      },
    );
    return LoePhim(loe: daGo && !sai && i == viTri - 1, child: phim);
  }

  /// Văn bản mẫu theo dòng cố định: dòng đang gõ luôn ở hàng thứ hai, chữ không chạy lại chỗ sau mỗi phím.
  Widget _vanBanMau(Size vung, MauPhim mau) {
    final vb = _phien.mau;
    final viTri = _phien.go.length;
    final phongTo = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.6);
    final co = vung.width >= 720 ? 28.0 : 24.0;
    final kieu = Theme.of(context).textTheme.bodyLarge!.copyWith(fontSize: co, height: 1.5, fontWeight: FontWeight.w600, letterSpacing: 0, fontFamily: _tc.loai == LoaiBai.ma ? (laWindows ? 'Consolas' : 'monospace') : null);
    final khoa = (vb, vung.width, phongTo.scale(co));
    if (_khoaDong != khoa && vung.width > 0) {
      _khoaDong = khoa;
      final tp = TextPainter(text: TextSpan(text: vb, style: kieu), textDirection: TextDirection.ltr, textScaler: phongTo)..layout(maxWidth: vung.width);
      final ds = <int>[0];
      while (true) {
        var ke = tp.getLineBoundary(TextPosition(offset: ds.last)).end;
        if (ke < vb.length && vb[ke] == '\n') ke++;
        if (ke <= ds.last || ke >= vb.length) break;
        ds.add(ke);
      }
      tp.dispose();
      _dauDong = ds;
    }
    final caoDong = phongTo.scale(co) * 1.5;
    final soDong = max(1, (vung.height / caoDong).floor());
    var dong = 0;
    while (dong + 1 < _dauDong.length && _dauDong[dong + 1] <= viTri) {
      dong++;
    }
    final tuDong = soDong > 1 ? max(0, dong - 1) : dong;

    final mauChu = [
      kieu.copyWith(color: mau.chu),
      kieu.copyWith(color: Colors.white, backgroundColor: mau.sai, decoration: TextDecoration.lineThrough, decorationColor: Colors.white),
      kieu.copyWith(color: MauPhim.muc, backgroundColor: MauPhim.vang.$1),
      kieu.copyWith(color: mau.chuCho),
    ];
    int loai(int i) => i < viTri ? (_phien.khop(i) ? 0 : 1) : (i == viTri ? 2 : 3);
    int cuoiDong(int d) => d + 1 < _dauDong.length ? _dauDong[d + 1] : vb.length;
    Widget veDong(int d) {
      final cuoi = cuoiDong(d);
      final doan = <InlineSpan>[];
      var i = _dauDong[d];
      while (i < cuoi) {
        final l = loai(i);
        var j = i + 1;
        while (j < cuoi && loai(j) == l) {
          j++;
        }
        doan.add(TextSpan(text: vb.substring(i, j).replaceAll('\n', ''), style: mauChu[l]));
        i = j;
      }
      return SizedBox(
        height: caoDong,
        child: Text.rich(TextSpan(children: doan, style: kieu), softWrap: false, overflow: TextOverflow.clip, maxLines: 1, textScaler: phongTo),
      );
    }

    return Semantics(
      label: 'Văn bản cần gõ: ${vb.substring(viTri, min(vb.length, viTri + 60))}',
      child: ExcludeSemantics(
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            maxHeight: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [for (var d = tuDong; d < min(_dauDong.length, tuDong + soDong); d++)
                  _nho(
                    ('dong', d),
                    // Dòng chỉ đổi khi có ký tự của nó đổi trạng thái: chỗ đang gõ, và đúng/sai của từng ký tự đã gõ.
                    (khoa, kieu, mau, viTri.clamp(_dauDong[d] - 1, cuoiDong(d)), [for (var i = _dauDong[d]; i < min(cuoiDong(d), viTri); i++) _phien.khop(i) ? 1 : 0].join()),
                    () => veDong(d),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
