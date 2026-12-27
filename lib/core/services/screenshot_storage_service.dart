import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Persists picked chart screenshots inside app-internal storage so files
/// survive gallery cleanup and temporary cache eviction.
class ScreenshotStorageService {
  ScreenshotStorageService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;
  final _uuid = const Uuid();

  Future<String?> pickAndSave({
    ImageSource source = ImageSource.gallery,
  }) async {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 90,
      maxWidth: 2400,
    );
    if (picked == null) return null;
    return persistFile(picked.path);
  }

  Future<String> persistFile(String sourcePath) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final screenshotsDir = Directory(p.join(docsDir.path, 'screenshots'));
    if (!await screenshotsDir.exists()) {
      await screenshotsDir.create(recursive: true);
    }
    final ext = p.extension(sourcePath).isNotEmpty
        ? p.extension(sourcePath)
        : '.png';
    final destPath = p.join(screenshotsDir.path, '${_uuid.v4()}$ext');
    await File(sourcePath).copy(destPath);
    return destPath;
  }

  Future<void> deleteIfExists(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Ignore cleanup errors for missing/external files.
    }
  }
}
