import 'package:firebase_auth/firebase_auth.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'database_tables.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance =
  DatabaseHelper._();

  // =========================================================
  // DATABASE
  // =========================================================
  //
  // Every Firebase user gets a separate SQLite database.
  //
  // Farmer A:
  // grape_farming_<A_UID>.db
  //
  // Farmer B:
  // grape_farming_<B_UID>.db
  //
  // This prevents local SQLite data from being shared between
  // different farmer accounts.
  // =========================================================

  static const String _databasePrefix =
      'grape_farming_';

  static const String _guestDatabaseName =
      'grape_farming_guest.db';

  // =========================================================
  // DATABASE VERSION
  //
  // Version 1 = Basic database
  // Version 2 = Farms + Plots
  // Version 3 = Previous database migration
  // Version 4 = Repair plots table and ensure farm_id
  // Version 5 = Multiple medicines in one spray
  // Version 6 = Add default grape-farming medicines
  // =========================================================

  static const int _databaseVersion = 6;

  Database? _database;

  String? _openedUserId;

  // =========================================================
  // CURRENT USER ID
  // =========================================================

  String? get _currentUserId {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  // =========================================================
  // DATABASE NAME
  // =========================================================

  String get _databaseName {
    final String? userId = _currentUserId;

    if (userId == null || userId.isEmpty) {
      return _guestDatabaseName;
    }

    return '$_databasePrefix$userId.db';
  }

  // =========================================================
  // DATABASE
  // =========================================================

  Future<Database> get database async {
    final String? currentUserId =
        _currentUserId;

    // -------------------------------------------------------
    // If another Firebase user has logged in, close the old
    // user's database before opening the new user's database.
    // -------------------------------------------------------

    if (_database != null &&
        _openedUserId != currentUserId) {
      await _closeInternal();
    }

    if (_database != null) {
      return _database!;
    }

    _openedUserId = currentUserId;

    _database = await _initDatabase();

    return _database!;
  }

  // =========================================================
  // INIT
  // =========================================================

  Future<Database> _initDatabase() async {
    final String databasePath =
    await getDatabasesPath();

    final String path = join(
      databasePath,
      _databaseName,
    );

    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // =========================================================
  // CREATE DATABASE
  // =========================================================

  Future<void> _onCreate(
      Database database,
      int version,
      ) async {
    await database.execute(
      DatabaseTables.createFarmsTable,
    );

    await database.execute(
      DatabaseTables.createPlotsTable,
    );

    await database.execute(
      DatabaseTables.createMedicinesTable,
    );

    await database.execute(
      DatabaseTables.createSpraysTable,
    );

    await database.execute(
      DatabaseTables.createRemindersTable,
    );
  }

  // =========================================================
  // UPGRADE DATABASE
  // =========================================================

  Future<void> _onUpgrade(
      Database database,
      int oldVersion,
      int newVersion,
      ) async {
    // -------------------------------------------------------
    // VERSION 1 -> VERSION 2
    // -------------------------------------------------------

    if (oldVersion < 2) {
      await _createOrUpdateFarmsTable(
        database,
      );

      await _createPlotsTableIfNeeded(
        database,
      );
    }

    // -------------------------------------------------------
    // VERSION 2 -> VERSION 3
    // -------------------------------------------------------

    if (oldVersion < 3) {
      await _repairPlotsTable(
        database,
      );
    }

    // -------------------------------------------------------
    // VERSION 3 -> VERSION 4
    // -------------------------------------------------------

    if (oldVersion < 4) {
      await _repairPlotsTable(
        database,
      );
    }

    // -------------------------------------------------------
    // VERSION 4 -> VERSION 5
    //
    // Multiple medicines per spray.
    // Existing spray records are NOT deleted.
    // -------------------------------------------------------

    if (oldVersion < 5) {
      await _addMultipleMedicinesColumn(
        database,
      );
    }

    // -------------------------------------------------------
    // VERSION 5 -> VERSION 6
    //
    // Add default grape-farming medicines.
    // Existing medicines are NOT deleted.
    // Existing farms, plots and sprays are NOT deleted.
    // -------------------------------------------------------

    if (oldVersion < 6) {
      await _addDefaultMedicines(
        database,
      );
    }
  }

  // =========================================================
  // FARM TABLE
  // =========================================================

  Future<void> _createOrUpdateFarmsTable(
      Database database,
      ) async {
    final List<Map<String, dynamic>> tables =
    await database.rawQuery(
      '''
      SELECT name
      FROM sqlite_master
      WHERE type = 'table'
      AND name = ?
      ''',
      [DatabaseTables.farms],
    );

    if (tables.isEmpty) {
      await database.execute(
        DatabaseTables.createFarmsTable,
      );

      return;
    }

    final List<Map<String, dynamic>> columns =
    await database.rawQuery(
      'PRAGMA table_info(${DatabaseTables.farms})',
    );

    bool hasAreaColumn = false;

    for (final Map<String, dynamic> column
    in columns) {
      final String? columnName =
      column['name']?.toString();

      if (columnName == 'area') {
        hasAreaColumn = true;
        break;
      }
    }

    if (!hasAreaColumn) {
      await database.execute(
        '''
        ALTER TABLE ${DatabaseTables.farms}
        ADD COLUMN area REAL NOT NULL DEFAULT 0
        ''',
      );
    }
  }

  // =========================================================
  // CREATE PLOTS TABLE
  // =========================================================

  Future<void> _createPlotsTableIfNeeded(
      Database database,
      ) async {
    final List<Map<String, dynamic>> tables =
    await database.rawQuery(
      '''
      SELECT name
      FROM sqlite_master
      WHERE type = 'table'
      AND name = ?
      ''',
      [DatabaseTables.plots],
    );

    if (tables.isEmpty) {
      await database.execute(
        DatabaseTables.createPlotsTable,
      );
    }
  }

  // =========================================================
  // REPAIR PLOTS TABLE
  // =========================================================

  Future<void> _repairPlotsTable(
      Database database,
      ) async {
    final List<Map<String, dynamic>> tables =
    await database.rawQuery(
      '''
      SELECT name
      FROM sqlite_master
      WHERE type = 'table'
      AND name = ?
      ''',
      [DatabaseTables.plots],
    );

    if (tables.isEmpty) {
      await database.execute(
        DatabaseTables.createPlotsTable,
      );

      return;
    }

    final List<Map<String, dynamic>> columns =
    await database.rawQuery(
      'PRAGMA table_info(${DatabaseTables.plots})',
    );

    bool hasFarmId = false;
    bool hasName = false;
    bool hasArea = false;
    bool hasNotes = false;

    for (final Map<String, dynamic> column
    in columns) {
      final String? columnName =
      column['name']?.toString();

      if (columnName == 'farm_id') {
        hasFarmId = true;
      }

      if (columnName == 'name') {
        hasName = true;
      }

      if (columnName == 'area') {
        hasArea = true;
      }

      if (columnName == 'notes') {
        hasNotes = true;
      }
    }

    if (!hasFarmId) {
      await database.execute(
        '''
        ALTER TABLE ${DatabaseTables.plots}
        ADD COLUMN farm_id INTEGER NOT NULL DEFAULT 0
        ''',
      );
    }

    if (!hasArea) {
      await database.execute(
        '''
        ALTER TABLE ${DatabaseTables.plots}
        ADD COLUMN area REAL NOT NULL DEFAULT 0
        ''',
      );
    }

    if (!hasNotes) {
      await database.execute(
        '''
        ALTER TABLE ${DatabaseTables.plots}
        ADD COLUMN notes TEXT
        ''',
      );
    }

    if (!hasName) {
      // Name is intentionally not modified.
    }
  }

  // =========================================================
  // VERSION 5
  // MULTIPLE MEDICINES IN SPRAY
  // =========================================================

  Future<void> _addMultipleMedicinesColumn(
      Database database,
      ) async {
    final List<Map<String, dynamic>> tables =
    await database.rawQuery(
      '''
      SELECT name
      FROM sqlite_master
      WHERE type = 'table'
      AND name = ?
      ''',
      [DatabaseTables.sprays],
    );

    if (tables.isEmpty) {
      await database.execute(
        DatabaseTables.createSpraysTable,
      );

      return;
    }

    final List<Map<String, dynamic>> columns =
    await database.rawQuery(
      'PRAGMA table_info(${DatabaseTables.sprays})',
    );

    bool hasMedicinesJson = false;

    for (final Map<String, dynamic> column
    in columns) {
      final String? columnName =
      column['name']?.toString();

      if (columnName == 'medicines_json') {
        hasMedicinesJson = true;
        break;
      }
    }

    if (!hasMedicinesJson) {
      await database.execute(
        '''
        ALTER TABLE ${DatabaseTables.sprays}
        ADD COLUMN medicines_json TEXT
        ''',
      );
    }
  }

  // =========================================================
  // VERSION 6
  // ADD DEFAULT MEDICINES
  // =========================================================

  Future<void> _addDefaultMedicines(
      Database database,
      ) async {
    final List<String> medicineNames = [
      'ACROBAT',
      'CURZATE',
      'RANMAN',
      'ANTRACOL',
      'ZAMPRO',
      'CAPTAF',
      'CUMAN-L',
      'KEMINISTIN',
      'CUPROFIX',
      'CONFIDOR',
      'COSAVET DF',
      'MERIVON',
      'SYSTHANE',
      'KARATE',
      'VANITA BORIC ACID',
      'ACRISIO',
      'HOSTATHION',
      'MOSIKEN',
      'MANIK',
      'SOMON',
      'APPLAUD',
      'BLUE COPPER',
      'MELODY GOLD',
      'RIDOMIL GOLD',
      'NATIVO',
      'REMEDY',
      'RALLIGOLD',
      'SCORE',
      'M-45 INDOFIL',
      'FOLICUR',
      'TILT',
      'TRACER',
      'SIRP',
      'ACTARA',
      'LIBSREL ZINC',
      'NOCODE 2000',
      'ROCYME CROP',
      'BIOZYME CROP',
      'VANITA ZINC SULPHATE',
      'VANITA FERROUS SULPHATE',
      'VANITA MANGANESE SULPHATE',
      'VANITA BORAX',
      'VANITA MAGNESIUM SULPHATE',
      'GANDHAK 90',
    ];

    for (final String medicineName
    in medicineNames) {
      final List<Map<String, dynamic>> existing =
      await database.query(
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

      await database.insert(
        DatabaseTables.medicines,
        {
          'name': medicineName,
          'company': '',
          'type': '',
          'default_dose': '',
          'unit': '',
          'notes': '',
        },
      );
    }
  }

  // =========================================================
  // CLOSE INTERNAL
  // =========================================================

  Future<void> _closeInternal() async {
    final Database? database =
        _database;

    if (database == null) {
      return;
    }

    await database.close();

    _database = null;
    _openedUserId = null;
  }

  // =========================================================
  // CLOSE
  // =========================================================

  Future<void> close() async {
    await _closeInternal();
  }

  // =========================================================
  // DELETE DATABASE
  // =========================================================

  Future<void> deleteDatabase() async {
    await _closeInternal();

    final String databasePath =
    await getDatabasesPath();

    final String path = join(
      databasePath,
      _databaseName,
    );

    await databaseFactory.deleteDatabase(
      path,
    );

    _database = null;
    _openedUserId = null;
  }
}