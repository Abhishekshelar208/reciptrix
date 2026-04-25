import 'dart:async';

abstract class DownloadHelper {
  static Future<bool> download({
    required List<int> bytes,
    required String fileName,
  }) {
    throw UnimplementedError('DownloadHelper is not implemented for this platform.');
  }
}
