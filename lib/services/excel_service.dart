import 'dart:typed_data';

import '../core/utils/excel_utils.dart';
import '../models/spray_model.dart';

class ExcelService {
  ExcelService._();

  static final ExcelService instance =
  ExcelService._();

  Uint8List generateSprayReport({
    required String title,
    required List<SprayModel> sprays,
  }) {
    return ExcelUtils.generateSprayReport(
      title: title,
      sprays: sprays,
    );
  }
}