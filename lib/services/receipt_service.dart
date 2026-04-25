import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/participant.dart';

class ReceiptService {
  static Future<Uint8List> generateReceipt(Participant p) async {
    final pdf = pw.Document();
    final image = pw.MemoryImage(
      (await rootBundle.load('assets/receipt_design.png')).buffer.asUint8List(),
    );

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (pw.Context context) {
          return pw.Stack(
            children: [
              pw.Image(image, fit: pw.BoxFit.fill),
              pw.Positioned(
                left: 200, // Adjust these based on the template
                top: 385,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _buildText(p.year),
                    pw.SizedBox(height: 15),
                    _buildText(p.transactionDate),
                    pw.SizedBox(height: 15),
                    _buildText(p.paperId),
                    pw.SizedBox(height: 15),
                    _buildText(p.title, width: 300),
                    pw.SizedBox(height: 15),
                    _buildText(p.author),
                    pw.SizedBox(height: 15),
                    _buildText("INR ${p.amount}"),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    return await pdf.save();
  }

  static pw.Widget _buildText(String text, {double width = 500}) {
    return pw.Container(
      width: width,
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 12,
          color: PdfColors.grey800,
        ),
      ),
    );
  }
}
