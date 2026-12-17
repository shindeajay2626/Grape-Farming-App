import 'package:flutter/material.dart';

import '../../models/spray_model.dart';
import '../../repositories/spray_repository.dart';
import 'report_preview_screen.dart';

class MonthlyReportScreen extends StatefulWidget {
  const MonthlyReportScreen({super.key});

  @override
  State<MonthlyReportScreen> createState() =>
      _MonthlyReportScreenState();
}

class _MonthlyReportScreenState
    extends State<MonthlyReportScreen> {
  final SprayRepository _repository =
      SprayRepository.instance;

  late DateTime _selectedMonth;

  List<SprayModel> _sprays = [];

  @override
  void initState() {
    super.initState();

    final DateTime now = DateTime.now();

    _selectedMonth = DateTime(
      now.year,
      now.month,
    );

    _loadReport();
  }

  void _loadReport() {
    final List<SprayModel> allSprays =
    _repository.getAll();

    final List<SprayModel> monthlySprays =
    allSprays.where(
          (SprayModel spray) {
        return spray.sprayDate.year ==
            _selectedMonth.year &&
            spray.sprayDate.month ==
                _selectedMonth.month;
      },
    ).toList();

    monthlySprays.sort(
          (SprayModel a, SprayModel b) {
        return b.sprayDate.compareTo(
          a.sprayDate,
        );
      },
    );

    setState(() {
      _sprays = monthlySprays;
    });
  }

  void _previousMonth() {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month - 1,
      );
    });

    _loadReport();
  }

  void _nextMonth() {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + 1,
      );
    });

    _loadReport();
  }

  String _monthName(int month) {
    const List<String> months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return months[month - 1];
  }

  String _formatDate(DateTime date) {
    final String day =
    date.day.toString().padLeft(2, '0');

    final String month =
    date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  double _totalDose() {
    double total = 0;

    for (final SprayModel spray in _sprays) {
      total += double.tryParse(spray.dose) ?? 0;
    }

    return total;
  }

  double _totalWater() {
    double total = 0;

    for (final SprayModel spray in _sprays) {
      total +=
          double.tryParse(spray.waterQuantity) ?? 0;
    }

    return total;
  }

  void _openPreview() {
    final String title =
        'Monthly Spray Report - '
        '${_monthName(_selectedMonth.month)} '
        '${_selectedMonth.year}';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReportPreviewScreen(
          title: title,
          sprays: _sprays,
        ),
      ),
    );
  }

  Widget _summaryCard(
      String title,
      String value,
      IconData icon,
      ) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Icon(
                icon,
                size: 30,
                color: Colors.green,
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoItem(
      IconData icon,
      String title,
      String value,
      ) {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: Colors.green,
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sprayCard(SprayModel spray) {
    final String farmName =
        spray.farmName ?? 'Not specified';

    final String plotName =
        spray.plotName ?? 'Not specified';

    final String notes =
        spray.notes ?? '';

    return Card(
      margin: const EdgeInsets.only(
        bottom: 10,
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius:
                    BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.water_drop,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    spray.medicineName,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(height: 24),

            Row(
              children: [
                Expanded(
                  child: _infoItem(
                    Icons.calendar_today,
                    'Date',
                    _formatDate(
                      spray.sprayDate,
                    ),
                  ),
                ),
                Expanded(
                  child: _infoItem(
                    Icons.today,
                    'Day',
                    spray.day,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _infoItem(
                    Icons.science,
                    'Dose',
                    spray.dose,
                  ),
                ),
                Expanded(
                  child: _infoItem(
                    Icons.water,
                    'Water',
                    spray.waterQuantity,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            _infoItem(
              Icons.agriculture,
              'Farm',
              farmName,
            ),

            const SizedBox(height: 12),

            _infoItem(
              Icons.grid_view,
              'Plot',
              plotName,
            ),

            if (notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              _infoItem(
                Icons.notes,
                'Notes',
                notes,
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String monthTitle =
        '${_monthName(_selectedMonth.month)} '
        '${_selectedMonth.year}';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Monthly Spray Report',
        ),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              child: Padding(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _previousMonth,
                      icon: const Icon(
                        Icons.chevron_left,
                      ),
                    ),

                    Expanded(
                      child: Center(
                        child: Text(
                          monthTitle,
                          style:
                          const TextStyle(
                            fontSize: 18,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    IconButton(
                      onPressed: _nextMonth,
                      icon: const Icon(
                        Icons.chevron_right,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Padding(
            padding:
            const EdgeInsets.symmetric(
              horizontal: 12,
            ),
            child: Row(
              children: [
                _summaryCard(
                  'Total Sprays',
                  _sprays.length.toString(),
                  Icons.water_drop,
                ),
                _summaryCard(
                  'Total Dose',
                  _totalDose().toString(),
                  Icons.science,
                ),
                _summaryCard(
                  'Total Water',
                  _totalWater().toString(),
                  Icons.water,
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: _sprays.isEmpty
                ? const Center(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bar_chart,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No spray records',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'No sprays found for this month.',
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding:
              const EdgeInsets.all(12),
              itemCount: _sprays.length,
              itemBuilder:
                  (
                  BuildContext context,
                  int index,
                  ) {
                return _sprayCard(
                  _sprays[index],
                );
              },
            ),
          ),
        ],
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _openPreview,
              icon: const Icon(
                Icons.preview,
              ),
              label: const Text(
                'Preview Report',
              ),
            ),
          ),
        ),
      ),
    );
  }
}