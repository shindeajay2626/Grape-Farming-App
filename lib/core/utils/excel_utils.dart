import 'dart:typed_data';

import 'package:excel/excel.dart';

import '../../models/spray_model.dart';

class ExcelUtils {
  ExcelUtils._();

  static Uint8List generateSprayReport({
    required String title,
    required List<SprayModel> sprays,
  }) {
    final Excel excel = Excel.createExcel();

    final String defaultSheet =
        excel.getDefaultSheet() ?? 'Sheet1';

    final Sheet sheet = excel[defaultSheet];

    double totalDose = 0;
    double totalWater = 0;

    for (final SprayModel spray in sprays) {
      totalDose += double.tryParse(spray.dose) ?? 0;
      totalWater +=
          double.tryParse(spray.waterQuantity) ?? 0;
    }

    // Report title
    sheet.appendRow([
      TextCellValue(title),
    ]);

    // Generated date
    sheet.appendRow([
      TextCellValue(
        'Generated: ${_formatDate(DateTime.now())}',
      ),
    ]);

    sheet.appendRow([
      TextCellValue(''),
    ]);

    // Summary
    sheet.appendRow([
      TextCellValue('Report Summary'),
    ]);

    sheet.appendRow([
      TextCellValue('Total Sprays'),
      IntCellValue(sprays.length),
    ]);

    sheet.appendRow([
      TextCellValue('Total Dose'),
      TextCellValue(
        _numberValue(totalDose),
      ),
    ]);

    sheet.appendRow([
      TextCellValue('Total Water'),
      TextCellValue(
        _numberValue(totalWater),
      ),
    ]);

    sheet.appendRow([
      TextCellValue(''),
    ]);

    // Table header
    sheet.appendRow([
      TextCellValue('Date'),
      TextCellValue('Day'),
      TextCellValue('Medicine'),
      TextCellValue('Dose'),
      TextCellValue('Water'),
      TextCellValue('Farm'),
      TextCellValue('Plot'),
      TextCellValue('Notes'),
    ]);

    // Spray records
    for (final SprayModel spray in sprays) {
      sheet.appendRow([
        TextCellValue(
          _formatDate(spray.sprayDate),
        ),
        TextCellValue(spray.day),
        TextCellValue(spray.medicineName),
        TextCellValue(spray.dose),
        TextCellValue(spray.waterQuantity),
        TextCellValue(
          spray.farmName ?? '',
        ),
        TextCellValue(
          spray.plotName ?? '',
        ),
        TextCellValue(
          spray.notes ?? '',
        ),
      ]);
    }

    final List<int>? bytes = excel.encode();

    if (bytes == null) {
      return Uint8List(0);
    }

    return Uint8List.fromList(bytes);
  }

  static String _numberValue(double value) {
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