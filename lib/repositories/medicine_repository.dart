import '../models/medicine_model.dart';
import '../services/database_service.dart';
import '../services/firebase_medicine_service.dart';

class MedicineRepository {
  MedicineRepository._();

  static final MedicineRepository instance =
  MedicineRepository._();

  final DatabaseService _databaseService =
      DatabaseService.instance;

  final FirebaseMedicineService _firebaseMedicineService =
      FirebaseMedicineService.instance;

  List<MedicineModel> _medicines = [];

  // =========================================================
  // INITIALIZE
  // =========================================================

  Future<void> initialize() async {
    await reload();
  }

  // =========================================================
  // RELOAD FROM DATABASE
  // =========================================================

  Future<void> reload() async {
    _medicines =
    await _databaseService.getMedicines();
  }

  // =========================================================
  // GET ALL
  // =========================================================

  List<MedicineModel> getAll() {
    return List.unmodifiable(
      _medicines,
    );
  }

  // =========================================================
  // GET BY ID
  // =========================================================

  MedicineModel? getById(int id) {
    for (final MedicineModel medicine
    in _medicines) {
      if (medicine.id == id) {
        return medicine;
      }
    }

    return null;
  }

  // =========================================================
  // ADD
  // =========================================================

  Future<MedicineModel> add(
      MedicineModel medicine,
      ) async {
    // -------------------------------------------------------
    // 1. SAVE TO LOCAL SQLITE
    // -------------------------------------------------------

    final int localId =
    await _databaseService.insertMedicine(
      medicine,
    );

    MedicineModel newMedicine =
    medicine.copyWith(
      id: localId,
    );

    _medicines.add(newMedicine);

    // -------------------------------------------------------
    // 2. SAVE TO FIREBASE
    // -------------------------------------------------------

    try {
      final String firebaseId =
      await _firebaseMedicineService.addMedicine(
        medicine: newMedicine,
        localMedicineId: localId,
      );

      // Store Firebase ID in local model.
      newMedicine = newMedicine.copyWith(
        firebaseId: firebaseId,
      );

      // Update local cache.
      final int index =
      _medicines.indexWhere(
            (MedicineModel item) =>
        item.id == localId,
      );

      if (index != -1) {
        _medicines[index] = newMedicine;
      }
    } catch (_) {
      // Local SQLite save remains successful
      // if Firebase is temporarily unavailable.
    }

    return newMedicine;
  }

  // =========================================================
  // UPDATE
  // =========================================================

  Future<MedicineModel> update(
      MedicineModel medicine,
      ) async {
    if (medicine.id == null) {
      return medicine;
    }

    // -------------------------------------------------------
    // 1. UPDATE LOCAL SQLITE
    // -------------------------------------------------------

    await _databaseService.updateMedicine(
      medicine,
    );

    final int index =
    _medicines.indexWhere(
          (MedicineModel item) =>
      item.id == medicine.id,
    );

    if (index != -1) {
      _medicines[index] = medicine;
    }

    // -------------------------------------------------------
    // 2. UPDATE FIREBASE
    // -------------------------------------------------------

    try {
      await _firebaseMedicineService.updateMedicine(
        medicine: medicine,
      );
    } catch (_) {
      // Keep local update successful if Firebase
      // is temporarily unavailable.
    }

    return medicine;
  }

  // =========================================================
  // DELETE
  // =========================================================

  Future<void> delete(int id) async {
    // -------------------------------------------------------
    // 1. DELETE FROM LOCAL SQLITE
    // -------------------------------------------------------

    await _databaseService.deleteMedicine(
      id,
    );

    _medicines.removeWhere(
          (MedicineModel medicine) =>
      medicine.id == id,
    );

    // -------------------------------------------------------
    // 2. DELETE FROM FIREBASE
    // -------------------------------------------------------

    try {
      await _firebaseMedicineService.deleteMedicine(
        id,
      );
    } catch (_) {
      // Keep local delete successful if Firebase
      // is temporarily unavailable.
    }
  }

  // =========================================================
  // SEARCH
  // =========================================================

  List<MedicineModel> search(
      String query,
      ) {
    final String searchQuery =
    query.trim().toLowerCase();

    if (searchQuery.isEmpty) {
      return getAll();
    }

    return _medicines.where(
          (MedicineModel medicine) {
        return medicine.name
            .toLowerCase()
            .contains(searchQuery) ||
            (medicine.company
                ?.toLowerCase()
                .contains(searchQuery) ??
                false) ||
            (medicine.type
                ?.toLowerCase()
                .contains(searchQuery) ??
                false) ||
            (medicine.defaultDose
                ?.toLowerCase()
                .contains(searchQuery) ??
                false) ||
            (medicine.notes
                ?.toLowerCase()
                .contains(searchQuery) ??
                false);
      },
    ).toList();
  }
}