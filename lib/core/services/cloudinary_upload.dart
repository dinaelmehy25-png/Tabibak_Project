import 'dart:convert';
import 'dart:io';

/// رفع ملف على Cloudinary (unsigned preset) وإرجاع الرابط الآمن، أو null لو فشل.
/// نفس الـ cloud name والـ preset المستخدمين في رفع كروت الدكاترة.
class CloudinaryUpload {
  CloudinaryUpload._();

  // TODO: انسخي نفس القيمتين من كود رفع كارنيه الدكتور.
  static const String cloudName = 'PUT_CLOUD_NAME_HERE';
  static const String uploadPreset = 'PUT_UPLOAD_PRESET_HERE';

  static Future<String?> uploadFile(File file) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20);
    try {
      final boundary = '----tabibak${DateTime.now().microsecondsSinceEpoch}';
      final name = file.path.split(RegExp(r'[\\/]')).last;
      final req = await client.postUrl(
          Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/auto/upload'));
      req.headers.contentType = ContentType('multipart', 'form-data',
          parameters: {'boundary': boundary});
      final head = '--$boundary\r\n'
          'Content-Disposition: form-data; name="upload_preset"\r\n\r\n'
          '$uploadPreset\r\n'
          '--$boundary\r\n'
          'Content-Disposition: form-data; name="file"; filename="${name.replaceAll('"', '')}"\r\n'
          'Content-Type: application/octet-stream\r\n\r\n';
      req.add(utf8.encode(head));
      await req.addStream(file.openRead());
      req.add(utf8.encode('\r\n--$boundary--\r\n'));
      final res = await req.close().timeout(const Duration(seconds: 90));
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode != 200) return null;
      final url = (jsonDecode(body) as Map)['secure_url'];
      return url is String && url.isNotEmpty ? url : null;
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }
}
