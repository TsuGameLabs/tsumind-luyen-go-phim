import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import '../loi/noi_dung_sinh.dart';
import '../loi/phien_go.dart';
import 'ban_phim.dart';
import 'man_go.dart';
import 'tuy_chon.dart';

class ManChinh extends StatefulWidget {
  const ManChinh({super.key});

  @override
  State<ManChinh> createState() => _ManChinhState();
}

class _ManChinhState extends State<ManChinh> with SingleTickerProviderStateMixin {
  /// Tên app được "gõ" ra một lần khi mở màn.
  late final _mo = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900));
  bool _daChay = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_daChay) return;
    _daChay = true;
    final giam = DichVuGame.cua(context).caiDat.giamChuyenDong || MediaQuery.of(context).disableAnimations;
    giam ? _mo.value = 1 : _mo.forward();
  }

  @override
  void dispose() {
    _mo.dispose();
    super.dispose();
  }

  Future<void> _sang(Widget man) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => man));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final dv = DichVuGame.cua(context);
    final tc = TuyChon.cua(dv.noi);
    final ls = tc.lichSu;
    final mau = MauPhim.cua(context);
    TextStyle chu(double co, Color m) => TextStyle(fontSize: co, height: 1.2, fontWeight: FontWeight.w900, color: m);
    Widget phimPhu(String nhan, IconData bt, Widget man) => Expanded(
          child: NutPhim(
            mau: mau.phim,
            cao: 72,
            khiCham: () => _sang(man),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(children: [Icon(bt, color: mau.chu), const SizedBox(width: 8), Text(nhan, style: chu(17, mau.chu))]),
              ),
            ),
          ),
        );

    final dau = Row(mainAxisAlignment: MainAxisAlignment.end, children: [
      for (final (nhan, bt, ham) in <(String, IconData, VoidCallback)>[
        ('Cách luyện', Icons.help_rounded, () => moHuongDan(context)),
        ('Cài đặt', Icons.settings_rounded, () => _sang(ManCaiDat(khiXoaTienDo: () async {
              await dv.kyLuc.xoaHet();
              tc.xoaLichSu();
            }))),
        ('Giới thiệu', Icons.info_rounded, () => _sang(const ManGioiThieu())),
      ])
        IconButton(tooltip: nhan, onPressed: ham, icon: Icon(bt), color: mau.chu, constraints: const BoxConstraints(minWidth: 48, minHeight: 48)),
    ]);
    final ten = Semantics(
      header: true,
      label: 'Luyện Gõ Phím',
      excludeSemantics: true,
      child: FittedBox(child: _TenPhim(tienDo: _mo)),
    );
    final nut = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: Column(children: [
        VungLom(
          dem: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(children: [
            Text('${tenLoaiBai[tc.loai]} · ${tc.loai == LoaiBai.sach ? dsSach[tc.sach].ten : tenMucDo[tc.muc]} · ${tc.giay} giây',
                textAlign: TextAlign.center, style: chu(16, mau.chu)),
            if (ls.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(children: [
                SoManHinh(nhan: 'Số phiên', so: '${ls.length}'),
                const SizedBox(width: 8),
                SoManHinh(nhan: 'WPM gần nhất', so: '${ls.last.wpm}'),
                const SizedBox(width: 8),
                SoManHinh(nhan: 'WPM tốt nhất', so: '${ls.map((b) => b.wpm).reduce(max)}'),
              ]),
            ],
          ]),
        ),
        const SizedBox(height: 12),
        NutPhim(
          mau: MauPhim.vang,
          cao: 78,
          tuTieuDiem: true,
          khiCham: () => _sang(const ManGo()),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: SizedBox(
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(children: [
                  Text(ls.isEmpty ? 'Bắt đầu luyện' : 'Luyện tiếp', style: chu(22, MauPhim.muc)),
                  const SizedBox(width: 12),
                  const Icon(Icons.keyboard_return_rounded, size: 30, color: MauPhim.muc),
                ]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(children: [
          phimPhu('Chọn bài', Icons.tune_rounded, const ManChonBai()),
          const SizedBox(width: 10),
          phimPhu('Tiến bộ', Icons.insights_rounded, const ManTienBo()),
        ]),
      ]),
    );
    return VoMay(
      body: SafeArea(
        child: LayoutBuilder(builder: (context, k) {
          if (k.maxWidth > k.maxHeight) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(children: [
                    Expanded(child: Padding(padding: EdgeInsets.all(k.maxWidth < 800 ? 0 : 16), child: ten)),
                    const SizedBox(width: 32),
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(clipBehavior: Clip.none, child: Column(children: [dau, const SizedBox(height: 24), nut])),
                      ),
                    ),
                  ]),
                ),
              ),
            );
          }
          return CustomScrollView(slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                    child: Column(children: [
                      dau,
                      Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: SizedBox(width: double.infinity, child: ten))),
                      nut,
                    ]),
                  ),
                ),
              ),
            ),
          ]);
        }),
      ),
    );
  }
}

/// Tên app ghép bằng phím; các phím lần lượt bị nhấn xuống rồi bật lên.
class _TenPhim extends StatelessWidget {
  const _TenPhim({required this.tienDo});
  final Animation<double> tienDo;

  static const _hang = ['LUYỆN', 'GÕ', 'PHÍM'];

  @override
  Widget build(BuildContext context) {
    final mau = MauPhim.cua(context);
    var thuTu = 0;
    final hang = <List<(String, int)>>[
      for (final h in _hang) [for (final c in h.split('')) (c, thuTu++)],
    ];
    final tong = thuTu;
    return AnimatedBuilder(
      animation: tienDo,
      builder: (context, _) {
        Widget phim(String c, int i, (Color, Color) m, Color chu) {
          final t = tienDo.value * (tong + 1) - i;
          return Padding(
            padding: const EdgeInsets.all(3),
            child: Phim(
              cao: 66,
              rong: 60,
              bo: 13,
              nhan: t > 0 && t < 1,
              mau: t > 0 && t < 1 ? MauPhim.vang : m,
              child: Text(c, textScaler: TextScaler.noScaling, style: TextStyle(fontSize: 36, height: 1.1, fontWeight: FontWeight.w900, color: t > 0 && t < 1 ? MauPhim.muc : chu)),
            ),
          );
        }

        Widget trong(double rong) => Padding(
              padding: const EdgeInsets.all(3),
              child: Phim(cao: 66, rong: rong, bo: 13, mau: mau.phimToi, child: const SizedBox()),
            );
        return Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(color: mau.phimToi.$2, borderRadius: BorderRadius.circular(22)),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisSize: MainAxisSize.min, children: [for (final (c, i) in hang[0]) phim(c, i, mau.phim, mau.chu)]),
            Row(mainAxisSize: MainAxisSize.min, children: [
              trong(93),
              for (final (c, i) in hang[1]) phim(c, i, MauPhim.vang, MauPhim.muc),
              trong(93),
            ]),
            Row(mainAxisSize: MainAxisSize.min, children: [for (final (c, i) in hang[2]) phim(c, i, MauPhim.xanh, Colors.white), trong(60)]),
          ]),
        );
      },
    );
  }
}

class ManChonBai extends StatefulWidget {
  const ManChonBai({super.key});

  @override
  State<ManChonBai> createState() => _ManChonBaiState();
}

class _ManChonBaiState extends State<ManChonBai> {
  static const _bieuTuong = {
    LoaiBai.tu: Icons.abc_rounded,
    LoaiBai.cau: Icons.short_text_rounded,
    LoaiBai.doanVan: Icons.subject_rounded,
    LoaiBai.ma: Icons.code_rounded,
    LoaiBai.sach: Icons.menu_book_rounded,
    LoaiBai.phimSai: Icons.gps_fixed_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final dv = DichVuGame.cua(context);
    final tc = TuyChon.cua(dv.noi);
    final mau = MauPhim.cua(context);
    final chuLon = MediaQuery.textScalerOf(context).scale(10) > 14;
    void doi(VoidCallback f) => setState(() {
          f();
          tc.luu();
        });
    Widget tieuDe(String s) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
          child: Semantics(header: true, child: Text(s, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: mau.chu))),
        );
    Widget phim(String nhan, bool chon, VoidCallback f, {IconData? bt, String? phu}) => NutPhim(
          mau: chon ? MauPhim.vang : mau.phim,
          chon: chon,
          khiCham: f,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (bt != null) ...[Icon(bt, color: chon ? MauPhim.muc : mau.chu), const SizedBox(width: 8)],
              Flexible(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: phu == null ? CrossAxisAlignment.center : CrossAxisAlignment.start, children: [
                  Text(nhan, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: chon ? MauPhim.muc : mau.chu)),
                  if (phu != null) Text(phu, style: TextStyle(fontSize: 14, color: chon ? MauPhim.muc : mau.chu)),
                ]),
              ),
              if (chon) ...[const SizedBox(width: 6), const Icon(Icons.check_rounded, size: 20, color: MauPhim.muc)],
            ]),
          ),
        );
    // Hàng phím chia đều; chữ rất lớn thì mỗi phím một hàng.
    Widget hang(List<Widget> ds) => chuLon
        ? Column(children: [for (final d in ds) Padding(padding: const EdgeInsets.only(bottom: 8), child: SizedBox(width: double.infinity, child: d))])
        : Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              for (final (i, d) in ds.indexed) ...[if (i > 0) const SizedBox(width: 8), Expanded(child: d)],
            ]),
          );
    Widget loai(LoaiBai l) => phim(tenLoaiBai[l]!, tc.loai == l, () => doi(() => tc.loai = l), bt: _bieuTuong[l]);
    Widget muc(MucDo m) => phim(tenMucDo[m]!, tc.muc == m, () => doi(() => tc.muc = m));
    final tot = dv.kyLuc.tot(oKyLuc(tc.loai, tc.muc));
    return VoMay(
      appBar: AppBar(title: const Text('Chọn bài')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  children: [
                    tieuDe('Nội dung'),
                    hang([loai(LoaiBai.tu), loai(LoaiBai.cau)]),
                    hang([loai(LoaiBai.doanVan), loai(LoaiBai.ma)]),
                    hang([loai(LoaiBai.sach), loai(LoaiBai.phimSai)]),
                    if (tc.loai == LoaiBai.phimSai)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 2, 4, 4),
                        child: Text(
                          phimHaySai(tc.phim).isEmpty
                              ? 'Chưa đủ số liệu. Luyện vài bài trước, app sẽ tìm ra phím bạn hay gõ sai.'
                              : 'Bài gồm các từ có phím bạn hay sai: ${tenPhim(phimHaySai(tc.phim), ', ')}.',
                          style: TextStyle(fontSize: 14, color: mau.chu),
                        ),
                      ),
                    if (tc.loai == LoaiBai.sach) ...[
                      tieuDe('Sách'),
                      for (final (i, s) in dsSach.indexed)
                        hang([phim(s.ten, tc.sach == i, () => doi(() => tc.sach = i), phu: '${s.tacGia} · ${s.moTa}')]),
                    ] else ...[
                      tieuDe('Mức độ'),
                      hang([muc(MucDo.moi), muc(MucDo.trungCap)]),
                      hang([muc(MucDo.nangCao), muc(MucDo.chuyenNghiep)]),
                    ],
                    tieuDe('Thời lượng'),
                    hang([for (final g in thoiLuongCho) phim(g < 60 ? '$g giây' : '${g ~/ 60} phút', tc.giay == g, () => doi(() => tc.giay = g))]),
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      title: const Text('Bắt buộc gõ dấu tiếng Việt'),
                      subtitle: Text('Tắt: bỏ qua dấu và chữ hoa khi chấm. Bật: phải gõ đúng dấu bằng Telex hoặc VNI.', style: TextStyle(color: mau.chu)),
                      value: tc.batBuocDau,
                      onChanged: (v) => setState(() => tc.batBuocDau = v),
                    ),
                    if (tot != null)
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                        leading: Icon(Icons.emoji_events_rounded, color: mau.chu),
                        title: Text('Tốt nhất ở bài này: ${tot.diem} WPM'),
                        subtitle: Text('Chính xác ${100 - tot.luot}% · ${dinhDangGiay(tot.giay)}', style: TextStyle(color: mau.chu)),
                        trailing: HangSao(sao: tot.sao, co: 18),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.5,
                  child: SizedBox(
                    width: double.infinity,
                    child: NutPhim(
                      mau: MauPhim.vang,
                      cao: 64,
                      tuTieuDiem: true,
                      khiCham: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const ManGo())),
                      child: const Row(mainAxisSize: MainAxisSize.min, children: [
                        Text('Bắt đầu', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: MauPhim.muc)),
                        SizedBox(width: 10),
                        Icon(Icons.keyboard_return_rounded, color: MauPhim.muc),
                      ]),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class ManTienBo extends StatefulWidget {
  const ManTienBo({super.key});

  @override
  State<ManTienBo> createState() => _ManTienBoState();
}

class _ManTienBoState extends State<ManTienBo> {
  @override
  Widget build(BuildContext context) {
    final dv = DichVuGame.cua(context);
    final tc = TuyChon.cua(dv.noi);
    final ls = tc.lichSu;
    final tt = Theme.of(context).textTheme;
    final mau = Theme.of(context).colorScheme;
    final gan = ls.length > 10 ? ls.sublist(ls.length - 10) : ls;
    final tbWpm = gan.isEmpty ? 0 : (gan.map((b) => b.wpm).reduce((a, b) => a + b) / gan.length).round();
    final tbCx = gan.isEmpty ? 0.0 : gan.map((b) => b.chinhXac).reduce((a, b) => a + b) / gan.length;
    return VoMay(
      appBar: AppBar(
        title: const Text('Tiến bộ'),
        actions: [
          IconButton(
            tooltip: 'Cài đặt',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () async {
              await Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => ManCaiDat(khiXoaTienDo: () async {
                  await dv.kyLuc.xoaHet();
                  tc.xoaLichSu();
                }),
              ));
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      body: ls.isEmpty
          ? Center(child: Text('Chưa có phiên nào - luyện một bài để xem tiến bộ', style: tt.bodyLarge, textAlign: TextAlign.center))
          : ListView(
              // Cửa sổ rộng: nội dung giữa màn, không rộng quá 860 dp.
              padding: EdgeInsets.symmetric(vertical: 16, horizontal: max(16, (MediaQuery.sizeOf(context).width - 860) / 2)),
              children: [
                VungLom(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.5,
                      child: Row(children: [
                        SoManHinh(nhan: 'Số phiên', so: '${ls.length}'),
                        SoManHinh(nhan: 'WPM (10 gần)', so: '$tbWpm'),
                        SoManHinh(nhan: 'Chính xác', so: '${(tbCx * 100).round()}%'),
                      ]),
                    ),
                    const SizedBox(height: 18),
                    Text('WPM ${ls.length} phiên gần nhất', style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    Semantics(
                      label: 'Biểu đồ WPM: từ ${ls.first.wpm} tới ${ls.last.wpm}, cao nhất ${ls.map((b) => b.wpm).reduce(max)}',
                      child: SizedBox(
                        height: 200,
                        width: double.infinity,
                        child: CustomPaint(painter: _BieuDo([for (final b in ls) b.wpm], Theme.of(context).brightness == Brightness.light ? MauPhim.xanh.$1 : MauPhim.vang.$1, mau.outlineVariant, tt.labelMedium!)),
                      ),
                    ),
                  ]),
                ),
                if (tc.phim.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  VungLom(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text('Tỉ lệ gõ đúng từng phím (%)', style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      _BanDoPhim(tc.phim),
                      const SizedBox(height: 12),
                      if (phimHaySai(tc.phim).isEmpty)
                        Text('Chưa có phím nào sai nhiều. Luyện thêm để có số liệu rõ hơn.', style: tt.bodyMedium)
                      else
                        NutPhim(
                          mau: MauPhim.vang,
                          khiCham: () async {
                            tc.loai = LoaiBai.phimSai;
                            tc.luu();
                            await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ManGo()));
                            if (mounted) setState(() {});
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Luyện phím hay sai: ${tenPhim(phimHaySai(tc.phim), '  ')}',
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: MauPhim.muc),
                              ),
                            ),
                          ),
                        ),
                    ]),
                  ),
                ],
                const SizedBox(height: 16),
                Text('Gần đây', style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                for (final b in ls.reversed.take(15))
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Phim(cao: 44, rong: 48, bo: 9, mau: MauPhim.cua(context).phim, child: Text('${b.wpm}', textScaler: TextScaler.noScaling, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: MauPhim.cua(context).chu))),
                    title: Text('${tenLoaiBai[b.loai]} · ${b.loai == LoaiBai.sach ? 'Sách' : tenMucDo[b.muc]} · ${dinhDangGiay(b.giay)}'),
                    subtitle: Text(
                      'Chính xác ${(b.chinhXac * 100).toStringAsFixed(1)}% · '
                      '${b.ngay.day.toString().padLeft(2, '0')}/${b.ngay.month.toString().padLeft(2, '0')} ${b.ngay.hour.toString().padLeft(2, '0')}:${b.ngay.minute.toString().padLeft(2, '0')}',
                    ),
                    trailing: HangSao(sao: tinhSao(wpm: b.wpm, chinhXac: b.chinhXac, muc: b.muc, mayTinh: laWindows), co: 14),
                  ),
              ],
            ),
    );
  }
}

/// Bàn phím nhỏ: mỗi phím ghi phần trăm gõ đúng; hay sai màu đỏ, khá màu vàng, vững màu thường, chưa gõ thì mờ.
class _BanDoPhim extends StatelessWidget {
  const _BanDoPhim(this.phim);
  final ThongKePhim phim;

  @override
  Widget build(BuildContext context) {
    final mau = MauPhim.cua(context);
    Widget nut(String c) {
      final tk = phim[c.codeUnitAt(0)];
      final dung = tk == null || tk.$1 == 0 ? null : 1 - tk.$2 / tk.$1;
      final (nen, chu) = switch (dung) {
        null => (mau.phimToi, mau.chu),
        < 0.9 => ((mau.sai, const Color(0xFF7A1414)), Colors.white),
        < 0.97 => (MauPhim.vang, MauPhim.muc),
        _ => (mau.phim, mau.chu),
      };
      return Padding(
        padding: const EdgeInsets.all(2),
        child: Phim(
          cao: 50,
          rong: 36,
          bo: 8,
          mau: nen,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(c.toUpperCase(), textScaler: TextScaler.noScaling, style: TextStyle(fontSize: 17, height: 1.1, fontWeight: FontWeight.w900, color: chu)),
            Text(dung == null ? '-' : '${(dung * 100).floor()}', textScaler: TextScaler.noScaling, style: TextStyle(fontSize: 12, height: 1.1, fontWeight: FontWeight.w700, color: chu)),
          ]),
        ),
      );
    }

    final yeu = tenPhim(phimHaySai(phim), ', ');
    return Semantics(
      container: true,
      label: yeu.isEmpty ? 'Bản đồ phím: chưa có phím nào sai nhiều' : 'Bản đồ phím. Phím hay sai: $yeu',
      excludeSemantics: true,
      child: FittedBox(
        child: Column(children: [
          for (final h in const ['qwertyuiop', 'asdfghjkl', 'zxcvbnm']) Row(mainAxisSize: MainAxisSize.min, children: h.split('').map(nut).toList()),
        ]),
      ),
    );
  }
}

class _BieuDo extends CustomPainter {
  _BieuDo(this.ds, this.mau, this.mauLuoi, this.chu);
  final List<int> ds;
  final Color mau;
  final Color mauLuoi;
  final TextStyle chu;

  @override
  void paint(Canvas canvas, Size size) {
    const trai = 28.0, duoi = 4.0;
    final caoNhat = max(10, ds.reduce(max));
    final tran = (caoNhat / 10).ceil() * 10.0;
    final w = size.width - trai, h = size.height - duoi;
    final luoi = Paint()
      ..color = mauLuoi
      ..strokeWidth = 1;
    for (var k = 0; k <= 2; k++) {
      final y = h - h * k / 2;
      canvas.drawLine(Offset(trai, y), Offset(size.width, y), luoi);
      final tp = TextPainter(text: TextSpan(text: '${(tran * k / 2).round()}', style: chu), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }
    Offset diem(int i) => Offset(trai + (ds.length == 1 ? w / 2 : w * i / (ds.length - 1)), h - h * ds[i] / tran);
    final p = Path()..moveTo(diem(0).dx, diem(0).dy);
    for (var i = 1; i < ds.length; i++) {
      p.lineTo(diem(i).dx, diem(i).dy);
    }
    canvas.drawPath(
      p,
      Paint()
        ..color = mau
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
    final cham = Paint()..color = mau;
    for (var i = 0; i < ds.length; i++) {
      canvas.drawCircle(diem(i), 3, cham);
    }
  }

  @override
  bool shouldRepaint(_BieuDo old) => old.ds != ds || old.mau != mau;
}
