class DatabaseTables {
  DatabaseTables._();

  static const String medicines = 'medicines';
  static const String sprays = 'sprays';
  static const String reminders = 'reminders';
  static const String farms = 'farms';
  static const String plots = 'plots';

  // =========================================================
  // FARMS
  // =========================================================

  static const String createFarmsTable = '''
    CREATE TABLE IF NOT EXISTS $farms (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      location TEXT,
      area REAL NOT NULL DEFAULT 0,
      notes TEXT,
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    )
  ''';

  // =========================================================
  // PLOTS
  // =========================================================

  static const String createPlotsTable = '''
    CREATE TABLE IF NOT EXISTS $plots (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      farm_id INTEGER NOT NULL,
      name TEXT NOT NULL,
      area REAL NOT NULL DEFAULT 0,
      notes TEXT,
      FOREIGN KEY (farm_id) REFERENCES $farms(id)
    )
  ''';

  // =========================================================
  // MEDICINES
  // =========================================================

  static const String createMedicinesTable = '''
    CREATE TABLE IF NOT EXISTS $medicines (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      company TEXT,
      type TEXT,
      default_dose TEXT,
      unit TEXT,
      notes TEXT
    )
  ''';

  // =========================================================
  // SPRAYS
  // =========================================================
  //
  // One spray can contain 1 to 5 medicines.
  //
  // medicines_json stores:
  //
  // [
  //   {
  //     "medicine_id": 1,
  //     "medicine_name": "Medicine A",
  //     "dose": "10 ml"
  //   },
  //   {
  //     "medicine_id": 2,
  //     "medicine_name": "Medicine B",
  //     "dose": "20 ml"
  //   }
  // ]
  //
  // =========================================================

  static const String createSpraysTable = '''
    CREATE TABLE IF NOT EXISTS $sprays (
      id INTEGER PRIMARY KEY AUTOINCREMENT,

      medicine_id INTEGER NOT NULL,
      medicine_name TEXT NOT NULL,

      medicines_json TEXT,

      spray_date TEXT NOT NULL,
      day TEXT NOT NULL,
      dose TEXT NOT NULL,
      water_quantity TEXT NOT NULL,

      farm_name TEXT,
      plot_name TEXT,
      notes TEXT
    )
  ''';

  // =========================================================
  // REMINDERS
  // =========================================================

  static const String createRemindersTable = '''
    CREATE TABLE IF NOT EXISTS $reminders (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      description TEXT NOT NULL,
      reminder_date TEXT NOT NULL,
      is_completed INTEGER NOT NULL DEFAULT 0
    )
  ''';
}