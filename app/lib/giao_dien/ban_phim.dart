import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

/// Bảng màu riêng của Luyện Gõ Phím: bàn phím cơ - vỏ máy, phím nổi có thành, phím nhấn vàng.
class MauPhim {
  const MauPhim._({required this.vo, required this.lom, required this.chu, required this.chuCho, required this.sai, required this.phim, required this.phimToi});

  /// Vỏ máy, phần lõm (màn hiển thị), chữ, chữ chưa gõ, nền chữ sai.
  final Color vo, lom, chu, chuCho, sai;

  /// (mặt phím, thành phím).
  final (Color, Color) phim, phimToi;

  static const muc = Color(0xFF1F2430);
  static const vang = (Color(0xFFFFC83D), Color(0xFFC08A0C));
  static const xanh = (Color(0xFF1B4F8F), Color(0xFF0E2F59));

  static const _sang = MauPhim._(
    vo: Color(0xFFE6E3DB),
    lom: Color(0xFFFBFAF6),
    chu: muc,
    chuCho: Color(0xFF6A6E78),
    sai: Color(0xFFC62828),
    phim: (Color(0xFFFFFFFF), Color(0xFFB9B4A6)),
    phimToi: (Color(0xFFD3CFC3), Color(0xFFA19C8D)),
  );
  static const _toi = MauPhim._(
    vo: Color(0xFF15171C),
    lom: Color(0xFF1E2128),
    chu: Color(0xFFF2F0EA),
    chuCho: Color(0xFF9AA0AD),
    sai: Color(0xFFC62828),
    phim: (Color(0xFF383D48), Color(0xFF0A0B0E)),
    phimToi: (Color(0xFF272B33), Color(0xFF050608)),
  );

  static MauPhim cua(BuildContext context) => Theme.of(context).brightness == Brightness.light ? _sang : _toi;
}

/// Một phím: mặt phím nằm trên thành phím; [nhan] thì mặt hạ xuống.
class Phim extends StatelessWidget {
  const Phim({super.key, required this.child, required this.mau, this.nhan = false, this.cao = 56, this.rong, this.bo = 12});
  final Widget child;
  final (Color, Color) mau;
  final bool nhan;
  final double cao;
  final double? rong;
  final double bo;

  @override
  Widget build(BuildContext context) {
    final tl = DichVuGame.cua(context).caiDat.thoiLuong(const Duration(milliseconds: 70), heThongGiam: MediaQuery.of(context).disableAnimations);
    final day = (cao * 0.13).clamp(4.0, 9.0);
    return Container(
      constraints: BoxConstraints(minHeight: cao, minWidth: rong ?? cao, maxWidth: rong ?? double.infinity),
      decoration: BoxDecoration(color: mau.$2, borderRadius: BorderRadius.circular(bo)),
      child: AnimatedPadding(
        duration: tl,
        padding: EdgeInsets.only(top: nhan ? day - 2 : 0, bottom: nhan ? 2 : day),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: mau.$1,
            borderRadius: BorderRadius.circular(bo),
            border: Border.all(color: mau.$2.withValues(alpha: 0.7)),
          ),
          child: Center(widthFactor: rong == null ? 1 : null, child: child),
        ),
      ),
    );
  }
}

/// Phím bấm được: hạ xuống khi chạm hoặc nhấn chuột, có vòng viền khi đang có tiêu điểm bàn phím (Tab), Enter hoặc phím cách để bấm.
/// [chon] giữ phím ở thế đã nhấn (lựa chọn đang bật); [tuTieuDiem]: nhận tiêu điểm ngay khi mở màn.
class NutPhim extends StatefulWidget {
  const NutPhim({super.key, required this.child, required this.mau, required this.khiCham, this.chon, this.cao = 56, this.tuTieuDiem = false});
  final Widget child;
  final (Color, Color) mau;
  final VoidCallback khiCham;
  final bool tuTieuDiem;
  final bool? chon;
  final double cao;

  @override
  State<NutPhim> createState() => _NutPhimState();
}

class _NutPhimState extends State<NutPhim> {
  bool _an = false;
  bool _vien = false;

  void _dat(bool v) {
    if (_an != v) setState(() => _an = v);
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Semantics(
          button: true,
          selected: widget.chon,
          child: FocusableActionDetector(
            autofocus: widget.tuTieuDiem,
            mouseCursor: SystemMouseCursors.click,
            onShowFocusHighlight: (v) => setState(() => _vien = v),
            actions: {
              ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
                widget.khiCham();
                return null;
              }),
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => _dat(true),
              onTapCancel: () => _dat(false),
              onTapUp: (_) => _dat(false),
              onTap: () {
                DichVuGame.cua(context).phanHoi.cham();
                widget.khiCham();
              },
              child: Stack(
                clipBehavior: Clip.none,
                fit: StackFit.passthrough,
                children: [
                  Phim(mau: widget.mau, nhan: _an || (widget.chon ?? false), cao: widget.cao, child: widget.child),
                  if (_vien)
                    Positioned.fill(
                      left: -4,
                      top: -4,
                      right: -4,
                      bottom: -4,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          key: const ValueKey('vien-tieu-diem'),
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: MauPhim.cua(context).chu, width: 2.5)),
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

/// Số trên màn hiển thị nhỏ của bàn phím.
class SoManHinh extends StatelessWidget {
  const SoManHinh({super.key, required this.nhan, required this.so});
  final String nhan, so;

  @override
  Widget build(BuildContext context) {
    final mau = MauPhim.cua(context);
    return Expanded(
      child: Semantics(
        label: '$nhan $so',
        excludeSemantics: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(children: [
            Text(so, style: TextStyle(color: mau.chu, fontSize: 24, height: 1.1, fontWeight: FontWeight.w900, fontFeatures: const [FontFeature.tabularFigures()])),
            Text(nhan, style: TextStyle(color: mau.chu, fontSize: 13, fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}

/// Phần lõm trên vỏ máy.
class VungLom extends StatelessWidget {
  const VungLom({super.key, required this.child, this.dem = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsets dem;

  @override
  Widget build(BuildContext context) {
    final mau = MauPhim.cua(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: mau.lom, borderRadius: BorderRadius.circular(18), border: Border.all(color: mau.phimToi.$2, width: 2)),
      child: Padding(padding: dem, child: child),
    );
  }
}

/// Khung màn nền vỏ máy.
class VoMay extends StatelessWidget {
  const VoMay({super.key, this.appBar, required this.body});
  final PreferredSizeWidget? appBar;
  final Widget body;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: (Theme.of(context).brightness == Brightness.light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light)
            .copyWith(statusBarColor: Colors.transparent),
        child: Scaffold(backgroundColor: MauPhim.cua(context).vo, appBar: appBar, body: body),
      );
}
