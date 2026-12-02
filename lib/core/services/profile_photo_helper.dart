import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

/// تجهيز صور البروفايل للمزامنة عن طريق Firestore.
///
/// الصورة بتتصغّر (الضلع الطويل 256 بكسل كحد أقصى) وتتحوّل لنص base64
/// بيتخزن جوه دوكيومنت Firestore نفسه، فمفيش Storage ولا روابط خارجية.
/// الحجم النهائي أصغر بكتير من حد الدوكيومنت (1 ميجا).
abstract final class ProfilePhotoHelper {
  /// أقصى مقاس للضلع الطويل بعد التصغير.
  static const int maxDimension = 256;

  /// يقرأ صورة من ملف على الموبايل ويرجّعها base64، أو null لو الملف مش
  /// موجود أو الترميز فشل.
  static Future<String?> encodeFile(String? path) async {
    if (path == null || path.trim().isEmpty) return null;
    try {
      final file = File(path);
      if (!file.existsSync()) return null;
      return encodeBytes(await file.readAsBytes());
    } catch (_) {
      return null;
    }
  }

  /// يصغّر صورة (بايتات) ويرجّعها base64، أو null لو فشل.
  static Future<String?> encodeBytes(Uint8List? bytes) async {
    if (bytes == null || bytes.isEmpty) return null;
    try {
      // فك أول مرة عشان نعرف الأبعاد.
      final probe = await ui.instantiateImageCodec(bytes);
      final probeFrame = await probe.getNextFrame();
      final w = probeFrame.image.width;
      final h = probeFrame.image.height;
      if (w <= 0 || h <= 0) return null;

      // المقاس المصغّر مع الحفاظ على الأبعاد (الضلع الطويل = maxDimension).
      var tw = w;
      var th = h;
      if (w >= h && w > maxDimension) {
        tw = maxDimension;
        th = (h * maxDimension / w).round();
        if (th < 1) th = 1;
      } else if (h > w && h > maxDimension) {
        th = maxDimension;
        tw = (w * maxDimension / h).round();
        if (tw < 1) tw = 1;
      }

      final codec =
          await ui.instantiateImageCodec(bytes, targetWidth: tw, targetHeight: th);
      final frame = await codec.getNextFrame();
      final data =
          await frame.image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) return null;
      return base64Encode(data.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }

  /// فك نص base64 لبايتات جاهزة للعرض بـ MemoryImage، أو null.
  static Uint8List? decode(String? encoded) {
    if (encoded == null || encoded.trim().isEmpty) return null;
    try {
      return base64Decode(encoded);
    } catch (_) {
      return null;
    }
  }
}
