import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileProvider extends ChangeNotifier {
  String name = '';
  String get getName => name;
  initilizeProfile() async {
    final prefs = await SharedPreferences.getInstance();
    name = prefs.getString('user_name') ?? '';
    notifyListeners();
  }

  void updateProfile({
    required String name,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    this.name = prefs.getString('user_name') ?? '';
    notifyListeners();
  }
}
