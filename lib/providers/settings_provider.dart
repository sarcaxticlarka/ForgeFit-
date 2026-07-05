import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider with ChangeNotifier {
  late SharedPreferences _prefs;
  
  final String _currentLocale = 'en';
  bool _isInitialized = false;
  String _userName = 'Sophia Muller';

  String get currentLocale => _currentLocale;
  bool get isInitialized => _isInitialized;
  bool get isArabic => false;
  String get userName => _userName;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _userName = _prefs.getString('user_name') ?? 'Sophia Muller';
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> updateUserName(String newName) async {
    _userName = newName;
    await _prefs.setString('user_name', newName);
    notifyListeners();
  }

  Future<void> setLocale(String localeCode) async {
    // No-op as language toggle is removed
  }

  void toggleLanguage() {
    // No-op
  }
}
