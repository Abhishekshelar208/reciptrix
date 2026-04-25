import 'dart:typed_data';

enum ReceiptStatus { pending, generated, sent, failed }

class Participant {
  final String id;
  final String year;
  final String transactionDate;
  final String paperId;
  final String title;
  final String author;
  final String amount;
  final String email;
  ReceiptStatus status;
  String? pdfPath;
  Uint8List? pdfBytes;
  bool receiptGenerated;
  bool emailSent;

  Participant({
    required this.id,
    required this.year,
    required this.transactionDate,
    required this.paperId,
    required this.title,
    required this.author,
    required this.amount,
    required this.email,
    this.status = ReceiptStatus.pending,
    this.pdfPath,
    this.pdfBytes,
    this.receiptGenerated = false,
    this.emailSent = false,
  });

  factory Participant.fromMap(Map<String, dynamic> map, int index) {
    return Participant(
      id: DateTime.now().millisecondsSinceEpoch.toString() + index.toString(),
      year: map['Year']?.toString() ?? '',
      transactionDate: map['Transaction Date']?.toString() ?? '',
      paperId: map['Paper ID']?.toString() ?? '',
      title: map['Title of Paper']?.toString() ?? '',
      author: map['Name of Author']?.toString() ?? '',
      amount: map['Amount Paid']?.toString() ?? '0',
      email: map['Email ID']?.toString() ?? '',
    );
  }
}
