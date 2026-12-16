import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Persists captured/picked receipt images locally inside app documents storage.
class ImageStorageService {
  const ImageStorageService();

  /// Copies [sourcePath] into the app's persistent `receipts` directory.
  Future<String> persistImage(String sourcePath) async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final receiptsDir = Directory(p.join(appDocDir.path, 'receipts'));
    if (!await receiptsDir.exists()) {
      await receiptsDir.create(recursive: true);
    }

    // If the file is already inside our persistent receipts folder, keep it as-is.
    if (p.isWithin(receiptsDir.path, sourcePath)) {
      return sourcePath;
    }

    final ext = p.extension(sourcePath).isEmpty ? '.jpg' : p.extension(sourcePath);
    final fileName = 'receipt_${DateTime.now().microsecondsSinceEpoch}$ext';
    final destPath = p.join(receiptsDir.path, fileName);
    await File(sourcePath).copy(destPath);
    return destPath;
  }

  /// Deletes a persisted receipt image file if it exists inside app documents.
  Future<void> deleteImage(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) return;
    try {
      final appDocDir = await getApplicationDocumentsDirectory();
      final receiptsDirPath = p.join(appDocDir.path, 'receipts');
      if (!p.isWithin(receiptsDirPath, imagePath)) return;

      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Ignore cleanup errors on already-removed files.
    }
  }
}
