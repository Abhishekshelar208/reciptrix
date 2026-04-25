import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../providers/receipt_provider.dart';
import '../models/participant.dart';
import '../widgets/stat_card.dart';
import '../widgets/receipt_table.dart';
import '../widgets/console_panel.dart';
import '../services/file_service.dart';
import '../services/receipt_service.dart';
import '../services/email_service.dart';
import 'dart:ui';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();

  Future<void> _handleImport(ReceiptProvider provider) async {
    try {
      provider.setLoading(true);
      final result = await FileService.pickAndParseExcel();
      if (result != null) {
        provider.setParticipants(result['participants'], result['fileName']);
        provider.addLog("Synchronized participant ledger: ${result['fileName']}", type: 'success');
      }
    } catch (e) {
      provider.addLog("System Fault: ${e.toString()}", type: 'error');
    } finally {
      provider.setLoading(false);
    }
  }

  Future<void> _handleGenerateAll(ReceiptProvider provider) async {
    if (provider.allParticipants.isEmpty) return;
    
    try {
      provider.setGenerating(true);
      provider.addLog("Initializing batch asset synthesis...", type: 'info');
      debugPrint("Generation Start: ${provider.allParticipants.length} records detected.");
      
      for (int i = 0; i < provider.allParticipants.length; i++) {
        var p = provider.allParticipants[i];
        debugPrint("Synthesizing Asset: [${p.paperId}] ${p.author}");
        
        final bytes = await ReceiptService.generateReceipt(p);
        p.pdfBytes = bytes;
        p.receiptGenerated = true;
        p.status = ReceiptStatus.generated;
        
        provider.updateParticipant(i, p);
        provider.addLog("Synthesized asset: ${p.paperId}", type: 'success');
        
        await Future.delayed(const Duration(milliseconds: 50));
      }
      provider.addLog("Synthesis complete: All assets generated", type: 'success');
      debugPrint("Generation Finished: Successfully synthesized all assets.");
    } catch (e) {
      provider.addLog("Generation Failed: ${e.toString()}", type: 'error');
      debugPrint("Generation Error: ${e.toString()}");
    } finally {
      provider.setGenerating(false);
    }
  }

  Future<void> _handleDispatchAll(ReceiptProvider provider) async {
    final generated = provider.allParticipants.where((p) => p.receiptGenerated).toList();
    if (generated.isEmpty) {
      provider.addLog("Warning: No assets available for dispatch", type: 'warning');
      debugPrint("Dispatch Error: No synthesized assets found.");
      return;
    }

    try {
      provider.setSending(true);
      if (kIsWeb) {
        provider.addLog("RUNNING IN WEB-SIMULATION MODE", type: 'warning');
        provider.addLog("Direct SMTP is blocked by browsers. Emails are simulated.", type: 'info');
      }
      provider.addLog("Beginning secure dispatch protocol...", type: 'info');
      debugPrint("Dispatch Start: Attempting to transmit ${generated.length} assets.");
      
      int successCount = 0;
      for (int i = 0; i < provider.allParticipants.length; i++) {
        var p = provider.allParticipants[i];
        if (!p.receiptGenerated || p.status == ReceiptStatus.sent) continue;

        debugPrint("Dispatching Asset: [${p.paperId}] to ${p.email}");
        
        // Hardcoded for demo/conversion, user should provide these
        final success = await EmailService.sendReceipt(
          participant: p,
          pdfBytes: p.pdfBytes!,
          smtpUser: "your-email@gmail.com", 
          smtpPass: "your-app-password",
        );

        if (success) {
          p.status = ReceiptStatus.sent;
          p.emailSent = true;
          successCount++;
          provider.addLog("Transmission successful: ${p.paperId}", type: 'success');
          debugPrint("Dispatch Successful: [${p.paperId}]");
        } else {
          p.status = ReceiptStatus.failed;
          provider.addLog("Transmission failure: ${p.paperId}", type: 'error');
          debugPrint("Dispatch Failed: [${p.paperId}]");
        }
        provider.updateParticipant(i, p);
      }
      provider.addLog("Dispatch protocol complete. Successful transmissions: $successCount", type: 'success');
      debugPrint("Dispatch Finished: $successCount assets transmitted successfully.");
    } catch (e) {
      provider.addLog("Dispatch Failed: ${e.toString()}", type: 'error');
      debugPrint("Dispatch System Error: ${e.toString()}");
    } finally {
      provider.setSending(false);
    }
  }

  Future<void> _handleDownloadSample(ReceiptProvider provider) async {
    try {
      provider.addLog("Initializing sample ledger template generation...", type: 'info');
      final success = await FileService.generateSampleExcel();
      if (success) {
        provider.addLog("Sample template exported successfully", type: 'success');
      }
    } catch (e) {
      provider.addLog("Export Fault: ${e.toString()}", type: 'error');
    }
  }

  Future<void> _handleDownloadAll(ReceiptProvider provider) async {
    final generated = provider.allParticipants.where((p) => p.receiptGenerated).toList();
    if (generated.isEmpty) {
      provider.addLog("Warning: No assets available for batch download", type: 'warning');
      return;
    }

    try {
      provider.addLog("Initializing batch asset packaging...", type: 'info');
      final success = await FileService.downloadAllReceipts(generated);
      if (success) {
        provider.addLog("Batch download successful: All assets packaged", type: 'success');
      } else {
        provider.addLog("Batch download failed: Could not create archive", type: 'error');
      }
    } catch (e) {
      provider.addLog("Batch Fault: ${e.toString()}", type: 'error');
    }
  }

  void _showDesignPreview() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Design Preview",
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) {
        return _DesignPreviewModal();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // ... rest of build method (no changes needed to structure)
    final provider = context.watch<ReceiptProvider>();
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Row(
        children: [
          // Sidebar
          _buildSidebar(),
          
          // Main Content
          Expanded(
            child: Column(
              children: [
                // Header
                _buildHeader(provider),
                
                // Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Stats Grid
                        const StatsGrid(),
                        
                        const SizedBox(height: 32),
                        
                        // Main Sections: Table and Console
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left Column: Table
                            Expanded(
                              flex: 8,
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text("Operational Ledger", 
                                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
                                      Row(
                                        children: [
                                          _buildLedgerAction(
                                            label: provider.isGenerating ? "Generating..." : "Generate All",
                                            icon: LucideIcons.fileCheck,
                                            onPressed: () => _handleGenerateAll(provider),
                                            isEnabled: provider.allParticipants.isNotEmpty && !provider.isGenerating,
                                            isPrimary: true,
                                          ),
                                          const SizedBox(width: 8),
                                            _buildLedgerAction(
                                              label: provider.isSending ? "Dispatching..." : "Secure Dispatch",
                                              icon: LucideIcons.mail,
                                              onPressed: () => _handleDispatchAll(provider),
                                              isEnabled: provider.allParticipants.any((p) => p.receiptGenerated) && !provider.isSending,
                                            ),
                                            const SizedBox(width: 8),
                                            _buildLedgerAction(
                                              label: "Download All",
                                              icon: LucideIcons.download,
                                              onPressed: () => _handleDownloadAll(provider),
                                              isEnabled: provider.allParticipants.any((p) => p.receiptGenerated),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 24),
                                  const ReceiptTable(),
                                ],
                              ),
                            ),
                            
                            const SizedBox(width: 32),
                            
                            // Right Column: Console
                            const Expanded(
                              flex: 4,
                              child: ConsolePanel(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLedgerAction({required String label, required IconData icon, required VoidCallback onPressed, bool isEnabled = true, bool isPrimary = false}) {
    return ElevatedButton.icon(
      onPressed: isEnabled ? onPressed : null,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: isPrimary ? const Color(0xFF4F46E5) : Colors.white,
        foregroundColor: isPrimary ? Colors.white : const Color(0xFF4F46E5),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: isPrimary ? BorderSide.none : const BorderSide(color: Color(0xFFC7D2FE)),
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 280,
      color: const Color(0xFF0F172A),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSidebarHeader(),
          const SizedBox(height: 48),
          _buildSidebarItem("Overview", LucideIcons.layoutDashboard, isActive: true),
          _buildSidebarItem("Performance", LucideIcons.activity),
          _buildSidebarItem("Queue", LucideIcons.mail),
          _buildSidebarItem("Configuration", LucideIcons.settings),
          const Spacer(),
          _buildSidebarFooter(),
        ],
      ),
    );
  }

  Widget _buildSidebarHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF4F46E5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(LucideIcons.fileText, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            const Text(
              "DMCE ",
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const Text(
              "Automator 2.0",
              style: TextStyle(color: Color(0xFF818CF8), fontSize: 20, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          "CONFERENCE MANAGEMENT V2.5",
          style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5),
        ),
      ],
    );
  }

  Widget _buildSidebarItem(String title, IconData icon, {bool isActive = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF4F46E5) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(icon, color: isActive ? Colors.white : const Color(0xFF94A3B8), size: 18),
        title: Text(
          title,
          style: TextStyle(
            color: isActive ? Colors.white : const Color(0xFF94A3B8),
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
        dense: true,
        horizontalTitleGap: 0,
      ),
    );
  }

  Widget _buildSidebarFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              const Text(
                "SYSTEM SHIELD ACTIVE",
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            "Secure Node: IAC-2026-DIST",
            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ReceiptProvider provider) {
    return Container(
      height: 80,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        children: [
          // Search
          Container(
            width: 320,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF1F5F9)),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: provider.updateSearch,
              decoration: const InputDecoration(
                hintText: "Search records...",
                hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                icon: Icon(LucideIcons.search, color: Color(0xFF94A3B8), size: 18),
                border: InputBorder.none,
              ),
            ),
          ),
          
          const Spacer(),
          
          // Action Buttons
          HeaderActions(
            provider: provider,
            onShowDesign: _showDesignPreview,
            onImport: () => _handleImport(provider),
            onDownloadSample: () => _handleDownloadSample(provider),
          ),
        ],
      ),
    );
  }
}

class _DesignPreviewModal extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Center(
        child: Container(
          width: 800,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 40, offset: const Offset(0, 20)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "Receipt Design Preview",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                      ),
                      Text(
                        "How the generated certificate will look for participants",
                        style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(LucideIcons.x, color: Color(0xFF94A3B8)),
                    hoverColor: const Color(0xFFFEE2E2),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Flexible(
                child: SingleChildScrollView(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset('assets/receipt_design.png', fit: BoxFit.contain),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HeaderActions extends StatelessWidget {
  final ReceiptProvider provider;
  final VoidCallback onShowDesign;
  final VoidCallback onImport;
  final VoidCallback onDownloadSample;

  const HeaderActions({
    super.key,
    required this.provider,
    required this.onShowDesign,
    required this.onImport,
    required this.onDownloadSample,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildButton(
          title: "View Design",
          icon: LucideIcons.eye,
          onPressed: onShowDesign,
        ),
        const SizedBox(width: 12),
        _buildButton(
          title: "Reset",
          icon: LucideIcons.refreshCw,
          onPressed: provider.reset,
        ),
        const SizedBox(width: 12),
        const VerticalDivider(width: 1, indent: 20, endIndent: 20, color: Color(0xFFF1F5F9)),
        const SizedBox(width: 12),
        _buildButton(
          title: "Sample Sheet",
          icon: LucideIcons.download,
          onPressed: onDownloadSample,
        ),
        const SizedBox(width: 12),
        _buildButton(
          title: provider.fileName.isEmpty ? "Import Excel" : "Replace Data",
          icon: LucideIcons.upload,
          isPrimary: true,
          onPressed: onImport,
          isLoading: provider.isLoading,
        ),
      ],
    );
  }

  Widget _buildButton({
    required String title,
    required IconData icon,
    required VoidCallback onPressed,
    bool isPrimary = false,
    bool isLoading = false,
  }) {
    return ElevatedButton.icon(
      onPressed: isLoading ? null : onPressed,
      icon: isLoading 
        ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
        : Icon(icon, size: 16, color: isPrimary ? Colors.white : const Color(0xFF1E293B)),
      label: Text(title),
      style: ElevatedButton.styleFrom(
        backgroundColor: isPrimary ? const Color(0xFF4F46E5) : Colors.white,
        foregroundColor: isPrimary ? Colors.white : const Color(0xFF1E293B),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: isPrimary ? BorderSide.none : const BorderSide(color: Color(0xFFF1F5F9)),
        ),
      ),
    );
  }
}

class StatsGrid extends StatelessWidget {
  const StatsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReceiptProvider>();
    final data = provider.participants;
    
    return Row(
      children: [
        Expanded(child: StatCard(
          title: "Synchronized",
          value: data.length.toString(),
          icon: LucideIcons.fileSpreadsheet,
          color: const Color(0xFF4F46E5),
        )),
        const SizedBox(width: 24),
        Expanded(child: StatCard(
          title: "Synthesized",
          value: data.where((p) => p.receiptGenerated).length.toString(),
          icon: LucideIcons.fileCheck,
          color: const Color(0xFF0EA5E9),
        )),
        const SizedBox(width: 24),
        Expanded(child: StatCard(
          title: "Dispatched",
          value: data.where((p) => p.status == ReceiptStatus.sent).length.toString(),
          icon: LucideIcons.send,
          color: const Color(0xFF10B981),
        )),
        const SizedBox(width: 24),
        Expanded(child: StatCard(
          title: "Faults",
          value: data.where((p) => p.status == ReceiptStatus.failed).length.toString(),
          icon: LucideIcons.aArrowDown,
          color: const Color(0xFFF43F5E),
        )),
      ],
    );
  }
}
