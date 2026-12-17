import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/medicine_model.dart';

class FirebaseMedicineService {
  FirebaseMedicineService._();

  static final FirebaseMedicineService instance =
  FirebaseMedicineService._();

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

  CollectionReference<Map<String, dynamic>> get _medicines {
    return _firestore
        .collection('users')
        .doc(_userId)
        .collection('medicines');
  }

  // =========================================================
  // ADD MEDICINE
  // =========================================================

  Future<String> addMedicine({
    required MedicineModel medicine,
    required int localMedicineId,
  }) async {
    final DocumentReference<Map<String, dynamic>> document =
    _medicines.doc();

    await document.set({
      'firebaseId': document.id,
      'localMedicineId': localMedicineId,
      'name': medicine.name,
      'company': medicine.company,
      'type': medicine.type,
      'defaultDose': medicine.defaultDose,
      'unit': medicine.unit,
      'notes': medicine.notes,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return document.id;
  }

  // =========================================================
  // GET ALL MEDICINES
  // =========================================================

  Future<List<Map<String, dynamic>>> getMedicines() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot =
    await _medicines.orderBy('name').get();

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
  // GET MEDICINES AS MODELS
  //
  // Used while restoring Firebase data into local SQLite.
  // =========================================================

  Future<List<MedicineModel>> getMedicinesAsModels() async {
    final List<Map<String, dynamic>> firebaseMedicines =
    await getMedicines();

    return firebaseMedicines.map((Map<String, dynamic> data) {
      return MedicineModel(
        firebaseId: data['firebaseId']?.toString() ??
            data['id']?.toString(),
        name: data['name']?.toString() ?? '',
        company: data['company']?.toString(),
        type: data['type']?.toString(),
        defaultDose: data['defaultDose']?.toString(),
        unit: data['unit']?.toString(),
        notes: data['notes']?.toString(),
      );
    }).toList();
  }

  // =========================================================
  // GET FIREBASE MEDICINE ID
  // =========================================================

  Future<String?> getFirebaseMedicineId(
      int localMedicineId,
      ) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot =
    await _medicines
        .where(
      'localMedicineId',
      isEqualTo: localMedicineId,
    )
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    return snapshot.docs.first.id;
  }

  // =========================================================
  // UPDATE MEDICINE
  // =========================================================

  Future<void> updateMedicine({
    required MedicineModel medicine,
  }) async {
    String? firebaseMedicineId =
        medicine.firebaseId;

    if (firebaseMedicineId == null &&
        medicine.id != null) {
      firebaseMedicineId =
      await getFirebaseMedicineId(
        medicine.id!,
      );
    }

    if (firebaseMedicineId == null) {
      throw Exception(
        'Firebase medicine document not found.',
      );
    }

    await _medicines
        .doc(firebaseMedicineId)
        .update({
      'name': medicine.name,
      'company': medicine.company,
      'type': medicine.type,
      'defaultDose': medicine.defaultDose,
      'unit': medicine.unit,
      'notes': medicine.notes,
      'localMedicineId': medicine.id,
      'firebaseId': firebaseMedicineId,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // =========================================================
  // DELETE MEDICINE
  // =========================================================

  Future<void> deleteMedicine(
      int localMedicineId,
      ) async {
    final String? firebaseMedicineId =
    await getFirebaseMedicineId(
      localMedicineId,
    );

    if (firebaseMedicineId == null) {
      return;
    }

    await _medicines
        .doc(firebaseMedicineId)
        .delete();
  }
}