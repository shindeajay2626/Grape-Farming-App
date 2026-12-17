import 'package:flutter/material.dart';

import '../../core/localization/app_language.dart';
import '../../core/localization/app_localizations.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() =>
      _LanguageScreenState();
}

class _LanguageScreenState
    extends State<LanguageScreen> {
  // =========================================================
  // CURRENT LANGUAGE
  // =========================================================

  String _selectedLanguageCode = 'mr';

  @override
  void initState() {
    super.initState();

    _selectedLanguageCode =
        AppLanguage.instance.locale.languageCode;
  }

  // =========================================================
  // CHANGE LANGUAGE
  // =========================================================

  Future<void> _selectLanguage(
      String languageCode,
      ) async {
    final Locale locale;

    switch (languageCode) {
      case 'mr':
        locale = AppLanguage.marathi;
        break;

      case 'hi':
        locale = AppLanguage.hindi;
        break;

      case 'en':
        locale = AppLanguage.english;
        break;

      default:
        locale = AppLanguage.marathi;
    }

    await AppLanguage.instance.setLanguage(locale);

    if (!mounted) {
      return;
    }

    setState(() {
      _selectedLanguageCode = languageCode;
    });

    final AppLocalizations localization =
    AppLocalizations.of(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          localization.languageSelected,
        ),
      ),
    );
  }

  // =========================================================
  // LANGUAGE NAME
  // =========================================================

  String _languageName(
      BuildContext context,
      String languageCode,
      ) {
    final AppLocalizations localization =
    AppLocalizations.of(context);

    switch (languageCode) {
      case 'mr':
        return localization.marathi;

      case 'hi':
        return localization.hindi;

      case 'en':
      default:
        return localization.english;
    }
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localization =
    AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          localization.language,
        ),
      ),

      body: RadioGroup<String>(
        groupValue: _selectedLanguageCode,

        onChanged: (String? value) {
          if (value == null) {
            return;
          }

          _selectLanguage(value);
        },

        child: ListView(
          padding: const EdgeInsets.all(12),

          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),

                child: Row(
                  children: [
                    const Icon(
                      Icons.language,
                      size: 32,
                      color: Colors.green,
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Text(
                        localization.chooseAppLanguage,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            _buildLanguageTile(
              context: context,
              languageCode: 'mr',
            ),

            _buildLanguageTile(
              context: context,
              languageCode: 'hi',
            ),

            _buildLanguageTile(
              context: context,
              languageCode: 'en',
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // LANGUAGE TILE
  // =========================================================

  Widget _buildLanguageTile({
    required BuildContext context,
    required String languageCode,
  }) {
    final bool isSelected =
        _selectedLanguageCode == languageCode;

    return Card(
      margin: const EdgeInsets.only(
        bottom: 10,
      ),

      child: RadioListTile<String>(
        value: languageCode,

        title: Text(
          _languageName(
            context,
            languageCode,
          ),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),

        secondary: Icon(
          isSelected
              ? Icons.check_circle
              : Icons.language,
          color: isSelected
              ? Colors.green
              : Colors.grey,
        ),

        activeColor: Colors.green,
      ),
    );
  }
}