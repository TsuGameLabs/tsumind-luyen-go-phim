import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import '../loi/noi_dung_sinh.dart';
import '../loi/phien_go.dart';
import 'man_go.dart';
import 'tuy_chon.dart';

class ManChinh extends StatefulWidget {
  const ManChinh({super.key});

  @override
  State<ManChinh> createState() => _ManChinhState();
}

class _ManChinhState extends State<ManChinh> {
  Future<void> _mo(Widget man) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => man));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tc = TuyChon.cua(DichVuGame.cua(context).noi);
    final ls = tc.lichSu;
    final tot = ls.isEmpty ? null : ls.map((b) => b.wpm).reduce(max);
    return ManMoDau(
      nutChinh: ls.isEmpty ? 'Bắt đầu luyện' : 'Luyện tiếp · ${tenLoaiBai[tc.loai]}',
      khiChoi: () => _mo(const ManGo()),
      dongTrangThai: tot == null ? null : '${ls.length} phiên · tốt nhất $tot WPM',
      nutPhu: [
        ('Chọn bài', Icons.tune_rounded, () => _mo(const ManChonBai())),
        ('Tiến bộ', Icons.insights_rounded, () => _mo(const ManTienBo())),
      ],
    );
  }
}

class ManChonBai extends StatefulWidget {
  const ManChonBai({super.key});

  @override
  State<ManChonBai> createState() => _ManChonBaiState();
}

class _ManChonBaiState extends State<ManChonBai> {
  @override
  Widget build(BuildContext context) {
    final dv = DichVuGame.cua(context);
    final tc = TuyChon.cua(dv.noi);
    final tt = Theme.of(context).textTheme;
    Widget tieuDe(String s) => Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 8), child: Text(s, style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800)));
    void doi(VoidCallback f) => setState(() {
          f();
          tc.luu();
        });
    final tot = dv.kyLuc.tot(oKyLuc(tc.loai, tc.muc));
    return Scaffold(
      appBar: AppBar(title: const Text('Chọn bài')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          tieuDe('Nội dung'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final l in LoaiBai.values)
                  ChoiceChip(label: Text(tenLoaiBai[l]!), selected: tc.loai == l, onSelected: (_) => doi(() => tc.loai = l)),
              ],
            ),
          ),
          if (tc.loai == LoaiBai.sach) ...[
            tieuDe('Sách'),
            RadioGroup<int>(
              groupValue: tc.sach,
              onChanged: (v) => doi(() => tc.sach = v ?? 0),
              child: Column(
                children: [
                  for (final (i, s) in dsSach.indexed)
                    RadioListTile<int>(value: i, title: Text(s.ten), subtitle: Text('${s.tacGia} · ${s.moTa}')),
                ],
              ),
            ),
          ] else ...[
            tieuDe('Mức độ'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in MucDo.values)
                    ChoiceChip(label: Text(tenMucDo[m]!), selected: tc.muc == m, onSelected: (_) => doi(() => tc.muc = m)),
                ],
              ),
            ),
          ],
          tieuDe('Thời lượng'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<int>(
              segments: [for (final g in thoiLuongCho) ButtonSegment(value: g, label: Text(g < 60 ? '$g giây' : '${g ~/ 60} phút'))],
              selected: {tc.giay},
              onSelectionChanged: (s) => doi(() => tc.giay = s.first),
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('Bắt buộc gõ dấu tiếng Việt'),
            subtitle: const Text('Tắt: chấm như bản web - bỏ qua dấu và chữ hoa. Bật: phải gõ đúng dấu (dùng bộ gõ Telex/VNI của bàn phím).'),
            value: tc.batBuocDau,
            onChanged: (v) => setState(() => tc.batBuocDau = v),
          ),
          if (tot != null)
            ListTile(
              leading: const Icon(Icons.emoji_events_outlined),
              title: Text('Tốt nhất ở bài này: ${tot.diem} WPM'),
              subtitle: Text('Chính xác ${100 - tot.luot}% · ${dinhDangGiay(tot.giay)}'),
              trailing: HangSao(sao: tot.sao, co: 18),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: FilledButton.icon(
              onPressed: () async {
                await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const ManGo()));
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Bắt đầu'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            ),
          ),
        ],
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
    return Scaffold(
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
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    OSoLieu(nhan: 'Số phiên', giaTri: '${ls.length}', bieuTuong: Icons.history_rounded),
                    OSoLieu(nhan: 'WPM (10 gần)', giaTri: '$tbWpm', bieuTuong: Icons.speed_rounded),
                    OSoLieu(nhan: 'Chính xác', giaTri: '${(tbCx * 100).round()}%', bieuTuong: Icons.gps_fixed_rounded),
                  ],
                ),
                const SizedBox(height: 16),
                Text('WPM ${ls.length} phiên gần nhất', style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Semantics(
                  label: 'Biểu đồ WPM: từ ${ls.first.wpm} tới ${ls.last.wpm}, cao nhất ${ls.map((b) => b.wpm).reduce(max)}',
                  child: SizedBox(height: 180, child: CustomPaint(painter: _BieuDo([for (final b in ls) b.wpm], mau.primary, mau.outlineVariant, tt.labelSmall!))),
                ),
                const SizedBox(height: 16),
                Text('Gần đây', style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                for (final b in ls.reversed.take(15))
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(child: Text('${b.wpm}')),
                    title: Text('${tenLoaiBai[b.loai]} · ${b.loai == LoaiBai.sach ? 'Sách' : tenMucDo[b.muc]} · ${dinhDangGiay(b.giay)}'),
                    subtitle: Text(
                      'Chính xác ${(b.chinhXac * 100).toStringAsFixed(1)}% · '
                      '${b.ngay.day.toString().padLeft(2, '0')}/${b.ngay.month.toString().padLeft(2, '0')} ${b.ngay.hour.toString().padLeft(2, '0')}:${b.ngay.minute.toString().padLeft(2, '0')}',
                    ),
                    trailing: HangSao(sao: tinhSao(wpm: b.wpm, chinhXac: b.chinhXac, muc: b.muc), co: 14),
                  ),
              ],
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
