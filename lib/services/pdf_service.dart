import 'dart:typed_data';

import '../core/utils/pdf_utils.dart';
import '../models/spray_model.dart';

class PdfService {
  PdfService._();

  static final PdfService instance =
  PdfService._();

  Future<Uint8List> generateSprayReport({
    required String title,
    required List<SprayModel> sprays,
  }) {
    return PdfUtils.generateSprayReport(
      title: title,
      sprays: sprays,
    );
  }
}