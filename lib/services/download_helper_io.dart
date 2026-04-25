import 'dart:io';
import 'package:file_picker/file_picker.dart';

class DownloadHelper {
  static Future<bool> download({
    required List<int> bytes,
    required String fileName,
  }) async {
    // First attempt: Save to Downloads folder automatically on Desktop
    if (Platform.isMacOS || Platform.isWindows || Platform.isLinux) {
      try {
        final downloadsPath = await _getDownloadsPath();
        if (downloadsPath != null) {
          final filePath = "$downloadsPath/$fileName";
          final file = File(filePath);
          await file.writeAsBytes(bytes);
          return true;
        }
      } catch (e) {
        // Fallback to file picker if automatic save fails
      }
    }

    // Second attempt: Use File Picker save dialog
    String? outputFile = await FilePicker.platform.saveFile(
      dialogTitle: 'Select where to save the file:',
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );

    if (outputFile != null) {
      final file = File(outputFile);
      await file.writeAsBytes(bytes);
      return true;
    }
    return false;
  }

  static Future<String?> _getDownloadsPath() async {
    try {
      if (Platform.isMacOS) {
        final home = Platform.environment['HOME'];
        if (home != null) {
          final dir = Directory("$home/Downloads");
          if (await dir.exists()) return dir.path;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
