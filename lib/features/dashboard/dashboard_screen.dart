import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/date_utils.dart';
import '../../repositories/farm_repository.dart';
import '../../repositories/medicine_repository.dart';
import '../../repositories/plot_repository.dart';
import '../../repositories/reminder_repository.dart';
import '../../repositories/spray_repository.dart';
import '../../models/reminder_model.dart';
import 'widgets/farm_summary_card.dart';
import 'widgets/reminder_card.dart';
import 'widgets/spray_summary_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final FarmRepository _farmRepository = FarmRepository.instance;

  final PlotRepository _plotRepository = PlotRepository.instance;

  final MedicineRepository _medicineRepository =
      MedicineRepository.instance;

  final SprayRepository _sprayRepository = SprayRepository.instance;

  final ReminderRepository _reminderRepository =
      ReminderRepository.instance;

  int _farmCount = 0;
  int _plotCount = 0;
  int _medicineCount = 0;
  int _totalSprays = 0;
  int _monthlySprays = 0;

  List<ReminderModel> _upcomingReminders = [];

  bool _isLoading = true;

  // =============================================================
  // FARMER NAME
  // =============================================================

  String get _farmerName {
    final User? user = FirebaseAuth.instance.currentUser;

    final String name =
        user?.displayName?.trim() ?? '';

    if (name.isNotEmpty) {
      return name;
    }

    return 'Farmer';
  }

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final farms = await _farmRepository.getAll();

      int plotCount = 0;

      for (final farm in farms) {
        if (farm.id != null) {
          final plots = await _plotRepository.getAll(farm.id!);
          plotCount += plots.length;
        }
      }

      final medicines = _medicineRepository.getAll();

      final sprays = _sprayRepository.getAll();

      final DateTime now = DateTime.now();

      final int monthlySprays = sprays.where((spray) {
        return spray.sprayDate.year == now.year &&
            spray.sprayDate.month == now.month;
      }).length;

      final List<ReminderModel> allReminders =
      _reminderRepository.getAll();

      final List<ReminderModel> upcomingReminders = allReminders
          .where((ReminderModel reminder) {
        return !reminder.isCompleted &&
            reminder.reminderDate.isAfter(now);
      })
          .take(5)
          .toList();

      if (!mounted) {
        return;
      }

      setState(() {
        _farmCount = farms.length;
        _plotCount = plotCount;
        _medicineCount = medicines.length;
        _totalSprays = sprays.length;
        _monthlySprays = monthlySprays;
        _upcomingReminders = upcomingReminders;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      final AppLocalizations localization =
      AppLocalizations.of(context);

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Text(
            '${localization.dashboardDataLoadFailed}: $e',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localization =
    AppLocalizations.of(context);

    final String currentDate =
    AppDateUtils.getCurrentDate();

    final String currentDay =
    AppDateUtils.getCurrentDay();

    final ThemeData theme =
    Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 20,
        title: Row(
          children: [
            CircleAvatar(
              radius: 21,
              backgroundColor: Colors.green.shade100,
              child: Icon(
                Icons.person,
                color: Colors.green.shade700,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Welcome',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme
                          .colorScheme
                          .onSurfaceVariant,
                    ),
                  ),

                  Text(
                    _farmerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      body: RefreshIndicator(
        color: Colors.green,
        onRefresh: _loadDashboardData,
        child: SingleChildScrollView(
          physics:
          const AlwaysScrollableScrollPhysics(),
          padding:
          const EdgeInsets.fromLTRB(
            16,
            14,
            16,
            28,
          ),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                localization.today,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                  FontWeight.w600,
                  color: theme
                      .colorScheme
                      .onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 8),

              _TodayCard(
                currentDate: currentDate,
                currentDay: currentDay,
              ),

              const SizedBox(height: 20),

              if (_isLoading)
                const Center(
                  child: Padding(
                    padding:
                    EdgeInsets.symmetric(
                      vertical: 36,
                    ),
                    child:
                    CircularProgressIndicator(),
                  ),
                )
              else ...[
                FarmSummaryCard(
                  farmCount: _farmCount,
                  plotCount: _plotCount,
                ),

                const SizedBox(height: 12),

                SpraySummaryCard(
                  totalSprays: _totalSprays,
                  monthlySprays:
                  _monthlySprays,
                ),

                const SizedBox(height: 12),

                _MedicinesSummaryCard(
                  medicineCount:
                  _medicineCount,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.medicines,
                    ).then(
                          (_) => _loadDashboardData(),
                    );
                  },
                ),

                const SizedBox(height: 12),

                ReminderCard(
                  reminders:
                  _upcomingReminders,
                ),
              ],

              const SizedBox(height: 28),

              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _DashboardCard(
                      icon: Icons
                          .agriculture_outlined,
                      title:
                      localization.farms,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.farms,
                        ).then(
                              (_) =>
                              _loadDashboardData(),
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: _DashboardCard(
                      icon: Icons
                          .grid_view_rounded,
                      title:
                      localization.plots,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.plots,
                        ).then(
                              (_) =>
                              _loadDashboardData(),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _DashboardCard(
                      icon: Icons
                          .medication_outlined,
                      title:
                      localization.medicines,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.medicines,
                        ).then(
                              (_) =>
                              _loadDashboardData(),
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: _DashboardCard(
                      icon: Icons
                          .water_drop_outlined,
                      title:
                      localization.addSpray,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.addSpray,
                        ).then(
                              (_) =>
                              _loadDashboardData(),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _DashboardCard(
                      icon: Icons
                          .history_rounded,
                      title:
                      localization.sprayHistory,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.sprayHistory,
                        ).then(
                              (_) =>
                              _loadDashboardData(),
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: _DashboardCard(
                      icon: Icons
                          .notifications_active_outlined,
                      title:
                      localization.reminders,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.reminders,
                        ).then(
                              (_) =>
                              _loadDashboardData(),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _DashboardCard(
                      icon: Icons
                          .bar_chart_rounded,
                      title:
                      localization.reports,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.reports,
                        ).then(
                              (_) =>
                              _loadDashboardData(),
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: _DashboardCard(
                      icon: Icons
                          .settings_outlined,
                      title:
                      localization.settings,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.settings,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================
// TODAY CARD
// =============================================================

class _TodayCard extends StatelessWidget {
  final String currentDate;
  final String currentDay;

  const _TodayCard({
    required this.currentDate,
    required this.currentDay,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 1.5,
      shadowColor:
      Colors.black.withValues(alpha: 0.16),
      shape: RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius:
                BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.calendar_month_rounded,
                color: Colors.green.shade700,
                size: 28,
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    currentDate,
                    style:
                    const TextStyle(
                      fontSize: 18,
                      fontWeight:
                      FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    currentDay,
                    style: TextStyle(
                      fontSize: 14,
                      color:
                      Colors.grey.shade700,
                      fontWeight:
                      FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================
// MEDICINES SUMMARY CARD
// =============================================================

class _MedicinesSummaryCard
    extends StatelessWidget {
  final int medicineCount;
  final VoidCallback onTap;

  const _MedicinesSummaryCard({
    required this.medicineCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localization =
    AppLocalizations.of(context);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 1.5,
      shadowColor:
      Colors.black.withValues(alpha: 0.14),
      shape: RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius:
        BorderRadius.circular(16),
        child: Padding(
          padding:
          const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color:
                  Colors.green.shade100,
                  borderRadius:
                  BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.medication_rounded,
                  color:
                  Colors.green.shade700,
                  size: 27,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      localization.medicines,
                      style:
                      const TextStyle(
                        fontSize: 16,
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '$medicineCount '
                          '${localization.medicinesAvailable}',
                      style: TextStyle(
                        fontSize: 13,
                        color:
                        Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),

              Text(
                medicineCount.toString(),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight:
                  FontWeight.w800,
                  color:
                  Colors.green.shade700,
                ),
              ),

              const SizedBox(width: 4),

              Icon(
                Icons.chevron_right_rounded,
                color:
                Colors.grey.shade500,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================
// DASHBOARD QUICK ACTION CARD
// =============================================================

class _DashboardCard
    extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 1.2,
      shadowColor:
      Colors.black.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius:
        BorderRadius.circular(16),
        child: Padding(
          padding:
          const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 18,
          ),
          child: Column(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color:
                  Colors.green.shade50,
                  borderRadius:
                  BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  size: 27,
                  color:
                  Colors.green.shade700,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                title,
                textAlign:
                TextAlign.center,
                maxLines: 2,
                overflow:
                TextOverflow.ellipsis,
                style:
                const TextStyle(
                  fontSize: 14,
                  fontWeight:
                  FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}