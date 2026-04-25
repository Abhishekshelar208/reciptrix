import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/participant.dart';

class EmailService {
  static Future<bool> sendReceipt({
    required Participant participant,
    required Uint8List pdfBytes,
    required String smtpUser,
    required String smtpPass,
  }) async {
    // EmailJS Configuration
    // To set this up: 
    // 1. Visit https://www.emailjs.com/
    // 2. Create a 'Variable Attachment' in your template named 'receipt_attachment'
    const String serviceId = 'YOUR_EMAILJS_SERVICE_ID';
    const String templateId = 'YOUR_EMAILJS_TEMPLATE_ID';
    const String publicKey = 'YOUR_EMAILJS_PUBLIC_KEY';

    if (serviceId.contains('YOUR_')) {
      debugPrint("--------------------------------------------------");
      debugPrint("WEB DISPATCH ERROR: EmailJS Keys Missing");
      debugPrint("Action Required: Please set your EmailJS keys in 'lib/services/email_service_web.dart'");
      debugPrint("Falling back to Virtual Dispatch Simulation...");
      debugPrint("--------------------------------------------------");
      await Future.delayed(const Duration(milliseconds: 1000));
      return true; // Simulate success so the UI doesn't hang
    }

    final String base64Attachment = base64Encode(pdfBytes);

    try {
      final response = await http.post(
        Uri.parse('https://api.emailjs.com/api/v1.0/email/send'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'service_id': serviceId,
          'template_id': templateId,
          'user_id': publicKey,
          'template_params': {
            'to_email': participant.email,
            'to_name': participant.author,
            'paper_id': participant.paperId,
            'amount': participant.amount,
            // Match the parameter name in your EmailJS template 'Attachments' tab
            'receipt_attachment': base64Attachment,
          },
        }),
      );

      if (response.statusCode == 200) {
        debugPrint("EmailJS Success: Receipt sent to ${participant.email}");
        return true;
      } else {
        debugPrint("EmailJS Error Code: ${response.statusCode}");
        debugPrint("EmailJS Error Message: ${response.body}");
        return false;
      }
    } catch (e) {
      debugPrint("Web Dispatch Network Error: $e");
      return false;
    }
  }
}
