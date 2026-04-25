import 'package:flutter/material.dart';
import '../models/participant.dart';

class LogEntry {
  final String message;
  final String type; // info, success, error, warning
  final DateTime time;

  LogEntry(this.message, this.type) : time = DateTime.now();
}

class ReceiptProvider with ChangeNotifier {
  List<Participant> _participants = [];
  List<LogEntry> _logs = [];
  bool _isLoading = false;
  bool _isGenerating = false;
  bool _isSending = false;
  String _fileName = "";
  String _searchTerm = "";

  List<Participant> get participants => _participants.where((p) {
    return p.author.toLowerCase().contains(_searchTerm.toLowerCase()) ||
           p.paperId.toLowerCase().contains(_searchTerm.toLowerCase());
  }).toList();

  List<Participant> get allParticipants => _participants;
  List<LogEntry> get logs => _logs;
  bool get isLoading => _isLoading;
  bool get isGenerating => _isGenerating;
  bool get isSending => _isSending;
  String get fileName => _fileName;

  void addLog(String message, {String type = 'info'}) {
    _logs.add(LogEntry(message, type));
    notifyListeners();
  }

  void setParticipants(List<Participant> list, String name) {
    _participants = list;
    _fileName = name;
    addLog("Successfully synchronized ${list.length} participant records", type: 'success');
    notifyListeners();
  }

  void updateSearch(String term) {
    _searchTerm = term;
    notifyListeners();
  }

  void reset() {
    _participants = [];
    _logs = [];
    _fileName = "";
    _searchTerm = "";
    addLog("System reset complete", type: 'info');
    notifyListeners();
  }

  void setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void setGenerating(bool val) {
    _isGenerating = val;
    notifyListeners();
  }

  void setSending(bool val) {
    _isSending = val;
    notifyListeners();
  }
  
  void updateParticipant(int index, Participant p) {
    // Find index in main list
    int mainIdx = _participants.indexWhere((item) => item.id == p.id);
    if (mainIdx != -1) {
      _participants[mainIdx] = p;
      notifyListeners();
    }
  }
}
