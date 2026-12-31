// Nạp phông thật cho ảnh chụp app dựng trong `flutter test` (không cần mở app).
// Dùng: flutter test --update-goldens tool/chup_anh_test.dart  -> tool/anh/*.png
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

Future<void> napPhong() async {
  // dart nằm ở <flutter>/bin/cache/dart-sdk/bin, phông ở <flutter>/bin/cache/artifacts.
  final flutter = Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/tools/flutter';
  final goc = '$flutter/bin/cache/artifacts/material_fonts';
  Future<void> nap(String ho, List<String> tep) async {
    final l = FontLoader(ho);
    for (final t in tep) {
      final f = File(t.startsWith('/') || t.startsWith('C:') ? t : '$goc/$t');
      if (f.existsSync()) l.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
    }
    await l.load();
  }

  // Phông bản Windows. Dựng ở máy khác thì mượn phông gần giống, chỉ để tự xem.
  const win = r'C:\Windows\Fonts';
  final thatSu = Platform.isWindows;
  await nap('Segoe UI', thatSu ? ['$win\\segoeui.ttf', '$win\\seguisb.ttf', '$win\\segoeuib.ttf', '$win\\seguibl.ttf'] : ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf', 'Roboto-Black.ttf']);
  await nap('Consolas', thatSu ? ['$win\\consola.ttf', '$win\\consolab.ttf'] : ['/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf', '/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf']);
  if (thatSu) await nap('Segoe UI Symbol', ['$win\\seguisym.ttf']);
  await nap('monospace', ['/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf', '/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf']);
  await nap('Roboto', ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf', 'Roboto-Black.ttf']);
  await nap('NotoColorEmoji', ['/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf']);
  await nap('MaterialIcons', ['MaterialIcons-Regular.otf']);
}

/// Giải mã trước mọi ảnh đang hiển thị (asset cần I/O thật, `pump` thường không chờ).
Future<void> choAnh(dynamic t) async {
  // ignore: avoid_dynamic_calls
  await t.runAsync(() async {
    // ignore: avoid_dynamic_calls
    for (final el in (t.allElements as Iterable<Element>).where((e) => e.widget is Image).toList()) {
      await precacheImage((el.widget as Image).image, el);
    }
  });
  // ignore: avoid_dynamic_calls
  await t.pumpAndSettle();
}
