import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import 'backup_restore_screen.dart';
import 'language_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // =========================================================
  // LANGUAGE
  // =========================================================

  void _openLanguage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LanguageScreen(),
      ),
    );
  }

  // =========================================================
  // BACKUP & RESTORE
  // =========================================================

  void _openBackupRestore(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const BackupRestoreScreen(),
      ),
    );
  }

  // =========================================================
  // ABOUT
  // =========================================================

  void _showAbout(
      BuildContext context,
      ) {
    final AppLocalizations localization =
    AppLocalizations.of(context);

    showAboutDialog(
      context: context,
      applicationName: localization.appName,
      applicationVersion: '1.0.0',
      applicationLegalese: localization.appName,
    );
  }

  // =========================================================
  // LOGOUT
  // =========================================================

  Future<void> _logout(
      BuildContext context,
      ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'Are you sure you want to logout?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child: const Text('LOGOUT'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    try {
      await FirebaseAuth.instance.signOut();

      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Logged out successfully.',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Logout failed. Please try again.',
          ),
        ),
      );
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
          localization.settings,
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // ===================================================
          // GENERAL
          // ===================================================

          Padding(
            padding: const EdgeInsets.fromLTRB(
              8,
              8,
              8,
              10,
            ),
            child: Text(
              localization.general,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // ===================================================
          // LANGUAGE
          // ===================================================

          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.green.shade100,
                child: const Icon(
                  Icons.language,
                  color: Colors.green,
                ),
              ),
              title: Text(
                localization.language,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                localization.chooseAppLanguage,
              ),
              trailing: const Icon(
                Icons.chevron_right,
              ),
              onTap: () {
                _openLanguage(context);
              },
            ),
          ),

          const SizedBox(height: 8),

          // ===================================================
          // DATA
          // ===================================================

          Padding(
            padding: const EdgeInsets.fromLTRB(
              8,
              12,
              8,
              10,
            ),
            child: Text(
              localization.data,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // ===================================================
          // BACKUP & RESTORE
          // ===================================================

          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blue.shade100,
                child: const Icon(
                  Icons.backup,
                  color: Colors.blue,
                ),
              ),
              title: Text(
                localization.backupRestore,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                localization.backupRestoreSubtitle,
              ),
              trailing: const Icon(
                Icons.chevron_right,
              ),
              onTap: () {
                _openBackupRestore(context);
              },
            ),
          ),

          const SizedBox(height: 8),

          // ===================================================
          // ABOUT
          // ===================================================

          Padding(
            padding: const EdgeInsets.fromLTRB(
              8,
              12,
              8,
              10,
            ),
            child: Text(
              localization.about,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // ===================================================
          // ABOUT APP
          // ===================================================

          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.orange.shade100,
                child: const Icon(
                  Icons.info_outline,
                  color: Colors.orange,
                ),
              ),
              title: Text(
                localization.aboutApp,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                localization.aboutAppSubtitle,
              ),
              trailing: const Icon(
                Icons.chevron_right,
              ),
              onTap: () {
                _showAbout(context);
              },
            ),
          ),

          const SizedBox(height: 8),

          // ===================================================
          // ACCOUNT
          // ===================================================

          Padding(
            padding: const EdgeInsets.fromLTRB(
              8,
              12,
              8,
              10,
            ),
            child: const Text(
              'Account',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // ===================================================
          // LOGOUT
          // ===================================================

          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.red.shade100,
                child: const Icon(
                  Icons.logout,
                  color: Colors.red,
                ),
              ),
              title: const Text(
                'Logout',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
              subtitle: const Text(
                'Sign out from your farmer account',
              ),
              trailing: const Icon(
                Icons.chevron_right,
                color: Colors.red,
              ),
              onTap: () {
                _logout(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}