import 'package:sqflite/sqflite.dart';

import '../core/database/database_helper.dart';
import '../core/database/database_seed.dart';
import '../core/database/database_tables.dart';
import '../models/farm_model.dart';
import '../models/medicine_model.dart';
import '../models/plot_model.dart';
import '../models/reminder_model.dart';
import '../models/spray_model.dart';

class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance =
  DatabaseService._();

  final DatabaseHelper _databaseHelper =
      DatabaseHelper.instance;

  // =========================================================
  // INITIALIZE
  // =========================================================

  Future<void> initialize() async {
    final Database database =
    await _databaseHelper.database;

    await DatabaseSeed.seed(database);

    await removeDuplicateMedicinesAndSprays();
  }

  // =========================================================
  // FARM
  // =========================================================

  Future<int> insertFarm(
      FarmModel farm,
      ) async {
    final Database database =
    await _databaseHelper.database;

    final Map<String, dynamic> data =
    farm.toMap();

    data.remove('id');

    return database.insert(
      DatabaseTables.farms,
      data,
    );
  }

  Future<List<FarmModel>> getFarms() async {
    final Database database =
    await _databaseHelper.database;

    final List<Map<String, dynamic>> rows =
    await database.query(
      DatabaseTables.farms,
      orderBy: 'name ASC',
    );

    return rows
        .map(
          (Map<String, dynamic> row) =>
          FarmModel.fromMap(row),
    )
        .toList();
  }

  Future<FarmModel?> getFarmById(
      int id,
      ) async {
    final Database database =
    await _databaseHelper.database;

    final List<Map<String, dynamic>> rows =
    await database.query(
      DatabaseTables.farms,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return FarmModel.fromMap(
      rows.first,
    );
  }

  Future<int> updateFarm(
      FarmModel farm,
      ) async {
    if (farm.id == null) {
      return 0;
    }

    final Database database =
    await _databaseHelper.database;

    final Map<String, dynamic> data =
    farm.toMap();

    data.remove('id');

    return database.update(
      DatabaseTables.farms,
      data,
      where: 'id = ?',
      whereArgs: [farm.id],
    );
  }

  Future<int> deleteFarm(
      int id,
      ) async {
    final Database database =
    await _databaseHelper.database;

    await database.delete(
      DatabaseTables.plots,
      where: 'farm_id = ?',
      whereArgs: [id],
    );

    return database.delete(
      DatabaseTables.farms,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =========================================================
  // PLOT
  // =========================================================

  Future<int> insertPlot(
      PlotModel plot,
      ) async {
    final Database database =
    await _databaseHelper.database;

    final Map<String, dynamic> data =
    plot.toMap();

    data.remove('id');

    return database.insert(
      DatabaseTables.plots,
      data,
    );
  }

  Future<List<PlotModel>> getPlots(
      int farmId,
      ) async {
    final Database database =
    await _databaseHelper.database;

    final List<Map<String, dynamic>> rows =
    await database.query(
      DatabaseTables.plots,
      where: 'farm_id = ?',
      whereArgs: [farmId],
      orderBy: 'name ASC',
    );

    return rows
        .map(
          (Map<String, dynamic> row) =>
          PlotModel.fromMap(row),
    )
        .toList();
  }

  Future<PlotModel?> getPlotById(
      int id,
      ) async {
    final Database database =
    await _databaseHelper.database;

    final List<Map<String, dynamic>> rows =
    await database.query(
      DatabaseTables.plots,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return PlotModel.fromMap(
      rows.first,
    );
  }

  Future<int> updatePlot(
      PlotModel plot,
      ) async {
    if (plot.id == null) {
      return 0;
    }

    final Database database =
    await _databaseHelper.database;

    final Map<String, dynamic> data =
    plot.toMap();

    data.remove('id');

    return database.update(
      DatabaseTables.plots,
      data,
      where: 'id = ?',
      whereArgs: [plot.id],
    );
  }

  Future<int> deletePlot(
      int id,
      ) async {
    final Database database =
    await _databaseHelper.database;

    return database.delete(
      DatabaseTables.plots,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =========================================================
  // MEDICINE
  // =========================================================

  Future<int> insertMedicine(
      MedicineModel medicine,
      ) async {
    final Database database =
    await _databaseHelper.database;

    final Map<String, dynamic> data =
    medicine.toMap();

    data.remove('id');

    return database.insert(
      DatabaseTables.medicines,
      data,
    );
  }

  Future<List<MedicineModel>> getMedicines() async {
    final Database database =
    await _databaseHelper.database;

    final List<Map<String, dynamic>> rows =
    await database.query(
      DatabaseTables.medicines,
      orderBy: 'id ASC',
    );

    return rows
        .map(
          (Map<String, dynamic> row) =>
          MedicineModel.fromMap(row),
    )
        .toList();
  }

  Future<int> updateMedicine(
      MedicineModel medicine,
      ) async {
    if (medicine.id == null) {
      return 0;
    }

    final Database database =
    await _databaseHelper.database;

    final Map<String, dynamic> data =
    medicine.toMap();

    data.remove('id');

    return database.update(
      DatabaseTables.medicines,
      data,
      where: 'id = ?',
      whereArgs: [medicine.id],
    );
  }

  Future<int> deleteMedicine(
      int id,
      ) async {
    final Database database =
    await _databaseHelper.database;

    return database.delete(
      DatabaseTables.medicines,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =========================================================
  // RESTORE MEDICINES FROM FIREBASE
  // =========================================================
  //
  // Firebase medicines belonging to the currently logged-in
  // farmer are inserted into that farmer's local SQLite DB.
  //
  // If a medicine with the same name already exists locally,
  // it is not inserted again.
  //
  // This prevents duplicate medicines when the same farmer
  // logs in again.
  // =========================================================

  Future<int> restoreMedicinesFromFirebase(
      List<MedicineModel> firebaseMedicines,
      ) async {
    final Database database =
    await _databaseHelper.database;

    int insertedCount = 0;

    await database.transaction(
          (txn) async {
        for (final MedicineModel medicine
        in firebaseMedicines) {
          final String medicineName =
          medicine.name.trim();

          if (medicineName.isEmpty) {
            continue;
          }

          // -------------------------------------------------
          // CHECK IF MEDICINE ALREADY EXISTS
          // -------------------------------------------------

          final List<Map<String, dynamic>> existing =
          await txn.query(
            DatabaseTables.medicines,
            columns: ['id'],
            where: 'LOWER(name) = ?',
            whereArgs: [
              medicineName.toLowerCase(),
            ],
            limit: 1,
          );

          if (existing.isNotEmpty) {
            continue;
          }

          // -------------------------------------------------
          // INSERT FIREBASE MEDICINE
          // -------------------------------------------------

          await txn.insert(
            DatabaseTables.medicines,
            {
              'name': medicineName,
              'company': medicine.company,
              'type': medicine.type,
              'default_dose': medicine.defaultDose,
              'unit': medicine.unit,
              'notes': medicine.notes,
            },
          );

          insertedCount++;
        }
      },
    );

    return insertedCount;
  }

  // =========================================================
  // SPRAY
  // =========================================================

  Future<int> insertSpray(
      SprayModel spray,
      ) async {
    final Database database =
    await _databaseHelper.database;

    final Map<String, dynamic> data =
    spray.toMap();

    data.remove('id');

    return database.insert(
      DatabaseTables.sprays,
      data,
    );
  }

  Future<List<SprayModel>> getSprays() async {
    final Database database =
    await _databaseHelper.database;

    final List<Map<String, dynamic>> rows =
    await database.query(
      DatabaseTables.sprays,
      orderBy: 'spray_date DESC',
    );

    return rows
        .map(
          (Map<String, dynamic> row) =>
          SprayModel.fromMap(row),
    )
        .toList();
  }

  Future<SprayModel?> getSprayById(
      int id,
      ) async {
    final Database database =
    await _databaseHelper.database;

    final List<Map<String, dynamic>> rows =
    await database.query(
      DatabaseTables.sprays,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return SprayModel.fromMap(
      rows.first,
    );
  }

  Future<int> updateSpray(
      SprayModel spray,
      ) async {
    if (spray.id == null) {
      return 0;
    }

    final Database database =
    await _databaseHelper.database;

    final Map<String, dynamic> data =
    spray.toMap();

    data.remove('id');

    return database.update(
      DatabaseTables.sprays,
      data,
      where: 'id = ?',
      whereArgs: [spray.id],
    );
  }

  Future<int> deleteSpray(
      int id,
      ) async {
    final Database database =
    await _databaseHelper.database;

    return database.delete(
      DatabaseTables.sprays,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =========================================================
  // REMINDER
  // =========================================================

  Future<int> insertReminder(
      ReminderModel reminder,
      ) async {
    final Database database =
    await _databaseHelper.database;

    final Map<String, dynamic> data =
    reminder.toMap();

    data.remove('id');

    return database.insert(
      DatabaseTables.reminders,
      data,
    );
  }

  Future<List<ReminderModel>> getReminders() async {
    final Database database =
    await _databaseHelper.database;

    final List<Map<String, dynamic>> rows =
    await database.query(
      DatabaseTables.reminders,
      orderBy: 'reminder_date ASC',
    );

    return rows
        .map(
          (Map<String, dynamic> row) =>
          ReminderModel.fromMap(row),
    )
        .toList();
  }

  Future<int> updateReminder(
      ReminderModel reminder,
      ) async {
    if (reminder.id == null) {
      return 0;
    }

    final Database database =
    await _databaseHelper.database;

    final Map<String, dynamic> data =
    reminder.toMap();

    data.remove('id');

    return database.update(
      DatabaseTables.reminders,
      data,
      where: 'id = ?',
      whereArgs: [reminder.id],
    );
  }

  Future<int> deleteReminder(
      int id,
      ) async {
    final Database database =
    await _databaseHelper.database;

    return database.delete(
      DatabaseTables.reminders,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =========================================================
  // REMOVE DUPLICATE MEDICINES AND SPRAYS
  // =========================================================

  Future<Map<String, int>>
  removeDuplicateMedicinesAndSprays() async {
    final Database database =
    await _databaseHelper.database;

    int medicinesDeleted = 0;
    int spraysDeleted = 0;

    await database.transaction(
          (txn) async {
        // ===================================================
        // MEDICINES
        // ===================================================

        final List<Map<String, dynamic>>
        medicines =
        await txn.query(
          DatabaseTables.medicines,
          orderBy: 'id ASC',
        );

        final Set<String> medicineKeys =
        <String>{};

        for (final Map<String, dynamic> medicine
        in medicines) {
          final String key = [
            medicine['name']?.toString() ?? '',
            medicine['company']?.toString() ?? '',
            medicine['type']?.toString() ?? '',
            medicine['default_dose']?.toString() ?? '',
            medicine['unit']?.toString() ?? '',
            medicine['notes']?.toString() ?? '',
          ].join('|');

          if (medicineKeys.contains(key)) {
            final int? id =
            medicine['id'] as int?;

            if (id != null) {
              await txn.delete(
                DatabaseTables.medicines,
                where: 'id = ?',
                whereArgs: [id],
              );

              medicinesDeleted++;
            }
          } else {
            medicineKeys.add(key);
          }
        }

        // ===================================================
        // SPRAYS
        // ===================================================

        final List<Map<String, dynamic>>
        sprays =
        await txn.query(
          DatabaseTables.sprays,
          orderBy: 'id ASC',
        );

        final Set<String> sprayKeys =
        <String>{};

        for (final Map<String, dynamic> spray
        in sprays) {
          final String key = [
            spray['medicine_name']?.toString() ?? '',
            spray['medicines_json']?.toString() ?? '',
            spray['spray_date']?.toString() ?? '',
            spray['day']?.toString() ?? '',
            spray['dose']?.toString() ?? '',
            spray['water_quantity']?.toString() ?? '',
            spray['farm_name']?.toString() ?? '',
            spray['plot_name']?.toString() ?? '',
            spray['notes']?.toString() ?? '',
          ].join('|');

          if (sprayKeys.contains(key)) {
            final int? id =
            spray['id'] as int?;

            if (id != null) {
              await txn.delete(
                DatabaseTables.sprays,
                where: 'id = ?',
                whereArgs: [id],
              );

              spraysDeleted++;
            }
          } else {
            sprayKeys.add(key);
          }
        }
      },
    );

    return {
      'medicinesDeleted': medicinesDeleted,
      'spraysDeleted': spraysDeleted,
    };
  }

  // =========================================================
  // CLOSE
  // =========================================================

  Future<void> close() async {
    await _databaseHelper.close();
  }
}