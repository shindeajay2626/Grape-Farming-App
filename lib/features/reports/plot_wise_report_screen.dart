import 'package:flutter/material.dart';

import '../../models/spray_model.dart';
import '../../repositories/spray_repository.dart';
import 'report_preview_screen.dart';

class PlotWiseReportScreen extends StatefulWidget {
  const PlotWiseReportScreen({super.key});

  @override
  State<PlotWiseReportScreen> createState() =>
      _PlotWiseReportScreenState();
}

class _PlotWiseReportScreenState
    extends State<PlotWiseReportScreen> {
  final SprayRepository _repository =
      SprayRepository.instance;

  List<SprayModel> _sprays = [];

  @override
  void initState() {
    super.initState();
    _loadSprays();
  }

  void _loadSprays() {
    setState(() {
      _sprays = _repository.getAll();
    });
  }

  Map<String, List<SprayModel>> _groupByPlot() {
    final Map<String, List<SprayModel>> grouped = {};

    for (final SprayModel spray in _sprays) {
      final String plotName =
          spray.plotName ?? 'Not specified';

      grouped.putIfAbsent(
        plotName,
            () => [],
      );

      grouped[plotName]!.add(spray);
    }

    return grouped;
  }

  double _totalWater(
      List<SprayModel> sprays,
      ) {
    double total = 0;

    for (final SprayModel spray in sprays) {
      total +=
          double.tryParse(spray.waterQuantity) ?? 0;
    }

    return total;
  }

  double _totalDose(
      List<SprayModel> sprays,
      ) {
    double total = 0;

    for (final SprayModel spray in sprays) {
      total += double.tryParse(spray.dose) ?? 0;
    }

    return total;
  }

  void _openPreview(
      String plotName,
      List<SprayModel> sprays,
      ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReportPreviewScreen(
          title:
          'Plot-wise Spray Report - $plotName',
          sprays: sprays,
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
                color: Colors.green,
                size: 30,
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _plotCard(
      String plotName,
      List<SprayModel> sprays,
      ) {
    final double totalDose =
    _totalDose(sprays);

    final double totalWater =
    _totalWater(sprays);

    final Set<String> medicines = sprays
        .map(
          (SprayModel spray) =>
      spray.medicineName,
    )
        .toSet();

    final String farmName =
    sprays.isNotEmpty
        ? sprays.first.farmName ??
        'Not specified'
        : 'Not specified';

    return Card(
      margin: const EdgeInsets.only(
        bottom: 12,
      ),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor:
          Colors.green.shade100,
          child: const Icon(
            Icons.grid_view,
            color: Colors.green,
          ),
        ),
        title: Text(
          plotName,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          'Farm: $farmName',
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              16,
              0,
              16,
              16,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    _summaryCard(
                      'Sprays',
                      sprays.length.toString(),
                      Icons.water_drop,
                    ),
                    _summaryCard(
                      'Medicines',
                      medicines.length.toString(),
                      Icons.medication,
                    ),
                    _summaryCard(
                      'Water',
                      totalWater.toString(),
                      Icons.water,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    _summaryCard(
                      'Total Dose',
                      totalDose.toString(),
                      Icons.science,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _openPreview(
                        plotName,
                        sprays,
                      );
                    },
                    icon: const Icon(
                      Icons.preview,
                    ),
                    label: const Text(
                      'Preview Plot Report',
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                ...sprays.map(
                      (SprayModel spray) {
                    final String date =
                        '${spray.sprayDate.day.toString().padLeft(2, '0')}/'
                        '${spray.sprayDate.month.toString().padLeft(2, '0')}/'
                        '${spray.sprayDate.year}';

                    return ListTile(
                      contentPadding:
                      EdgeInsets.zero,
                      leading: const Icon(
                        Icons.medication,
                        color: Colors.green,
                      ),
                      title: Text(
                        spray.medicineName,
                        style:
                        const TextStyle(
                          fontWeight:
                          FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '$date • ${spray.day}',
                      ),
                      trailing: Text(
                        spray.waterQuantity,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, List<SprayModel>> grouped =
    _groupByPlot();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Plot-wise Report',
        ),
      ),
      body: _sprays.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            Icon(
              Icons.grid_view,
              size: 70,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text(
              'No plot records found',
              style: TextStyle(
                fontSize: 18,
                fontWeight:
                FontWeight.bold,
              ),
            ),
          ],
        ),
      )
          : ListView(
        padding:
        const EdgeInsets.all(12),
        children: [
          ...grouped.entries.map(
                (
                MapEntry<String,
                    List<SprayModel>>
                entry,
                ) {
              return _plotCard(
                entry.key,
                entry.value,
              );
            },
          ),
        ],
      ),
    );
  }
}