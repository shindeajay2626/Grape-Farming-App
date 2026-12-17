import '../models/spray_model.dart';
import '../services/database_service.dart';
import '../services/firebase_spray_service.dart';

class SprayRepository {
  SprayRepository._();

  static final SprayRepository instance =
  SprayRepository._();

  final DatabaseService _databaseService =
      DatabaseService.instance;

  final FirebaseSprayService _firebaseSprayService =
      FirebaseSprayService.instance;

  List<SprayModel> _sprays = [];

  // =========================================================
  // INITIALIZE
  // =========================================================

  Future<void> initialize() async {
    await reload();
  }

  // =========================================================
  // RELOAD FROM LOCAL DATABASE
  // =========================================================

  Future<void> reload() async {
    _sprays = await _databaseService.getSprays();
  }

  // =========================================================
  // GET ALL
  // =========================================================

  List<SprayModel> getAll() {
    final List<SprayModel> result =
    List<SprayModel>.from(_sprays);

    result.sort(
          (SprayModel a, SprayModel b) =>
          b.sprayDate.compareTo(a.sprayDate),
    );

    return List.unmodifiable(result);
  }

  // =========================================================
  // GET BY ID
  // =========================================================

  SprayModel? getById(int id) {
    for (final SprayModel spray in _sprays) {
      if (spray.id == id) {
        return spray;
      }
    }

    return null;
  }

  // =========================================================
  // ADD
  // =========================================================

  Future<SprayModel> add(
      SprayModel spray,
      ) async {
    // -------------------------------------------------------
    // 1. SAVE TO LOCAL SQLITE
    // -------------------------------------------------------

    final int localId =
    await _databaseService.insertSpray(spray);

    final SprayModel newSpray =
    spray.copyWith(
      id: localId,
    );

    _sprays.add(newSpray);

    // -------------------------------------------------------
    // 2. SAVE TO FIREBASE
    // -------------------------------------------------------

    try {
      await _firebaseSprayService.addSpray(
        spray: newSpray,
        localSprayId: localId,
      );
    } catch (e) {
      // IMPORTANT:
      // Local SQLite save should remain successful even
      // if Firebase is temporarily unavailable.
      //
      // This keeps the app usable offline.
      //
      // Firebase can be synced later.
    }

    return newSpray;
  }

  // =========================================================
  // UPDATE
  // =========================================================

  Future<SprayModel> update(
      SprayModel spray,
      ) async {
    if (spray.id == null) {
      return spray;
    }

    // -------------------------------------------------------
    // 1. UPDATE LOCAL SQLITE
    // -------------------------------------------------------

    await _databaseService.updateSpray(
      spray,
    );

    final int index =
    _sprays.indexWhere(
          (SprayModel item) =>
      item.id == spray.id,
    );

    if (index != -1) {
      _sprays[index] = spray;
    }

    // -------------------------------------------------------
    // 2. UPDATE FIREBASE
    // -------------------------------------------------------

    try {
      await _firebaseSprayService.updateSpray(
        spray: spray,
      );
    } catch (e) {
      // Keep local update successful if Firebase is
      // temporarily unavailable.
    }

    return spray;
  }

  // =========================================================
  // DELETE
  // =========================================================

  Future<void> delete(
      int id,
      ) async {
    // -------------------------------------------------------
    // 1. DELETE FROM LOCAL SQLITE
    // -------------------------------------------------------

    await _databaseService.deleteSpray(
      id,
    );

    _sprays.removeWhere(
          (SprayModel spray) =>
      spray.id == id,
    );

    // -------------------------------------------------------
    // 2. DELETE FROM FIREBASE
    // -------------------------------------------------------

    try {
      await _firebaseSprayService.deleteSpray(
        id,
      );
    } catch (e) {
      // Keep local delete successful if Firebase is
      // temporarily unavailable.
    }
  }

  // =========================================================
  // SEARCH
  // =========================================================

  List<SprayModel> search(
      String query,
      ) {
    final String searchQuery =
    query.trim().toLowerCase();

    if (searchQuery.isEmpty) {
      return getAll();
    }

    final List<SprayModel> result =
    _sprays.where(
          (SprayModel spray) {
        return spray.medicineName
            .toLowerCase()
            .contains(searchQuery) ||
            spray.day
                .toLowerCase()
                .contains(searchQuery) ||
            spray.dose
                .toLowerCase()
                .contains(searchQuery) ||
            spray.waterQuantity
                .toLowerCase()
                .contains(searchQuery) ||
            (spray.farmName
                ?.toLowerCase()
                .contains(searchQuery) ??
                false) ||
            (spray.plotName
                ?.toLowerCase()
                .contains(searchQuery) ??
                false) ||
            (spray.notes
                ?.toLowerCase()
                .contains(searchQuery) ??
                false);
      },
    ).toList();

    result.sort(
          (SprayModel a, SprayModel b) =>
          b.sprayDate.compareTo(
            a.sprayDate,
          ),
    );

    return List.unmodifiable(result);
  }
}