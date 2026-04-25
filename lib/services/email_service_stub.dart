import 'dart:async';
import 'dart:typed_data';
import '../models/participant.dart';

abstract class EmailService {
  static Future<bool> sendReceipt({
    required Participant participant,
    required Uint8List pdfBytes,
    required String smtpUser,
    required String smtpPass,
  }) {
    throw UnimplementedError('EmailService is not implemented for this platform.');
  }
}
