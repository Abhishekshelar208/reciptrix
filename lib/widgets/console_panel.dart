import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/receipt_provider.dart';
import '../models/participant.dart';

class ConsolePanel extends StatelessWidget {
  const ConsolePanel({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReceiptProvider>();
    final logs = provider.logs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            Icon(LucideIcons.activity, color: Colors.amber, size: 20),
            SizedBox(width: 12),
            Text("Intelligence Console", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          height: 300,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(16),
          ),
          child: logs.isEmpty
              ? const Center(
                  child: Text(
                    "SYSTEM LISTENING...",
                    style: TextStyle(color: Color(0xFF475569), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 3),
                  ),
                )
              : ListView.builder(
                  itemCount: logs.length,
                  itemBuilder: (context, index) {
                    final log = logs[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 12, height: 1.5),
                          children: [
                            TextSpan(
                              text: "[${DateFormat('HH:mm:ss').format(log.time)}] ",
                              style: const TextStyle(color: Color(0xFF475569)),
                            ),
                            TextSpan(
                              text: "[SYSTEM] ",
                              style: TextStyle(color: _getLogColor(log.type)),
                            ),
                            TextSpan(
                              text: log.message,
                              style: const TextStyle(color: Color(0xFF94A3B8)),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        
        const SizedBox(height: 24),
        
        // Distribution Health Card
        _buildHealthCard(provider),
      ],
    );
  }

  Color _getLogColor(String type) {
    switch (type) {
      case 'success': return const Color(0xFF4ADE80);
      case 'error': return const Color(0xFFF87171);
      case 'warning': return const Color(0xFFFBBF24);
      case 'info':
      default: return const Color(0xFF38BDF8);
    }
  }

  Widget _buildHealthCard(ReceiptProvider provider) {
    final sentCount = provider.allParticipants.where((p) => p.status == ReceiptStatus.sent).length;
    final total = provider.allParticipants.length;
    final progress = total == 0 ? 0.0 : sentCount / total;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF4F46E5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "DISTRIBUTION HEALTH",
            style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "${(progress * 100).toInt()}%",
                style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900),
              ),
              const SizedBox(width: 12),
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  "QUEUE FULFILLMENT",
                  style: TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}
