import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLanguage extends ChangeNotifier {
  AppLanguage._();

  static final AppLanguage instance =
  AppLanguage._();

  // =========================================================
  // LANGUAGE CONSTANTS
  // =========================================================

  static const Locale marathi =
  Locale('mr');

  static const Locale hindi =
  Locale('hi');

  static const Locale english =
  Locale('en');

  // =========================================================
  // DEFAULT LANGUAGE
  // =========================================================

  static const Locale defaultLocale =
      marathi;

  // =========================================================
  // STORAGE KEY
  // =========================================================

  static const String _languageKey =
      'selected_language';

  // =========================================================
  // CURRENT LANGUAGE
  // =========================================================

  Locale _locale = defaultLocale;

  Locale get locale => _locale;

  // =========================================================
  // INITIALIZE
  // =========================================================

  Future<void> initialize() async {
    final SharedPreferences preferences =
    await SharedPreferences.getInstance();

    final String? savedLanguage =
    preferences.getString(_languageKey);

    if (savedLanguage == null ||
        savedLanguage.isEmpty) {
      _locale = defaultLocale;
      return;
    }

    switch (savedLanguage) {
      case 'mr':
        _locale = marathi;
        break;

      case 'hi':
        _locale = hindi;
        break;

      case 'en':
        _locale = english;
        break;

      default:
        _locale = defaultLocale;
    }
  }

  // =========================================================
  // SET LANGUAGE
  // =========================================================

  Future<void> setLanguage(
      Locale locale,
      ) async {
    if (locale.languageCode != 'mr' &&
        locale.languageCode != 'hi' &&
        locale.languageCode != 'en') {
      return;
    }

    if (_locale.languageCode ==
        locale.languageCode) {
      return;
    }

    _locale = locale;

    final SharedPreferences preferences =
    await SharedPreferences.getInstance();

    await preferences.setString(
      _languageKey,
      locale.languageCode,
    );

    notifyListeners();
  }

  // =========================================================
  // RESET TO MARATHI
  // =========================================================

  Future<void> resetToMarathi() async {
    await setLanguage(marathi);
  }
}