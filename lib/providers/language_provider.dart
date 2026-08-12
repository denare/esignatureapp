import 'package:flutter/material.dart';
import 'package:e_signature_app/utils/database_helper.dart';

enum AppLanguage { swahili, english }

class LanguageProvider with ChangeNotifier {
  AppLanguage _currentLanguage = AppLanguage.swahili;

  AppLanguage get currentLanguage => _currentLanguage;
  bool get isSwahili => _currentLanguage == AppLanguage.swahili;

  LanguageProvider() {
    _loadLanguageFromDb();
  }

  Future<void> _loadLanguageFromDb() async {
    final langStr = await DatabaseHelper().getLanguage();
    _currentLanguage = langStr == 'english' ? AppLanguage.english : AppLanguage.swahili;
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage language) async {
    _currentLanguage = language;
    await DatabaseHelper().setLanguage(language == AppLanguage.english ? 'english' : 'swahili');
    notifyListeners();
  }

  String tr(String swahiliText, String englishText) {
    return _currentLanguage == AppLanguage.swahili ? swahiliText : englishText;
  }
}
