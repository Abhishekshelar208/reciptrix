import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:archive/archive.dart';
import '../models/participant.dart';
import 'download_helper.dart';

class FileService {
  static Future<Map<String, dynamic>?> pickAndParseExcel() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
      withData: true, // Required for web to get bytes
    );

    if (result != null) {
      final bytes = result.files.single.bytes;
      final fileName = result.files.single.name;
      
      if (bytes == null) {
        throw Exception("Could not read file data.");
      }

      var excel = Excel.decodeBytes(bytes);
      List<Participant> participants = [];
      
      String sheetName = excel.tables.keys.first;
      var table = excel.tables[sheetName]!;

      if (table.maxRows > 1) {
        var headerRow = table.rows[0];
        List<String> headers = headerRow.map((cell) => cell?.value?.toString() ?? "").toList();

        const required = ["Year", "Transaction Date", "Paper ID", "Title of Paper", "Name of Author", "Amount Paid", "Email ID"];
        List<String> missing = required.where((col) => !headers.contains(col)).toList();

        if (missing.isNotEmpty) {
          throw Exception("Missing columns: ${missing.join(', ')}");
        }

        for (int i = 1; i < table.maxRows; i++) {
          var row = table.rows[i];
          Map<String, dynamic> rowData = {};
          for (int j = 0; j < headers.length; j++) {
            rowData[headers[j]] = row[j]?.value;
          }
          participants.add(Participant.fromMap(rowData, i));
        }
      }

      return {'participants': participants, 'fileName': fileName};
    }
    return null;
  }

  static Future<bool> generateSampleExcel() async {
    var excel = Excel.createExcel();
    Sheet sheetObject = excel['Sheet1'];

    List<String> headers = [
      "Year",
      "Transaction Date",
      "Paper ID",
      "Title of Paper",
      "Name of Author",
      "Amount Paid",
      "Email ID"
    ];

    for (int i = 0; i < headers.length; i++) {
      var cell = sheetObject.cell(
          CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
      cell.value = TextCellValue(headers[i]);
    }

    List<List<String>> data = [
      ["2026", "2026-03-10", "IAC-2026-101", "Advanced AI Resilience in Distributed Systems", "Dr. Alan Turing", "2500", "turing.a@nexus-inst.edu"],
      ["2026", "2026-03-11", "IAC-2026-102", "Neural Network Pruning Strategies", "Prof. Grace Hopper", "1800", "hopper.g@cobol-found.org"],
      ["2026", "2026-03-12", "IAC-2026-103", "Quantum Computing for Optimization", "Richard Feynman", "3200", "feynman@quantum-physics.edu"],
      ["2025", "2025-11-05", "IAC-2025-892", "Blockhain Interoperability in 6G", "Satoshi Nakamoto", "1500", "satoshi@p2p-labs.io"],
      ["2026", "2026-03-14", "IAC-2026-104", "Ethical AI Governance Frameworks", "Dr. Timnit Gebru", "2100", "gebru.t@ethics-ai.com"],
      ["2026", "2026-03-15", "IAC-2026-105", "Large Language Model Parameter Efficiency", "Andrej Karpathy", "2900", "karpathy@tesla-vision.ai"],
      ["2026", "2026-03-16", "IAC-2026-106", "Robotic Process Automation in Healthcare", "Florence Nightingale", "1200", "nightingale@nurse-tech.org"],
      ["2026", "2026-03-17", "IAC-2026-107", "Zero-Knowledge Proofs in Web3", "Vitalik Buterin", "4500", "vitalik@ethereum.org"],
      ["2026", "2026-03-18", "IAC-2026-108", "Cybersecurity in the Age of Quantum", "Edward Snowden", "1900", "edward@privacy-advocates.net"],
      ["2026", "2026-03-19", "IAC-2026-109", "Sustainable Data Center Architectures", "Margaret Hamilton", "2300", "hamilton.m@apollo-systems.gov"],
    ];

    for (int i = 0; i < data.length; i++) {
      var row = data[i];
      for (int j = 0; j < row.length; j++) {
        var cell = sheetObject.cell(
            CellIndex.indexByColumnRow(columnIndex: j, rowIndex: i + 1));
        cell.value = TextCellValue(row[j]);
      }
    }

    final bytes = excel.encode();
    if (bytes == null) return false;

    return await DownloadHelper.download(
      bytes: bytes,
      fileName: 'sample_participants.xlsx',
    );
  }

  static Future<bool> downloadAllReceipts(List<Participant> participants) async {
    final zipEncoder = ZipEncoder();
    final archive = Archive();

    for (var p in participants) {
      if (p.receiptGenerated && p.pdfBytes != null) {
        final filename = "${p.paperId}_${p.author.replaceAll(' ', '_')}.pdf";
        archive.addFile(ArchiveFile(filename, p.pdfBytes!.length, p.pdfBytes!));
      }
    }

    if (archive.isEmpty) return false;

    final zipBytes = zipEncoder.encode(archive);
    if (zipBytes == null) return false;

    return await DownloadHelper.download(
      bytes: Uint8List.fromList(zipBytes),
      fileName: 'receipts_batch.zip',
    );
  }

  static Future<bool> downloadReceipt(Participant p) async {
    if (!p.receiptGenerated || p.pdfBytes == null) return false;

    final filename = "${p.paperId}_${p.author.replaceAll(' ', '_')}.pdf";
    return await DownloadHelper.download(
      bytes: p.pdfBytes!,
      fileName: filename,
    );
  }
}
