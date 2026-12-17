import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/localization/app_language.dart';
import 'firebase_options.dart';
import 'repositories/medicine_repository.dart';
import 'repositories/spray_repository.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // =========================================================
  // FIREBASE INITIALIZE
  // =========================================================

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // =========================================================
  // LANGUAGE INITIALIZE
  // =========================================================

  await AppLanguage.instance.initialize();

  // =========================================================
  // DATABASE INITIALIZE
  // =========================================================

  await DatabaseService.instance.initialize();

  // =========================================================
  // REPOSITORIES INITIALIZE
  // =========================================================

  await MedicineRepository.instance.initialize();

  await SprayRepository.instance.initialize();

  // =========================================================
  // NOTIFICATION INITIALIZE
  // =========================================================

  await NotificationService.instance.initialize();

  await NotificationService.instance.requestPermission();

  // =========================================================
  // START APP
  // =========================================================

  runApp(
    const GrapeFarmingApp(),
  );
}