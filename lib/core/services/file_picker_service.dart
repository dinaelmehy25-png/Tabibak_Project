import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

class PickedFileResult {
  const PickedFileResult({this.file, this.error});
  final File? file;
  final String? error;
  bool get ok => file != null;
}

/// Picks profile photos, syndicate cards, degree certificates and X-rays.
class FilePickerService {
  static const int maxBytes = 5 * 1024 * 1024; // 5 MB (matches the designs)

  Future<PickedFileResult> pickImage({ImageSource source = ImageSource.gallery}) async {
    final x = await ImagePicker().pickImage(source: source, imageQuality: 85);
    if (x == null) return const PickedFileResult();
    return _check(File(x.path));
  }

  Future<PickedFileResult> pickDocument({
    List<String> extensions = const ['jpg', 'jpeg', 'png', 'pdf'],
  }) async {
    final r = await FilePicker.platform
        .pickFiles(type: FileType.custom, allowedExtensions: extensions);
    final path = r?.files.single.path;
    if (path == null) return const PickedFileResult();
    return _check(File(path));
  }

  Future<PickedFileResult> _check(File f) async {
    if (await f.length() > maxBytes) {
      return const PickedFileResult(error: 'حجم الملف أكبر من 5 ميجابايت');
    }
    return PickedFileResult(file: f);
  }
}
