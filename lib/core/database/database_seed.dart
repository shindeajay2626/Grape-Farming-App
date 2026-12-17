import 'package:sqflite/sqflite.dart';

import 'database_tables.dart';

class DatabaseSeed {
  DatabaseSeed._();

  static Future<void> seed(
      Database database,
      ) async {
    final List<Map<String, dynamic>> medicines =
    await database.query(
      DatabaseTables.medicines,
      limit: 1,
    );

    // Medicines already exist.
    // Do not insert them again.
    if (medicines.isNotEmpty) {
      return;
    }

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
      'BORIC ACID',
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
      'M-45 ',
      'FOLICUR',
      'TILT',
      'TRACER',
      'SIRP',
      'ACTARA',
      'LIBSREL ZINC',
      'NOCODE 2000',
      'ROCYME CROP',
      'BIOZYME CROP',
      ' ZINC SULPHATE',
      'FERROUS SULPHATE',
      'MANGANESE SULPHATE',
      'BORAX',
      'VANITA MAGNESIUM SULPHATE',
      'GANDHAK 90',
    ];

    for (final String medicineName in medicineNames) {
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
}