import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/plot_model.dart';

class FirebasePlotService {
  FirebasePlotService._();

  static final FirebasePlotService instance =
  FirebasePlotService._();

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  // =========================================================
  // CURRENT USER ID
  // =========================================================

  String get _userId {
    final User? user =
        _auth.currentUser;

    if (user == null) {
      throw Exception(
        'User is not logged in.',
      );
    }

    return user.uid;
  }

  // =========================================================
  // FIREBASE PLOTS
  // =========================================================

  CollectionReference<Map<String, dynamic>> _plots(
      String firebaseFarmId,
      ) {
    return _firestore
        .collection('users')
        .doc(_userId)
        .collection('farms')
        .doc(firebaseFarmId)
        .collection('plots');
  }

  // =========================================================
  // ADD PLOT
  // =========================================================

  Future<void> addPlot({
    required String firebaseFarmId,
    required PlotModel plot,
  }) async {
    final DocumentReference<Map<String, dynamic>>
    document =
    _plots(firebaseFarmId).doc();

    await document.set({
      'firebaseId': document.id,
      'localFarmId': plot.farmId,
      'name': plot.name,
      'area': plot.area,
      'notes': plot.notes,
    });
  }

  // =========================================================
  // GET PLOTS FROM FIREBASE
  // =========================================================

  Future<List<Map<String, dynamic>>> getPlots({
    required String firebaseFarmId,
  }) async {
    final QuerySnapshot<Map<String, dynamic>>
    snapshot =
    await _plots(firebaseFarmId)
        .orderBy('name')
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
  // GET ALL PLOTS FROM ALL FIREBASE FARMS
  // =========================================================
  //
  // This is used when the farmer logs in again.
  //
  // Firebase structure:
  //
  // users
  //   └── USER_UID
  //       └── farms
  //           └── FARM_FIREBASE_ID
  //               └── plots
  //
  // We read every farm and then every plot belonging
  // to that farm.
  // =========================================================

  Future<List<Map<String, dynamic>>>
  getAllPlots() async {
    final CollectionReference<Map<String, dynamic>>
    farms =
    _firestore
        .collection('users')
        .doc(_userId)
        .collection('farms');

    final QuerySnapshot<Map<String, dynamic>>
    farmSnapshot =
    await farms.get();

    final List<Map<String, dynamic>>
    allPlots = [];

    for (final QueryDocumentSnapshot<Map<String, dynamic>>
    farmDocument in farmSnapshot.docs) {
      final QuerySnapshot<Map<String, dynamic>>
      plotSnapshot =
      await farms
          .doc(farmDocument.id)
          .collection('plots')
          .get();

      for (final QueryDocumentSnapshot<Map<String, dynamic>>
      plotDocument in plotSnapshot.docs) {
        allPlots.add({
          'id': plotDocument.id,
          'firebaseFarmId': farmDocument.id,
          ...plotDocument.data(),
        });
      }
    }

    return allPlots;
  }
}