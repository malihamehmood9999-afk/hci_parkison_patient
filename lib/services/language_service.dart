import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageService with ChangeNotifier {
  static const String _langKey = 'selected_language';
  String _currentLocale = 'en';

  String get currentLocale => _currentLocale;

  LanguageService() {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLocale = prefs.getString(_langKey) ?? 'en';
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    _currentLocale = _currentLocale == 'en' ? 'ur' : 'en';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, _currentLocale);
    notifyListeners();
  }

  String translate(String key) {
    return _translations[_currentLocale]?[key] ?? key;
  }

  final Map<String, Map<String, String>> _translations = {
    'en': {
      'app_name': 'LevoMove',
      'home': 'Home',
      'meds': 'Meds',
      'exercise': 'Exercise',
      'track': 'Track',
      'profile': 'Profile',
      'rescue_btn': 'I NEED RESCUE / SOS',
      'on_status': 'Status: ON',
      'off_status': 'Status: OFF',
      'meds_pending': 'medication pending',
      'daily_goals': 'Daily Goals',
      'quick_actions': 'Quick Actions',
      'add_med': 'Add Med',
      'levo_ai': 'Levo AI',
      'how_to_perform': 'How to Perform',
      'complete_session': 'COMPLETE SESSION',
      'settings': 'Settings',
      'dark_mode': 'Dark Mode',
      'urdu_lang': 'Urdu Language',
      'hello': 'Hello',
      'streak': 'Day Streak',
    },
    'ur': {
      'app_name': 'لیوو موو',
      'home': 'ہوم',
      'meds': 'دوائیاں',
      'exercise': 'ورزش',
      'track': 'ٹریکنگ',
      'profile': 'پروفائل',
      'rescue_btn': 'مجھے مدد چاہیے / SOS',
      'on_status': 'حالت: آن (ٹھیک)',
      'off_status': 'حالت: آف (سخت)',
      'meds_pending': 'دوائیاں باقی ہیں',
      'daily_goals': 'روزانہ کے اہداف',
      'quick_actions': 'فوری بٹن',
      'add_med': 'دوا شامل کریں',
      'levo_ai': 'لیوو اے آئی',
      'how_to_perform': 'کیسے کرنا ہے',
      'complete_session': 'ورزش مکمل',
      'settings': 'سیٹنگز',
      'dark_mode': 'ڈارک موڈ',
      'urdu_lang': 'اردو زبان',
      'hello': 'سلام',
      'streak': 'دنوں کا تسلسل',
    }
  };
}
