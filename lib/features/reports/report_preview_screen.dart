import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/spray_model.dart';
import '../../services/excel_service.dart';
import '../../services/pdf_service.dart';

class ReportPreviewScreen extends StatefulWidget {
  final String title;
  final List<SprayModel> sprays;

  const ReportPreviewScreen({
    super.key,
    required this.title,
    required this.sprays,
  });

  @override
  State<ReportPreviewScreen> createState() =>
      _ReportPreviewScreenState();
}

class _ReportPreviewScreenState
    extends State<ReportPreviewScreen> {
  bool _isGenerating = false;

  String _formatDate(DateTime date) {
    final String day =
    date.day.toString().padLeft(2, '0');

    final String month =
    date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  double _totalDose() {
    double total = 0;

    for (final SprayModel spray in widget.sprays) {
      total += double.tryParse(spray.dose) ?? 0;
    }

    return total;
  }

  double _totalWater() {
    double total = 0;

    for (final SprayModel spray in widget.sprays) {
      total +=
          double.tryParse(spray.waterQuantity) ?? 0;
    }

    return total;
  }

  Future<void> _sharePdf() async {
    setState(() {
      _isGenerating = true;
    });

    try {
      final Uint8List bytes =
      await PdfService.instance.generateSprayReport(
        title: widget.title,
        sprays: widget.sprays,
      );

      final Directory directory =
      await getTemporaryDirectory();

      final String fileName =
          'grape_farming_report.pdf';

      final File file = File(
        '${directory.path}/$fileName',
      );

      await file.writeAsBytes(bytes);

      await SharePlus.instance.share(
        ShareParams(
          text: widget.title,
          files: [
            XFile(file.path),
          ],
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  Future<void> _shareExcel() async {
    setState(() {
      _isGenerating = true;
    });

    try {
      final Uint8List bytes =
      ExcelService.instance.generateSprayReport(
        title: widget.title,
        sprays: widget.sprays,
      );

      final Directory directory =
      await getTemporaryDirectory();

      final String fileName =
          'grape_farming_report.xlsx';

      final File file = File(
        '${directory.path}/$fileName',
      );

      await file.writeAsBytes(bytes);

      await SharePlus.instance.share(
        ShareParams(
          text: widget.title,
          files: [
            XFile(file.path),
          ],
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sprayCard(SprayModel spray) {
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
            Text(
              spray.medicineName,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'Date: ${_formatDate(spray.sprayDate)}',
            ),

            Text(
              'Day: ${spray.day}',
            ),

            Text(
              'Dose: ${spray.dose}',
            ),

            Text(
              'Water: ${spray.waterQuantity}',
            ),

            if ((spray.farmName ?? '').isNotEmpty)
              Text(
                'Farm: ${spray.farmName}',
              ),

            if ((spray.plotName ?? '').isNotEmpty)
              Text(
                'Plot: ${spray.plotName}',
              ),

            if ((spray.notes ?? '').isNotEmpty)
              Text(
                'Notes: ${spray.notes}',
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Report Preview',
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        _summaryCard(
                          'Total Sprays',
                          widget.sprays.length
                              .toString(),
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
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: widget.sprays.isEmpty
                ? const Center(
              child: Text(
                'No spray records found.',
              ),
            )
                : ListView.builder(
              padding:
              const EdgeInsets.all(12),
              itemCount:
              widget.sprays.length,
              itemBuilder:
                  (BuildContext context,
                  int index) {
                return _sprayCard(
                  widget.sprays[index],
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isGenerating
                      ? null
                      : _sharePdf,
                  icon: const Icon(
                    Icons.picture_as_pdf,
                  ),
                  label: const Text(
                    'PDF',
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isGenerating
                      ? null
                      : _shareExcel,
                  icon: const Icon(
                    Icons.table_chart,
                  ),
                  label: const Text(
                    'Excel',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}