import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../providers/receipt_provider.dart';
import '../models/participant.dart';
import '../services/file_service.dart';

class ReceiptTable extends StatelessWidget {
  const ReceiptTable({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReceiptProvider>();
    final participants = provider.participants;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          // Table Header
          _buildHeader(),
          
          // Table Body
          if (participants.isEmpty)
            _buildEmptyState()
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: participants.length,
              separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
              itemBuilder: (context, index) => _buildRow(context, participants[index]),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Row(
        children: const [
          Expanded(flex: 3, child: _HeaderText("Participant / ID")),
          Expanded(flex: 2, child: _HeaderText("Session")),
          Expanded(flex: 2, child: _HeaderText("Valuation")),
          Expanded(flex: 2, child: _HeaderText("Pipeline Status")),
          Expanded(flex: 1, child: _HeaderText("Actions")),
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, Participant p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Row(
        children: [
          // Participant / ID
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.author, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                Text(p.paperId, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          // Session
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.year, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                Text(p.transactionDate.toUpperCase(), style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8), fontWeight: FontWeight.w900, letterSpacing: -0.5)),
              ],
            ),
          ),
          // Valuation
          Expanded(
            flex: 2,
            child: Text("₹${p.amount}", style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
          ),
          // Status
          Expanded(
            flex: 2,
            child: _StatusPill(status: p.status),
          ),
          // Actions
          Expanded(
            flex: 1,
            child: IconButton(
              icon: Icon(
                LucideIcons.download, 
                size: 18, 
                color: p.receiptGenerated ? const Color(0xFF4F46E5) : const Color(0xFF94A3B8),
              ),
              onPressed: p.receiptGenerated ? () => _handleDownload(context, p) : null,
              hoverColor: const Color(0xFFEEF2FF),
              tooltip: p.receiptGenerated ? 'Download Receipt' : 'Generate receipt first',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleDownload(BuildContext context, Participant p) async {
    final provider = context.read<ReceiptProvider>();
    try {
      provider.addLog("Initializing individual asset download: ${p.paperId}", type: 'info');
      final success = await FileService.downloadReceipt(p);
      if (success) {
        provider.addLog("Asset download successful: ${p.paperId}", type: 'success');
      }
    } catch (e) {
      provider.addLog("Download Fault: ${e.toString()}", type: 'error');
    }
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: Center(
        child: Column(
          children: [
            Icon(LucideIcons.fileSpreadsheet, size: 64, color: Colors.grey[200]),
            const SizedBox(height: 16),
            const Text("Awaiting Data Injection", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
            const Text("Import an Excel file to initialize the ledger", style: TextStyle(color: Color(0xFF94A3B8))),
          ],
        ),
      ),
    );
  }
}

class _HeaderText extends StatelessWidget {
  final String text;
  const _HeaderText(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF64748B), letterSpacing: 0.5),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final ReceiptStatus status;
  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color text;
    String label = status.name;

    switch (status) {
      case ReceiptStatus.sent:
        bg = const Color(0xFFD1FAE5);
        text = const Color(0xFF065F46);
        break;
      case ReceiptStatus.generated:
        bg = const Color(0xFFDBEAFE);
        text = const Color(0xFF1E40AF);
        break;
      case ReceiptStatus.failed:
        bg = const Color(0xFFFEE2E2);
        text = const Color(0xFF991B1B);
        break;
      default:
        bg = const Color(0xFFF3F4F6);
        text = const Color(0xFF374151);
    }

    return UnconstrainedBox(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
        child: Text(
          label.toUpperCase(),
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: text),
        ),
      ),
    );
  }
}
