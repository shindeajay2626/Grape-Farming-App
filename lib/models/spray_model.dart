import 'dart:convert';

class SprayMedicine {
  final int medicineId;
  final String medicineName;
  final String dose;

  const SprayMedicine({
    required this.medicineId,
    required this.medicineName,
    required this.dose,
  });

  SprayMedicine copyWith({
    int? medicineId,
    String? medicineName,
    String? dose,
  }) {
    return SprayMedicine(
      medicineId: medicineId ?? this.medicineId,
      medicineName: medicineName ?? this.medicineName,
      dose: dose ?? this.dose,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'medicine_id': medicineId,
      'medicine_name': medicineName,
      'dose': dose,
    };
  }

  factory SprayMedicine.fromMap(
      Map<String, dynamic> map,
      ) {
    return SprayMedicine(
      medicineId: map['medicine_id'] as int? ?? 0,
      medicineName: map['medicine_name']?.toString() ?? '',
      dose: map['dose']?.toString() ?? '',
    );
  }
}

class SprayModel {
  final int? id;

  /// One spray can contain multiple medicines.
  final List<SprayMedicine> medicines;

  final DateTime sprayDate;
  final String day;
  final String waterQuantity;
  final String? farmName;
  final String? plotName;
  final String? notes;

  const SprayModel({
    this.id,
    required this.medicines,
    required this.sprayDate,
    required this.day,
    required this.waterQuantity,
    this.farmName,
    this.plotName,
    this.notes,
  });

  // =========================================================
  // MEDICINE COMPATIBILITY
  // =========================================================

  /// First medicine ID.
  ///
  /// Kept for compatibility with existing code.
  int get medicineId {
    if (medicines.isEmpty) {
      return 0;
    }

    return medicines.first.medicineId;
  }

  /// ALL medicine names.
  ///
  /// Example:
  /// M-45, S-78, P.D.H
  String get medicineName {
    if (medicines.isEmpty) {
      return '';
    }

    return medicines
        .map(
          (SprayMedicine medicine) =>
          medicine.medicineName.trim(),
    )
        .where(
          (String name) => name.isNotEmpty,
    )
        .join(', ');
  }

  /// First medicine dose.
  ///
  /// Kept for compatibility with existing code.
  String get dose {
    if (medicines.isEmpty) {
      return '';
    }

    return medicines.first.dose;
  }

  /// List of all medicine names.
  List<String> get medicineNames {
    return medicines
        .map(
          (SprayMedicine medicine) =>
          medicine.medicineName.trim(),
    )
        .where(
          (String name) => name.isNotEmpty,
    )
        .toList();
  }

  /// All medicine names as text.
  ///
  /// Example:
  /// M-45, S-78, P.D.H
  String get medicineNamesText {
    return medicineNames.join(', ');
  }

  /// All medicines with their doses.
  ///
  /// Example:
  /// M-45 (2 g), S-78 (1 ml), P.D.H (3 ml)
  String get medicinesWithDoseText {
    return medicines
        .where(
          (SprayMedicine medicine) =>
      medicine.medicineName.trim().isNotEmpty,
    )
        .map(
          (SprayMedicine medicine) {
        final String name =
        medicine.medicineName.trim();

        final String doseText =
        medicine.dose.trim();

        if (doseText.isEmpty) {
          return name;
        }

        return '$name ($doseText)';
      },
    )
        .join(', ');
  }

  // =========================================================
  // COPY WITH
  // =========================================================

  SprayModel copyWith({
    int? id,
    List<SprayMedicine>? medicines,
    DateTime? sprayDate,
    String? day,
    String? waterQuantity,
    String? farmName,
    String? plotName,
    String? notes,
  }) {
    return SprayModel(
      id: id ?? this.id,
      medicines: medicines ?? this.medicines,
      sprayDate: sprayDate ?? this.sprayDate,
      day: day ?? this.day,
      waterQuantity: waterQuantity ?? this.waterQuantity,
      farmName: farmName ?? this.farmName,
      plotName: plotName ?? this.plotName,
      notes: notes ?? this.notes,
    );
  }

  // =========================================================
  // TO MAP
  // =========================================================

  Map<String, dynamic> toMap() {
    final List<Map<String, dynamic>> medicineMaps =
    medicines
        .map(
          (SprayMedicine medicine) =>
          medicine.toMap(),
    )
        .toList();

    return {
      'id': id,

      // Old columns kept for compatibility.
      'medicine_id': medicineId,

      // IMPORTANT:
      // This now contains ALL medicine names.
      'medicine_name': medicineName,

      // Old dose column kept for compatibility.
      'dose': dose,

      // Complete multi-medicine data.
      'medicines_json': jsonEncode(
        medicineMaps,
      ),

      'spray_date':
      sprayDate.toIso8601String(),

      'day': day,

      'water_quantity':
      waterQuantity,

      'farm_name':
      farmName,

      'plot_name':
      plotName,

      'notes':
      notes,
    };
  }

  // =========================================================
  // FROM MAP
  // =========================================================

  factory SprayModel.fromMap(
      Map<String, dynamic> map,
      ) {
    List<SprayMedicine> medicines =
    <SprayMedicine>[];

    // -------------------------------------------------------
    // NEW MULTI-MEDICINE FORMAT
    // -------------------------------------------------------

    final String medicinesJson =
        map['medicines_json']?.toString() ?? '';

    if (medicinesJson.trim().isNotEmpty) {
      try {
        final dynamic decoded =
        jsonDecode(medicinesJson);

        if (decoded is List) {
          medicines = decoded
              .whereType<Map>()
              .map(
                (Map item) =>
                SprayMedicine.fromMap(
                  Map<String, dynamic>.from(
                    item,
                  ),
                ),
          )
              .toList();
        }
      } catch (_) {
        medicines =
        <SprayMedicine>[];
      }
    }

    // -------------------------------------------------------
    // OLD SINGLE-MEDICINE FORMAT
    // -------------------------------------------------------

    if (medicines.isEmpty) {
      final int oldMedicineId =
          map['medicine_id'] as int? ?? 0;

      final String oldMedicineName =
          map['medicine_name']?.toString() ?? '';

      final String oldDose =
          map['dose']?.toString() ?? '';

      if (oldMedicineName.isNotEmpty ||
          oldMedicineId != 0) {
        medicines = [
          SprayMedicine(
            medicineId:
            oldMedicineId,
            medicineName:
            oldMedicineName,
            dose:
            oldDose,
          ),
        ];
      }
    }

    return SprayModel(
      id: map['id'] as int?,

      medicines:
      medicines,

      sprayDate:
      DateTime.tryParse(
        map['spray_date']
            ?.toString() ??
            '',
      ) ??
          DateTime.now(),

      day:
      map['day']?.toString() ??
          '',

      waterQuantity:
      map['water_quantity']
          ?.toString() ??
          '',

      farmName:
      map['farm_name']?.toString(),

      plotName:
      map['plot_name']?.toString(),

      notes:
      map['notes']?.toString(),
    );
  }
}