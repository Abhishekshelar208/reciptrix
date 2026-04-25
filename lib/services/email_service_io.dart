import 'package:flutter/foundation.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import '../models/participant.dart';

class EmailService {
  static Future<bool> sendReceipt({
    required Participant participant,
    required Uint8List pdfBytes,
    required String smtpUser,
    required String smtpPass,
  }) async {
    final smtpServer = gmail(smtpUser, smtpPass);

    final message = Message()
      ..from = Address(smtpUser, 'Conference Organizing Committee')
      ..recipients.add(participant.email)
      ..subject = 'Payment Receipt – GLOBAL TECH CONVERGENCE: INTERNATIONAL CONFERENCE ON COMPUTING AND IT ADVANCEMENTS (DMCE-GTC)'
      ..text = '''Dear Participant,

Thank you for participating in the GLOBAL TECH CONVERGENCE: INTERNATIONAL CONFERENCE ON COMPUTING AND IT ADVANCEMENTS.

We have successfully received your registration payment.
Please find your payment receipt attached below.

You may view or download your receipt for future reference.

Best regards,
Conference Organizing Committee
DMCE'''
      ..attachments.add(StreamAttachment(
          Stream.fromIterable([pdfBytes]),
          'application/pdf',
        )
          ..location = Location.attachment
          ..fileName = 'Receipt_${participant.paperId}.pdf');

    try {
      final sendReport = await send(message, smtpServer);
      debugPrint('Message sent: $sendReport');
      return true;
    } on MailerException catch (e) {
      debugPrint('Message not sent.');
      for (var p in e.problems) {
        debugPrint('Problem: ${p.code}: ${p.msg}');
      }
      return false;
    }
  }
}
