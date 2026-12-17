import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../../repositories/medicine_repository.dart';
import '../../repositories/spray_repository.dart';

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({
    super.key,
  });

  @override
  State<BackupRestoreScreen> createState() =>
      _BackupRestoreScreenState();
}

class _BackupRestoreScreenState
    extends State<BackupRestoreScreen> {
  bool _isLoading = false;

  // =========================================================
  // CREATE BACKUP
  // =========================================================

  Future<void> _createBackup() async {
    if (_isLoading) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final Database database =
      await DatabaseHelper.instance.database;

      // -------------------------------------------------------
      // READ ALL TABLES
      // -------------------------------------------------------

      final List<Map<String, dynamic>> farms =
      await database.query(
        DatabaseTables.farms,
      );

      final List<Map<String, dynamic>> plots =
      await database.query(
        DatabaseTables.plots,
      );

      final List<Map<String, dynamic>> medicines =
      await database.query(
        DatabaseTables.medicines,
      );

      final List<Map<String, dynamic>> sprays =
      await database.query(
        DatabaseTables.sprays,
      );

      final List<Map<String, dynamic>> reminders =
      await database.query(
        DatabaseTables.reminders,
      );

      // -------------------------------------------------------
      // BACKUP OBJECT
      // -------------------------------------------------------

      final Map<String, dynamic> backupData = {
        'app': 'Grape Farming Management App',
        'backup_version': 4,
        'created_at':
        DateTime.now().toIso8601String(),
        'farms': farms,
        'plots': plots,
        'medicines': medicines,
        'sprays': sprays,
        'reminders': reminders,
      };

      // -------------------------------------------------------
      // JSON
      // -------------------------------------------------------

      final String jsonData =
      const JsonEncoder.withIndent('  ')
          .convert(backupData);

      // -------------------------------------------------------
      // FILE
      // -------------------------------------------------------

      final Directory directory =
      await getTemporaryDirectory();

      final String fileName =
          'grape_farming_backup_'
          '${DateTime.now().millisecondsSinceEpoch}.json';

      final File file =
      File('${directory.path}/$fileName');

      await file.writeAsString(
        jsonData,
        flush: true,
      );

      // -------------------------------------------------------
      // SHARE
      // -------------------------------------------------------

      if (!mounted) {
        return;
      }

      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile(file.path),
          ],
          subject: 'Grape Farming Backup',
          text:
          'Grape Farming Management App Backup',
        ),
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Backup created: '
                '${farms.length} farms, '
                '${plots.length} plots, '
                '${medicines.length} medicines, '
                '${sprays.length} sprays, '
                '${reminders.length} reminders',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Backup failed: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // =========================================================
  // RESTORE BACKUP
  // =========================================================

  Future<void> _restoreBackup() async {
    if (_isLoading) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final PlatformFile? selectedFile =
      await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      // User cancelled
      if (selectedFile == null) {
        return;
      }

      // -------------------------------------------------------
      // FILE PATH
      // -------------------------------------------------------

      final String? filePath =
          selectedFile.path;

      if (filePath == null ||
          filePath.isEmpty) {
        throw Exception(
          'Unable to access selected backup file',
        );
      }

      final File file =
      File(filePath);

      if (!await file.exists()) {
        throw Exception(
          'Selected backup file does not exist',
        );
      }

      // -------------------------------------------------------
      // READ JSON
      // -------------------------------------------------------

      final String jsonData =
      await file.readAsString();

      if (jsonData.trim().isEmpty) {
        throw Exception(
          'Backup file is empty',
        );
      }

      // -------------------------------------------------------
      // DECODE
      // -------------------------------------------------------

      final dynamic decoded =
      jsonDecode(jsonData);

      if (decoded is! Map) {
        throw Exception(
          'Invalid backup file',
        );
      }

      final Map<String, dynamic> backupData =
      Map<String, dynamic>.from(
        decoded,
      );

      // -------------------------------------------------------
      // APP CHECK
      // -------------------------------------------------------

      if (backupData['app'] !=
          'Grape Farming Management App') {
        throw Exception(
          'This is not a Grape Farming backup file',
        );
      }

      if (!mounted) {
        return;
      }

      await _showRestoreConfirmation(
        backupData,
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Restore failed: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // =========================================================
  // RESTORE CONFIRMATION
  // =========================================================

  Future<void> _showRestoreConfirmation(
      Map<String, dynamic> backupData,
      ) async {
    final int farms =
    _getListLength(
      backupData['farms'],
    );

    final int plots =
    _getListLength(
      backupData['plots'],
    );

    final int medicines =
    _getListLength(
      backupData['medicines'],
    );

    final int sprays =
    _getListLength(
      backupData['sprays'],
    );

    final int reminders =
    _getListLength(
      backupData['reminders'],
    );

    final bool? confirmed =
    await showDialog<bool>(
      context: context,
      builder: (
          BuildContext context,
          ) {
        return AlertDialog(
          title: const Text(
            'Restore Backup',
          ),
          content: Text(
            'Backup contains:\n\n'
                'Farms: $farms\n'
                'Plots: $plots\n'
                'Medicines: $medicines\n'
                'Sprays: $sprays\n'
                'Reminders: $reminders\n\n'
                'Farm and Plot data will be kept.\n\n'
                'Existing Medicines and Spray History '
                'will be replaced by this backup.\n\n'
                'Existing duplicate Reminders will '
                'not be added again.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                'Cancel',
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child: const Text(
                'Restore',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    await _restoreData(
      backupData,
    );
  }

  // =========================================================
  // GET LIST LENGTH
  // =========================================================

  int _getListLength(
      dynamic value,
      ) {
    if (value is List) {
      return value.length;
    }

    return 0;
  }

  // =========================================================
  // RESTORE DATA
  // =========================================================

  Future<void> _restoreData(
      Map<String, dynamic> backupData,
      ) async {
    try {
      final Database database =
      await DatabaseHelper.instance.database;

      int farmsRestored = 0;
      int plotsRestored = 0;
      int medicinesRestored = 0;
      int spraysRestored = 0;
      int remindersRestored = 0;
      int remindersSkipped = 0;

      // =======================================================
      // MEDICINE ID MAP
      // =======================================================

      final Map<int, int> medicineIdMap =
      <int, int>{};

      // =======================================================
      // TRANSACTION
      // =======================================================

      await database.transaction(
            (txn) async {
          // =====================================================
          // FARMS
          // =====================================================

          final dynamic farmsData =
          backupData['farms'];

          final Map<int, int> farmIdMap =
          <int, int>{};

          if (farmsData is List) {
            for (final dynamic item
            in farmsData) {
              if (item is! Map) {
                continue;
              }

              final Map<String, dynamic> data =
              Map<String, dynamic>.from(
                item,
              );

              final int oldFarmId =
              _toInt(data['id']);

              final String farmName =
                  data['name']?.toString() ?? '';

              final String location =
                  data['location']?.toString() ?? '';

              final List<Map<String, dynamic>>
              existingFarms =
              await txn.query(
                DatabaseTables.farms,
                where:
                'name = ? AND location = ?',
                whereArgs: [
                  farmName,
                  location,
                ],
                limit: 1,
              );

              if (existingFarms.isNotEmpty) {
                final int existingId =
                _toInt(
                  existingFarms.first['id'],
                );

                farmIdMap[oldFarmId] =
                    existingId;

                continue;
              }

              data.remove('id');

              try {
                final int newId =
                await txn.insert(
                  DatabaseTables.farms,
                  data,
                );

                farmIdMap[oldFarmId] =
                    newId;

                farmsRestored++;
              } catch (_) {
                // Skip invalid farm
              }
            }
          }

          // =====================================================
          // PLOTS
          // =====================================================

          final dynamic plotsData =
          backupData['plots'];

          if (plotsData is List) {
            for (final dynamic item
            in plotsData) {
              if (item is! Map) {
                continue;
              }

              final Map<String, dynamic> data =
              Map<String, dynamic>.from(
                item,
              );

              final int oldFarmId =
              _toInt(
                data['farm_id'],
              );

              final int? newFarmId =
              farmIdMap[oldFarmId];

              if (newFarmId == null) {
                continue;
              }

              final String plotName =
                  data['name']?.toString() ?? '';

              final List<Map<String, dynamic>>
              existingPlots =
              await txn.query(
                DatabaseTables.plots,
                where:
                'farm_id = ? AND name = ?',
                whereArgs: [
                  newFarmId,
                  plotName,
                ],
                limit: 1,
              );

              if (existingPlots.isNotEmpty) {
                continue;
              }

              data.remove('id');

              data['farm_id'] =
                  newFarmId;

              try {
                await txn.insert(
                  DatabaseTables.plots,
                  data,
                );

                plotsRestored++;
              } catch (_) {
                // Skip invalid plot
              }
            }
          }

          // =====================================================
          // DELETE EXISTING MEDICINES AND SPRAYS
          // =====================================================

          await txn.delete(
            DatabaseTables.sprays,
          );

          await txn.delete(
            DatabaseTables.medicines,
          );

          // =====================================================
          // MEDICINES FROM BACKUP
          // =====================================================

          final dynamic medicinesData =
          backupData['medicines'];

          if (medicinesData is List) {
            for (final dynamic item
            in medicinesData) {
              if (item is! Map) {
                continue;
              }

              final Map<String, dynamic> data =
              Map<String, dynamic>.from(
                item,
              );

              final int oldMedicineId =
              _toInt(
                data['id'],
              );

              data.remove('id');

              try {
                final int newMedicineId =
                await txn.insert(
                  DatabaseTables.medicines,
                  data,
                );

                medicineIdMap[
                oldMedicineId] =
                    newMedicineId;

                medicinesRestored++;
              } catch (_) {
                // Skip invalid medicine
              }
            }
          }

          // =====================================================
          // SPRAYS FROM BACKUP
          // =====================================================

          final dynamic spraysData =
          backupData['sprays'];

          if (spraysData is List) {
            for (final dynamic item
            in spraysData) {
              if (item is! Map) {
                continue;
              }

              final Map<String, dynamic> data =
              Map<String, dynamic>.from(
                item,
              );

              final int oldMedicineId =
              _toInt(
                data['medicine_id'],
              );

              final int? newMedicineId =
              medicineIdMap[
              oldMedicineId];

              if (newMedicineId == null) {
                continue;
              }

              data.remove('id');

              data['medicine_id'] =
                  newMedicineId;

              try {
                await txn.insert(
                  DatabaseTables.sprays,
                  data,
                );

                spraysRestored++;
              } catch (_) {
                // Skip invalid spray
              }
            }
          }

          // =====================================================
          // REMINDERS
          // =====================================================
          //
          // DUPLICATE PROTECTION
          //
          // Same reminder is considered duplicate when:
          //
          // title + description + reminder_date
          //
          // are exactly the same.
          //
          // Existing reminder will NOT be inserted again.
          // =====================================================

          final dynamic remindersData =
          backupData['reminders'];

          if (remindersData is List) {
            for (final dynamic item
            in remindersData) {
              if (item is! Map) {
                continue;
              }

              final Map<String, dynamic> data =
              Map<String, dynamic>.from(
                item,
              );

              final String title =
                  data['title']?.toString() ?? '';

              final String description =
                  data['description']?.toString() ?? '';

              final String reminderDate =
                  data['reminder_date']
                      ?.toString() ??
                      '';

              // -------------------------------------------------
              // Check existing reminder
              // -------------------------------------------------

              final List<Map<String, dynamic>>
              existingReminders =
              await txn.query(
                DatabaseTables.reminders,
                where:
                'title = ? '
                    'AND description = ? '
                    'AND reminder_date = ?',
                whereArgs: [
                  title,
                  description,
                  reminderDate,
                ],
                limit: 1,
              );

              // -------------------------------------------------
              // Duplicate found
              // -------------------------------------------------

              if (existingReminders.isNotEmpty) {
                remindersSkipped++;
                continue;
              }

              // -------------------------------------------------
              // Remove old ID
              // -------------------------------------------------

              data.remove('id');

              try {
                await txn.insert(
                  DatabaseTables.reminders,
                  data,
                );

                remindersRestored++;
              } catch (_) {
                // Skip invalid reminder
              }
            }
          }
        },
      );

      // =======================================================
      // RELOAD REPOSITORIES
      // =======================================================

      await MedicineRepository.instance
          .reload();

      await SprayRepository.instance
          .reload();

      // =======================================================
      // TOTAL
      // =======================================================

      final int total =
          farmsRestored +
              plotsRestored +
              medicinesRestored +
              spraysRestored +
              remindersRestored;

      if (!mounted) {
        return;
      }

      // =======================================================
      // RESTORE RESULT
      // =======================================================

      await showDialog<void>(
        context: context,
        builder: (
            BuildContext context,
            ) {
          return AlertDialog(
            title: const Text(
              'Restore Completed',
            ),
            content: Text(
              'Backup restored successfully.\n\n'
                  'Farms added: $farmsRestored\n'
                  'Plots added: $plotsRestored\n'
                  'Medicines restored: '
                  '$medicinesRestored\n'
                  'Sprays restored: '
                  '$spraysRestored\n'
                  'Reminders added: '
                  '$remindersRestored\n'
                  'Duplicate reminders skipped: '
                  '$remindersSkipped\n\n'
                  'Total new records: $total\n\n'
                  'Existing Medicines and Sprays '
                  'were replaced with backup data.\n\n'
                  'Duplicate Reminders were not added.',
            ),
            actions: [
              FilledButton(
                onPressed: () {
                  Navigator.pop(
                    context,
                  );
                },
                child: const Text(
                  'OK',
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Restore failed: $e',
          ),
        ),
      );
    }
  }

  // =========================================================
  // INTEGER CONVERSION
  // =========================================================

  int _toInt(
      dynamic value,
      ) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value?.toString() ?? '',
    ) ??
        0;
  }

  // =========================================================
  // BACKUP INFO
  // =========================================================

  Future<void> _showBackupInfo() async {
    await showDialog<void>(
      context: context,
      builder: (
          BuildContext context,
          ) {
        return AlertDialog(
          title: const Text(
            'Backup & Restore',
          ),
          content: const Text(
            'Backup saves your complete farm data '
                'into a JSON file.\n\n'
                'Backup includes:\n'
                '• Farms\n'
                '• Plots\n'
                '• Medicines\n'
                '• Spray History\n'
                '• Reminders\n\n'
                'During restore, Farms and Plots are kept. '
                'Medicines and Spray History are replaced '
                'with the selected backup data.\n\n'
                'Duplicate Reminders are skipped.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                );
              },
              child: const Text(
                'OK',
              ),
            ),
          ],
        );
      },
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(
      BuildContext context,
      ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Backup & Restore',
        ),
        actions: [
          IconButton(
            onPressed: _showBackupInfo,
            icon: const Icon(
              Icons.info_outline,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding:
                  const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.backup,
                        size: 64,
                        color: Colors.green,
                      ),
                      const SizedBox(
                        height: 16,
                      ),
                      const Text(
                        'Backup Your Farm Data',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Text(
                        'Save farms, plots, medicines, '
                            'spray history and reminders.',
                        textAlign:
                        TextAlign.center,
                        style: TextStyle(
                          color:
                          Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(
                height: 20,
              ),

              SizedBox(
                height: 52,
                child:
                ElevatedButton.icon(
                  onPressed: _isLoading
                      ? null
                      : _createBackup,
                  icon: const Icon(
                    Icons.cloud_upload,
                  ),
                  label: _isLoading
                      ? const SizedBox(
                    height: 22,
                    width: 22,
                    child:
                    CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : const Text(
                    'Create Backup',
                  ),
                ),
              ),

              const SizedBox(
                height: 14,
              ),

              SizedBox(
                height: 52,
                child:
                OutlinedButton.icon(
                  onPressed: _isLoading
                      ? null
                      : _restoreBackup,
                  icon: const Icon(
                    Icons.restore,
                  ),
                  label: const Text(
                    'Restore Backup',
                  ),
                ),
              ),

              const SizedBox(
                height: 24,
              ),

              Card(
                child: Padding(
                  padding:
                  const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.info,
                            color: Colors.green,
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          Text(
                            'Backup includes',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 14,
                      ),

                      const _BackupItem(
                        icon:
                        Icons.agriculture,
                        text: 'Farms',
                      ),

                      const _BackupItem(
                        icon:
                        Icons.grid_view,
                        text: 'Plots',
                      ),

                      const _BackupItem(
                        icon:
                        Icons.medication,
                        text: 'Medicines',
                      ),

                      const _BackupItem(
                        icon:
                        Icons.water_drop,
                        text:
                        'Spray History',
                      ),

                      const _BackupItem(
                        icon:
                        Icons.notifications,
                        text: 'Reminders',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =========================================================
// BACKUP ITEM
// =========================================================

class _BackupItem
    extends StatelessWidget {
  final IconData icon;
  final String text;

  const _BackupItem({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(
      BuildContext context,
      ) {
    return Padding(
      padding:
      const EdgeInsets.only(
        bottom: 10,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: Colors.green,
          ),
          const SizedBox(
            width: 10,
          ),
          Text(text),
        ],
      ),
    );
  }
}