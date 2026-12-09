import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/localization/locale_cubit.dart';

class PickedFileResult {
  const PickedFileResult({this.file, this.error});
  final File? file;
  final String? error;
  bool get ok => file != null;
}

/// Result of the bytes-based pickers (safe on mobile, desktop AND web).
/// - cancelled by the user : bytes == null && name == null && error == null
/// - failed / too big       : error != null
class PickedBytesResult {
  const PickedBytesResult({this.bytes, this.name, this.size, this.error});
  final Uint8List? bytes; // only for images (documents are not loaded in memory)
  final String? name;
  final int? size; // in bytes
  final String? error;

  bool get cancelled => name == null && bytes == null && error == null;
}

/// Picks profile photos, syndicate cards, degree certificates and X-rays.
class FilePickerService {
  static const int maxBytes = 5 * 1024 * 1024; // 5 MB (matches the designs)

  // ── Existing API (unchanged) ────────────────────────────────────────────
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
      return PickedFileResult(error: LocaleCubit.strings.fileSizeIsLargerThan);
    }
    return PickedFileResult(file: f);
  }

  // ── New: bytes-based API ────────────────────────────────────────────────
  /// Picks a photo and returns it as (resized) bytes, ready to store in Hive.
  Future<PickedBytesResult> pickImageBytes({
    ImageSource source = ImageSource.gallery,
  }) async {
    try {
      final x = await ImagePicker().pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 800,
        maxHeight: 800,
      );
      if (x == null) return const PickedBytesResult();
      final bytes = await x.readAsBytes();
      if (bytes.length > maxBytes) {
        return PickedBytesResult(error: LocaleCubit.strings.imageSizeIsLargerThan);
      }
      return PickedBytesResult(bytes: bytes, name: x.name, size: bytes.length);
    } catch (_) {
      return PickedBytesResult(error: LocaleCubit.strings.couldNotPickTheImage);
    }
  }

  /// Picks a document (pdf / image) and returns only its name and size.
  /// TODO: upload the file (Firebase Storage) when the backend is connected.
  Future<PickedBytesResult> pickDocumentInfo({
    List<String> extensions = const ['jpg', 'jpeg', 'png', 'pdf'],
  }) async {
    try {
      final r = await FilePicker.platform
          .pickFiles(type: FileType.custom, allowedExtensions: extensions);
      final f = r?.files.single;
      if (f == null) return const PickedBytesResult();
      if (f.size > maxBytes) {
        return PickedBytesResult(error: LocaleCubit.strings.fileSizeIsLargerThan);
      }
      return PickedBytesResult(name: f.name, size: f.size);
    } catch (_) {
      return PickedBytesResult(error: LocaleCubit.strings.couldNotPickTheFile);
    }
  }
}
