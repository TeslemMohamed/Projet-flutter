import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationService extends ChangeNotifier {
  static const String _localeKey = 'app_locale';
  static const List<String> supportedLanguages = ['fr', 'en', 'es', 'ar'];
  
  // CORRECTION 1: Changer List en Map pour languageNames
  static const Map<String, String> languageNames = {
    'fr': 'Français',
    'en': 'English',
    'es': 'Español',
    'ar': 'العربية',
  };

  Locale _locale = const Locale('fr');
  
  // Instance statique pour accès global
  static LocalizationService? _instance;

  Locale get locale => _locale;
  String get currentLanguageCode => _locale.languageCode;
  String get currentLanguageName => languageNames[_locale.languageCode] ?? 'Français';

  LocalizationService() {
    _instance = this; // CORRECTION 2: Initialiser l'instance
    _loadSavedLocale();
  }

  // Getter statique pour l'instance
  static LocalizationService get instance {
    if (_instance == null) {
      _instance = LocalizationService();
    }
    return _instance!;
  }

  Future<void> _loadSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLocale = prefs.getString(_localeKey);
      if (savedLocale != null && supportedLanguages.contains(savedLocale)) {
        _locale = Locale(savedLocale);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Erreur chargement langue: $e');
    }
  }

  Future<void> setLocale(String languageCode) async {
    if (supportedLanguages.contains(languageCode)) {
      _locale = Locale(languageCode);
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_localeKey, languageCode);
      } catch (e) {
        debugPrint('Erreur sauvegarde langue: $e');
      }
      notifyListeners();
    }
  }

  // CORRECTION 3: Rendre la méthode non-statique ou utiliser l'instance
  String translate(String key, {List<String>? args}) {
    return LocalizationService.translateStatic(key, locale: _locale, args: args);
  }

  // Méthode statique pour la traduction
  static String translateStatic(String key, {Locale? locale, List<String>? args}) {
    final translations = _translations[key];
    if (translations == null) {
      debugPrint('Traduction manquante pour: $key');
      return key;
    }
    
    final langCode = locale?.languageCode ?? _instance?._locale.languageCode ?? 'fr';
    String text = translations[langCode] ?? translations['fr']!;
    
    if (args != null) {
      for (int i = 0; i < args.length; i++) {
        text = text.replaceAll('{$i}', args[i]);
      }
    }
    
    return text;
  }

  // Dictionnaire de traductions (gardez tout le contenu que vous avez)
  static const Map<String, Map<String, String>> _translations = {
    // ... tout votre contenu de traductions
    // (je n'ai pas tout recopié pour garder la réponse concise)
  };
}

// Extension pour faciliter l'utilisation
extension Translate on String {
  String tr({List<String>? args}) {
    // Utiliser l'instance actuelle ou créer une nouvelle
    return LocalizationService.instance.translate(this, args: args);
  }
}