import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/farm_model.dart';
import '../models/medicine_model.dart';
import '../models/plot_model.dart';
import '../models/spray_model.dart';
import 'database_service.dart';

class FirebaseLocalSyncService {
  FirebaseLocalSyncService._();

  static final FirebaseLocalSyncService instance =
  FirebaseLocalSyncService._();

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  final DatabaseService _databaseService =
      DatabaseService.instance;

  // =========================================================
  // CURRENT USER
  // =========================================================

  User get _currentUser {
    final User? user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    return user;
  }

  // =========================================================
  // SYNC ALL FIREBASE DATA TO LOCAL SQLITE
  // =========================================================

  Future<void> syncAll() async {
    final User user = _currentUser;

    final String userId = user.uid;

    // =======================================================
    // 1. SYNC MEDICINES
    // =======================================================

    await _syncMedicines(userId);

    // =======================================================
    // 2. SYNC FARMS
    // =======================================================

    final Map<String, int> farmIdMap =
    await _syncFarms(userId);

    // =======================================================
    // 3. SYNC PLOTS
    // =======================================================

    await _syncPlots(
      userId,
      farmIdMap,
    );

    // =======================================================
    // 4. SYNC SPRAYS
    // =======================================================

    await _syncSprays(userId);

    // =======================================================
    // 5. REMOVE DUPLICATES
    // =======================================================

    await _databaseService
        .removeDuplicateMedicinesAndSprays();
  }

  // =========================================================
  // MEDICINES
  // =========================================================

  Future<void> _syncMedicines(
      String userId,
      ) async {
    final CollectionReference<Map<String, dynamic>>
    medicinesCollection =
    _firestore
        .collection('users')
        .doc(userId)
        .collection('medicines');

    final QuerySnapshot<Map<String, dynamic>>
    snapshot =
    await medicinesCollection.get();

    for (final QueryDocumentSnapshot<Map<String, dynamic>>
    document in snapshot.docs) {
      final Map<String, dynamic> data =
      document.data();

      final String name =
          data['name']?.toString().trim() ?? '';

      if (name.isEmpty) {
        continue;
      }

      final String? company =
      _nullableString(data['company']);

      final String? type =
      _nullableString(data['type']);

      final String? defaultDose =
      _nullableString(data['defaultDose']);

      final String? unit =
      _nullableString(data['unit']);

      final String? notes =
      _nullableString(data['notes']);

      // -----------------------------------------------------
      // Check whether this medicine already exists locally.
      // -----------------------------------------------------

      final List<MedicineModel> localMedicines =
      await _databaseService.getMedicines();

      MedicineModel? existing;

      for (final MedicineModel medicine
      in localMedicines) {
        if (medicine.firebaseId == document.id) {
          existing = medicine;
          break;
        }
      }

      // -----------------------------------------------------
      // If firebaseId is not stored locally, check by name.
      // This helps with old/default medicines.
      // -----------------------------------------------------

      existing ??= _findMedicineByName(
        localMedicines,
        name,
      );

      if (existing != null) {
        continue;
      }

      final MedicineModel medicine =
      MedicineModel(
        name: name,
        firebaseId: document.id,
        company: company,
        type: type,
        defaultDose: defaultDose,
        unit: unit,
        notes: notes,
      );

      await _databaseService.insertMedicine(
        medicine,
      );
    }
  }

  // =========================================================
  // FARMS
  // =========================================================

  Future<Map<String, int>> _syncFarms(
      String userId,
      ) async {
    final CollectionReference<Map<String, dynamic>>
    farmsCollection =
    _firestore
        .collection('users')
        .doc(userId)
        .collection('farms');

    final QuerySnapshot<Map<String, dynamic>>
    snapshot =
    await farmsCollection.get();

    final List<FarmModel> localFarms =
    await _databaseService.getFarms();

    final Map<String, int> farmIdMap =
    <String, int>{};

    for (final QueryDocumentSnapshot<Map<String, dynamic>>
    document in snapshot.docs) {
      final Map<String, dynamic> data =
      document.data();

      final String name =
          data['name']?.toString().trim() ?? '';

      if (name.isEmpty) {
        continue;
      }

      final int? localFarmId =
      _parseInt(data['localFarmId']);

      FarmModel? existing;

      // -----------------------------------------------------
      // First try localFarmId.
      // -----------------------------------------------------

      if (localFarmId != null) {
        for (final FarmModel farm in localFarms) {
          if (farm.id == localFarmId) {
            existing = farm;
            break;
          }
        }
      }

      // -----------------------------------------------------
      // Then try farm name.
      // -----------------------------------------------------

      existing ??= _findFarmByName(
        localFarms,
        name,
      );

      // -----------------------------------------------------
      // If farm does not exist locally, create it.
      // -----------------------------------------------------

      if (existing == null) {
        final FarmModel farm =
        FarmModel(
          name: name,
          location:
          _nullableString(data['location']),
          area:
          _parseDouble(data['area']),
          notes:
          _nullableString(data['notes']),
          createdAt:
          _parseDateTime(
            data['createdAt'],
          ),
        );

        final int newLocalId =
        await _databaseService.insertFarm(
          farm,
        );

        farmIdMap[document.id] =
            newLocalId;
      } else {
        farmIdMap[document.id] =
        existing.id!;
      }
    }

    return farmIdMap;
  }

  // =========================================================
  // PLOTS
  // =========================================================

  Future<void> _syncPlots(
      String userId,
      Map<String, int> farmIdMap,
      ) async {
    final CollectionReference<Map<String, dynamic>>
    farmsCollection =
    _firestore
        .collection('users')
        .doc(userId)
        .collection('farms');

    final List<FarmModel> localFarms =
    await _databaseService.getFarms();

    for (final String firebaseFarmId
    in farmIdMap.keys) {
      final int? localFarmId =
      farmIdMap[firebaseFarmId];

      if (localFarmId == null) {
        continue;
      }

      final QuerySnapshot<Map<String, dynamic>>
      plotSnapshot =
      await farmsCollection
          .doc(firebaseFarmId)
          .collection('plots')
          .get();

      final List<PlotModel> localPlots =
      await _databaseService.getPlots(
        localFarmId,
      );

      for (final QueryDocumentSnapshot<Map<String, dynamic>>
      document in plotSnapshot.docs) {
        final Map<String, dynamic> data =
        document.data();

        final String name =
            data['name']?.toString().trim() ?? '';

        if (name.isEmpty) {
          continue;
        }

        bool exists = false;

        for (final PlotModel plot
        in localPlots) {
          if (plot.name.trim().toLowerCase() ==
              name.toLowerCase()) {
            exists = true;
            break;
          }
        }

        if (exists) {
          continue;
        }

        final PlotModel plot =
        PlotModel(
          farmId: localFarmId,
          name: name,
          area:
          _parseDouble(data['area']),
          notes:
          _nullableString(data['notes']),
        );

        await _databaseService.insertPlot(
          plot,
        );
      }
    }

    // Prevent analyzer warning for localFarms
    // while keeping this method easy to extend.
    localFarms.length;
  }

  // =========================================================
  // SPRAYS
  // =========================================================

  Future<void> _syncSprays(
      String userId,
      ) async {
    final CollectionReference<Map<String, dynamic>>
    spraysCollection =
    _firestore
        .collection('users')
        .doc(userId)
        .collection('sprays');

    final QuerySnapshot<Map<String, dynamic>>
    snapshot =
    await spraysCollection.get();

    final List<SprayModel> localSprays =
    await _databaseService.getSprays();

    for (final QueryDocumentSnapshot<Map<String, dynamic>>
    document in snapshot.docs) {
      final Map<String, dynamic> data =
      document.data();

      final int? localSprayId =
      _parseInt(data['localSprayId']);

      // -----------------------------------------------------
      // Avoid importing the same spray twice.
      // -----------------------------------------------------

      if (localSprayId != null) {
        bool exists = false;

        for (final SprayModel spray
        in localSprays) {
          if (spray.id == localSprayId) {
            exists = true;
            break;
          }
        }

        if (exists) {
          continue;
        }
      }

      // -----------------------------------------------------
      // Read medicines from Firebase.
      // -----------------------------------------------------

      final List<SprayMedicine>
      medicines =
      _parseSprayMedicines(
        data['medicines'],
        data,
      );

      if (medicines.isEmpty) {
        continue;
      }

      final DateTime sprayDate =
      _parseDateTime(
        data['sprayDate'],
      );

      final SprayModel spray =
      SprayModel(
        medicines: medicines,
        sprayDate: sprayDate,
        day:
        data['day']?.toString() ?? '',
        waterQuantity:
        data['waterQuantity']?.toString() ?? '',
        farmName:
        _nullableString(data['farmName']),
        plotName:
        _nullableString(data['plotName']),
        notes:
        _nullableString(data['notes']),
      );

      await _databaseService.insertSpray(
        spray,
      );
    }
  }

  // =========================================================
  // PARSE SPRAY MEDICINES
  // =========================================================

  List<SprayMedicine> _parseSprayMedicines(
      dynamic value,
      Map<String, dynamic> data,
      ) {
    final List<SprayMedicine> result =
    <SprayMedicine>[];

    if (value is List) {
      for (final dynamic item in value) {
        if (item is Map) {
          final Map<String, dynamic> medicine =
          Map<String, dynamic>.from(item);

          result.add(
            SprayMedicine(
              medicineId:
              _parseInt(
                medicine['medicineId'],
              ) ??
                  0,
              medicineName:
              medicine['medicineName']
                  ?.toString() ??
                  '',
              dose:
              medicine['dose']
                  ?.toString() ??
                  '',
            ),
          );
        }
      }
    }

    // -------------------------------------------------------
    // Old single-medicine Firebase format fallback.
    // -------------------------------------------------------

    if (result.isEmpty) {
      final String medicineName =
          data['medicineNames']
              ?.toString() ??
              data['medicineName']
                  ?.toString() ??
              '';

      final String dose =
          data['dose']
              ?.toString() ??
              '';

      if (medicineName.trim().isNotEmpty) {
        result.add(
          SprayMedicine(
            medicineId:
            _parseInt(
              data['medicineId'],
            ) ??
                0,
            medicineName:
            medicineName.trim(),
            dose: dose,
          ),
        );
      }
    }

    return result;
  }

  // =========================================================
  // FIND MEDICINE
  // =========================================================

  MedicineModel? _findMedicineByName(
      List<MedicineModel> medicines,
      String name,
      ) {
    for (final MedicineModel medicine
    in medicines) {
      if (medicine.name.trim().toLowerCase() ==
          name.trim().toLowerCase()) {
        return medicine;
      }
    }

    return null;
  }

  // =========================================================
  // FIND FARM
  // =========================================================

  FarmModel? _findFarmByName(
      List<FarmModel> farms,
      String name,
      ) {
    for (final FarmModel farm in farms) {
      if (farm.name.trim().toLowerCase() ==
          name.trim().toLowerCase()) {
        return farm;
      }
    }

    return null;
  }

  // =========================================================
  // STRING
  // =========================================================

  String? _nullableString(
      dynamic value,
      ) {
    if (value == null) {
      return null;
    }

    final String text =
    value.toString().trim();

    if (text.isEmpty) {
      return null;
    }

    return text;
  }

  // =========================================================
  // INT
  // =========================================================

  int? _parseInt(
      dynamic value,
      ) {
    if (value == null) {
      return null;
    }

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value.toString(),
    );
  }

  // =========================================================
  // DOUBLE
  // =========================================================

  double _parseDouble(
      dynamic value,
      ) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
      value.toString(),
    ) ??
        0;
  }

  // =========================================================
  // DATE TIME
  // =========================================================

  DateTime _parseDateTime(
      dynamic value,
      ) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    if (value == null) {
      return DateTime.now();
    }

    return DateTime.tryParse(
      value.toString(),
    ) ??
        DateTime.now();
  }
}