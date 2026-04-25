import 'dart:convert';
// ignore: avoid_web_libraries_in_dart
import 'dart:html' as html;

class DownloadHelper {
  static Future<bool> download({
    required List<int> bytes,
    required String fileName,
  }) async {
    try {
      final base64Content = base64Encode(bytes);
      final url = 'data:application/octet-stream;base64,$base64Content';
      
      final anchor = html.AnchorElement(href: url)
        ..setAttribute("download", fileName)
        ..click();
        
      return true;
    } catch (e) {
      return false;
    }
  }
}
