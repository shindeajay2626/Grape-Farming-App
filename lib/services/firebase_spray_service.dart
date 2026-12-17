import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/spray_model.dart';

class FirebaseSprayService {
  FirebaseSprayService._();

  static final FirebaseSprayService instance =
  FirebaseSprayService._();

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  String get _userId {
    final User? user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _sprays {
    return _firestore
        .collection('users')
        .doc(_userId)
        .collection('sprays');
  }

  // =========================================================
  // ADD SPRAY
  // =========================================================

  Future<String> addSpray({
    required SprayModel spray,
    required int localSprayId,
  }) async {
    final DocumentReference<Map<String, dynamic>> document =
    _sprays.doc();

    await document.set({
      'firebaseId': document.id,
      'localSprayId': localSprayId,

      // =====================================================
      // MEDICINES
      // =====================================================

      'medicines': spray.medicines
          .map(
            (SprayMedicine medicine) => {
          'medicineId': medicine.medicineId,
          'medicineName': medicine.medicineName,
          'dose': medicine.dose,
        },
      )
          .toList(),

      'medicineNames': spray.medicineNamesText,
      'medicinesWithDose': spray.medicinesWithDoseText,

      // =====================================================
      // SPRAY DETAILS
      // =====================================================

      'sprayDate': Timestamp.fromDate(
        spray.sprayDate,
      ),

      'day': spray.day,

      'waterQuantity': spray.waterQuantity,

      'farmName': spray.farmName,

      'plotName': spray.plotName,

      'notes': spray.notes,

      // =====================================================
      // TIMESTAMP
      // =====================================================

      'createdAt': FieldValue.serverTimestamp(),
    });

    return document.id;
  }

  // =========================================================
  // GET ALL SPRAYS
  // =========================================================

  Future<List<Map<String, dynamic>>> getSprays() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot =
    await _sprays
        .orderBy(
      'sprayDate',
      descending: true,
    )
        .get();

    return snapshot.docs
        .map(
          (doc) => {
        'id': doc.id,
        ...doc.data(),
      },
    )
        .toList();
  }

  // =========================================================
  // GET FIREBASE SPRAY ID
  // =========================================================

  Future<String?> getFirebaseSprayId(
      int localSprayId,
      ) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot =
    await _sprays
        .where(
      'localSprayId',
      isEqualTo: localSprayId,
    )
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    return snapshot.docs.first.id;
  }

  // =========================================================
  // UPDATE SPRAY
  // =========================================================

  Future<void> updateSpray({
    required SprayModel spray,
  }) async {
    if (spray.id == null) {
      throw Exception(
        'Local spray ID is required for update.',
      );
    }

    final String? firebaseSprayId =
    await getFirebaseSprayId(
      spray.id!,
    );

    if (firebaseSprayId == null) {
      throw Exception(
        'Firebase spray document not found.',
      );
    }

    await _sprays
        .doc(firebaseSprayId)
        .update({
      'localSprayId': spray.id,

      'medicines': spray.medicines
          .map(
            (SprayMedicine medicine) => {
          'medicineId': medicine.medicineId,
          'medicineName': medicine.medicineName,
          'dose': medicine.dose,
        },
      )
          .toList(),

      'medicineNames': spray.medicineNamesText,

      'medicinesWithDose':
      spray.medicinesWithDoseText,

      'sprayDate': Timestamp.fromDate(
        spray.sprayDate,
      ),

      'day': spray.day,

      'waterQuantity':
      spray.waterQuantity,

      'farmName':
      spray.farmName,

      'plotName':
      spray.plotName,

      'notes':
      spray.notes,

      'updatedAt':
      FieldValue.serverTimestamp(),
    });
  }

  // =========================================================
  // DELETE SPRAY
  // =========================================================

  Future<void> deleteSpray(
      int localSprayId,
      ) async {
    final String? firebaseSprayId =
    await getFirebaseSprayId(
      localSprayId,
    );

    if (firebaseSprayId == null) {
      return;
    }

    await _sprays
        .doc(firebaseSprayId)
        .delete();
  }
}