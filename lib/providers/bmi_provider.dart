import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/bmi_record.dart';

class BmiProvider extends ChangeNotifier {
  List<BmiRecord> _records = [];

  List<BmiRecord> get records => List.unmodifiable(_records);
  BmiRecord? get latest => _records.isNotEmpty ? _records.last : null;

  BmiProvider() {
    _loadFromPrefs();
  }

  Future<void> addRecord(
      {required double heightCm, required double weightKg}) async {
    final record = BmiRecord.create(heightCm: heightCm, weightKg: weightKg);
    _records.add(record);
    await _saveToPrefs();
    notifyListeners();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('bmi_records');
    if (raw == null || raw.isEmpty) {
      _records = [];
      notifyListeners();
      return;
    }
    try {
      final List list = jsonDecode(raw);
      _records = list.map((e) => BmiRecord.fromJson(e)).toList();
    } catch (_) {
      _records = [];
      await prefs.remove('bmi_records');
    }
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(_records.map((e) => e.toJson()).toList());
    await prefs.setString('bmi_records', raw);
  }
}
