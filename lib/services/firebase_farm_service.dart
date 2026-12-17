import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/farm_model.dart';

class FirebaseFarmService {
  FirebaseFarmService._();

  static final FirebaseFarmService instance =
  FirebaseFarmService._();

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

  CollectionReference<Map<String, dynamic>> get _farms {
    return _firestore
        .collection('users')
        .doc(_userId)
        .collection('farms');
  }

  Future<String> addFarm(
      FarmModel farm, {
        int? localFarmId,
      }) async {
    final DocumentReference<Map<String, dynamic>> document =
    _farms.doc();

    await document.set({
      'firebaseId': document.id,
      'localFarmId': localFarmId,
      'name': farm.name,
      'location': farm.location,
      'area': farm.area,
      'notes': farm.notes,
      'createdAt': Timestamp.fromDate(farm.createdAt),
    });

    return document.id;
  }

  Future<String?> getFirebaseFarmId(
      int localFarmId,
      ) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot =
    await _farms
        .where(
      'localFarmId',
      isEqualTo: localFarmId,
    )
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    return snapshot.docs.first.id;
  }

  Future<List<Map<String, dynamic>>> getFarms() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot =
    await _farms.orderBy('name').get();

    return snapshot.docs
        .map(
          (doc) => {
        'id': doc.id,
        ...doc.data(),
      },
    )
        .toList();
  }
}