import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/spray_model.dart';

class PdfUtils {
  PdfUtils._();

  static Future<Uint8List> generateSprayReport({
    required String title,
    required List<SprayModel> sprays,
  }) async {
    final pw.Document document = pw.Document();

    double totalDose = 0;
    double totalWater = 0;

    for (final SprayModel spray in sprays) {
      totalDose += double.tryParse(spray.dose) ?? 0;
      totalWater +=
          double.tryParse(spray.waterQuantity) ?? 0;
    }

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context context) {
          return [
            pw.Text(
              title,
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(height: 8),

            pw.Text(
              'Generated: ${_formatDate(DateTime.now())}',
              style: const pw.TextStyle(
                fontSize: 10,
              ),
            ),

            pw.SizedBox(height: 20),

            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(
                  color: PdfColors.grey400,
                ),
                borderRadius:
                pw.BorderRadius.circular(6),
              ),
              child: pw.Row(
                mainAxisAlignment:
                pw.MainAxisAlignment.spaceAround,
                children: [
                  _summaryItem(
                    'Total Sprays',
                    sprays.length.toString(),
                  ),
                  _summaryItem(
                    'Total Dose',
                    _formatNumber(totalDose),
                  ),
                  _summaryItem(
                    'Total Water',
                    _formatNumber(totalWater),
                  ),
                ],
              ),
            ),

            pw.SizedBox(height: 20),

            if (sprays.isEmpty)
              pw.Center(
                child: pw.Text(
                  'No spray records found.',
                ),
              )
            else
              pw.TableHelper.fromTextArray(
                headers: const [
                  'Date',
                  'Day',
                  'Medicine',
                  'Dose',
                  'Water',
                  'Farm',
                  'Plot',
                ],
                data: sprays.map(
                      (SprayModel spray) {
                    return [
                      _formatDate(
                        spray.sprayDate,
                      ),
                      spray.day,
                      spray.medicineName,
                      spray.dose,
                      spray.waterQuantity,
                      spray.farmName ?? '',
                      spray.plotName ?? '',
                    ];
                  },
                ).toList(),
                headerStyle: pw.TextStyle(
                  fontWeight:
                  pw.FontWeight.bold,
                  fontSize: 9,
                ),
                headerDecoration:
                const pw.BoxDecoration(
                  color: PdfColors.grey300,
                ),
                cellStyle:
                const pw.TextStyle(
                  fontSize: 8,
                ),
                cellPadding:
                const pw.EdgeInsets.all(5),
                border:
                pw.TableBorder.all(
                  color: PdfColors.grey400,
                ),
              ),

            pw.SizedBox(height: 20),

            pw.Text(
              'Report Summary',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight:
                pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(height: 8),

            pw.Text(
              'Total Sprays: ${sprays.length}',
            ),

            pw.Text(
              'Total Dose: ${_formatNumber(totalDose)}',
            ),

            pw.Text(
              'Total Water: ${_formatNumber(totalWater)}',
            ),
          ];
        },
      ),
    );

    return document.save();
  }

  static pw.Widget _summaryItem(
      String title,
      String value,
      ) {
    return pw.Column(
      children: [
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight:
            pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          title,
          style: const pw.TextStyle(
            fontSize: 9,
          ),
        ),
      ],
    );
  }

  static String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }

    return value.toStringAsFixed(2);
  }

  static String _formatDate(DateTime date) {
    final String day =
    date.day.toString().padLeft(2, '0');

    final String month =
    date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }
}