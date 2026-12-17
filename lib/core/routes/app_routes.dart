import 'package:flutter/material.dart';

import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';

import '../../features/dashboard/dashboard_screen.dart';

import '../../features/farms/add_farm_screen.dart';
import '../../features/farms/farm_list_screen.dart';

import '../../features/plots/add_plot_screen.dart';
import '../../features/plots/plot_list_screen.dart';

import '../../features/medicines/medicine_list_screen.dart';

import '../../features/spray/add_spray_screen.dart';
import '../../features/spray/spray_history_screen.dart';

import '../../features/reminders/reminder_list_screen.dart';
import '../../features/reminders/add_reminder_screen.dart';

import '../../features/settings/settings_screen.dart';

import '../../features/reports/report_screen.dart';
import '../../features/reports/monthly_report_screen.dart';
import '../../features/reports/farm_wise_report_screen.dart';
import '../../features/reports/plot_wise_report_screen.dart';

class AppRoutes {
  AppRoutes._();

  // =========================================================
  // ROUTE NAMES
  // =========================================================

  static const String login = '/login';
  static const String register = '/register';

  static const String dashboard = '/';

  static const String farms = '/farms';
  static const String addFarm = '/farms/add';

  static const String plots = '/plots';
  static const String addPlot = '/plots/add';

  static const String medicines = '/medicines';

  static const String addSpray = '/spray/add';
  static const String sprayHistory = '/spray/history';

  static const String reminders = '/reminders';
  static const String addReminder = '/reminders/add';

  // Reports
  static const String reports = '/reports';
  static const String monthlyReport = '/reports/monthly';
  static const String farmWiseReport = '/reports/farm-wise';
  static const String plotWiseReport = '/reports/plot-wise';

  static const String settings = '/settings';

  // =========================================================
  // STATIC ROUTES
  // =========================================================

  static final Map<String, WidgetBuilder> routes = {
    // =======================================================
    // AUTHENTICATION
    // =======================================================

    login: (context) =>
    const LoginScreen(),

    register: (context) =>
    const RegisterScreen(),

    // =======================================================
    // DASHBOARD
    // =======================================================

    dashboard: (context) =>
    const DashboardScreen(),

    // =======================================================
    // FARMS
    // =======================================================

    farms: (context) =>
    const FarmListScreen(),

    addFarm: (context) =>
    const AddFarmScreen(),

    // =======================================================
    // MEDICINES
    // =======================================================

    medicines: (context) =>
    const MedicineListScreen(),

    // =======================================================
    // SPRAY
    // =======================================================

    addSpray: (context) =>
    const AddSprayScreen(),

    sprayHistory: (context) =>
    const SprayHistoryScreen(),

    // =======================================================
    // REMINDERS
    // =======================================================

    reminders: (context) =>
    const ReminderListScreen(),

    addReminder: (context) =>
    const AddReminderScreen(),

    // =======================================================
    // REPORTS
    // =======================================================

    reports: (context) =>
    const ReportScreen(),

    monthlyReport: (context) =>
    const MonthlyReportScreen(),

    farmWiseReport: (context) =>
    const FarmWiseReportScreen(),

    plotWiseReport: (context) =>
    const PlotWiseReportScreen(),

    // =======================================================
    // SETTINGS
    // =======================================================

    settings: (context) =>
    const SettingsScreen(),
  };

  // =========================================================
  // DYNAMIC ROUTES
  // =========================================================

  static Route<dynamic>? onGenerateRoute(
      RouteSettings routeSettings,
      ) {
    switch (routeSettings.name) {
    // =====================================================
    // PLOTS
    // =====================================================

      case plots:
        final dynamic arguments =
            routeSettings.arguments;

        if (arguments is Map<String, dynamic>) {
          final int farmId =
          arguments['farmId'] as int;

          final String farmName =
              arguments['farmName']?.toString() ?? '';

          return MaterialPageRoute(
            builder: (context) =>
                PlotListScreen(
                  farmId: farmId,
                  farmName: farmName,
                ),
          );
        }

        return MaterialPageRoute(
          builder: (context) =>
              Scaffold(
                appBar: AppBar(
                  title: const Text('Plots'),
                ),
                body: const Center(
                  child: Text(
                    'Farm information is required.',
                  ),
                ),
              ),
        );

    // =====================================================
    // ADD PLOT
    // =====================================================

      case addPlot:
        final dynamic arguments =
            routeSettings.arguments;

        if (arguments is Map<String, dynamic>) {
          final int farmId =
          arguments['farmId'] as int;

          final String farmName =
              arguments['farmName']?.toString() ?? '';

          return MaterialPageRoute(
            builder: (context) =>
                AddPlotScreen(
                  farmId: farmId,
                  farmName: farmName,
                ),
          );
        }

        return MaterialPageRoute(
          builder: (context) =>
              Scaffold(
                appBar: AppBar(
                  title: const Text('Add Plot'),
                ),
                body: const Center(
                  child: Text(
                    'Farm information is required.',
                  ),
                ),
              ),
        );

    // =====================================================
    // DEFAULT
    // =====================================================

      default:
        return null;
    }
  }
}