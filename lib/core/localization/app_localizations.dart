import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'en.dart';
import 'hi.dart';
import 'mr.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static const LocalizationsDelegate<AppLocalizations> delegate =
  _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>>
  localizationsDelegates = [
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = [
    Locale('mr'),
    Locale('hi'),
    Locale('en'),
  ];

  static AppLocalizations of(BuildContext context) {
    final AppLocalizations? result =
    Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );

    if (result == null) {
      throw FlutterError(
        'AppLocalizations could not be found in the widget tree.',
      );
    }

    return result;
  }

  // =========================================================
  // APP
  // =========================================================

  String get appName => _value('appName');

  // =========================================================
  // SETTINGS
  // =========================================================

  String get settings => _value('settings');

  String get language => _value('language');

  String get chooseLanguage =>
      _value('chooseLanguage');

  String get choosePreferredLanguage =>
      _value('choosePreferredLanguage');

  String get chooseAppLanguage =>
      _value('chooseAppLanguage');

  String get languageSelected =>
      _value('languageSelected');

  String get marathi =>
      _value('marathi');

  String get hindi =>
      _value('hindi');

  String get english =>
      _value('english');

  String get backupRestore =>
      _value('backupRestore');

  String get backupRestoreSubtitle =>
      _value('backupRestoreSubtitle');

  String get aboutApp =>
      _value('aboutApp');

  String get aboutAppSubtitle =>
      _value('aboutAppSubtitle');

  String get general =>
      _value('general');

  String get data =>
      _value('data');

  String get about =>
      _value('about');

  // =========================================================
  // COMMON
  // =========================================================

  String get today =>
      _value('today');

  // =========================================================
  // FARM
  // =========================================================

  String get farms =>
      _value('farms');

  String get plots =>
      _value('plots');

  String get farmSummary =>
      _value('farmSummary');

  // =========================================================
  // MEDICINES
  // =========================================================

  String get medicines =>
      _value('medicines');

  String get medicinesAvailable =>
      _value('medicinesAvailable');

  // =========================================================
  // SPRAY
  // =========================================================

  String get addSpray =>
      _value('addSpray');

  String get sprayHistory =>
      _value('sprayHistory');

  String get spraySummary =>
      _value('spraySummary');

  String get totalSprays =>
      _value('totalSprays');

  String get thisMonth =>
      _value('thisMonth');

  // =========================================================
  // REMINDERS
  // =========================================================

  String get reminders =>
      _value('reminders');

  String get upcomingReminders =>
      _value('upcomingReminders');

  String get noUpcomingReminders =>
      _value('noUpcomingReminders');

  // =========================================================
  // REPORTS
  // =========================================================

  String get reports =>
      _value('reports');

  String get settingsAction =>
      _value('settingsAction');

  // =========================================================
  // DASHBOARD
  // =========================================================

  String get grapeFarming =>
      _value('grapeFarming');

  String get quickActions =>
      _value('quickActions');

  String get dashboardDataLoadFailed =>
      _value('dashboardDataLoadFailed');

  // =========================================================
  // TRANSLATION VALUE
  // =========================================================

  String _value(String key) {
    switch (locale.languageCode) {
      case 'mr':
        return mrTranslations[key] ??
            enTranslations[key] ??
            key;

      case 'hi':
        return hiTranslations[key] ??
            enTranslations[key] ??
            key;

      case 'en':
      default:
        return enTranslations[key] ??
            key;
    }
  }
}

// =============================================================
// LOCALIZATION DELEGATE
// =============================================================

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return const [
      'mr',
      'hi',
      'en',
    ].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(
      Locale locale,
      ) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(
      covariant LocalizationsDelegate<AppLocalizations> old,
      ) {
    return false;
  }
}