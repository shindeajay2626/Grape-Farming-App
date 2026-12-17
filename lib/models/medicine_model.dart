class MedicineModel {
  final int? id;
  final String? firebaseId;
  final String name;
  final String? company;
  final String? type;
  final String? defaultDose;
  final String? unit;
  final String? notes;

  const MedicineModel({
    this.id,
    this.firebaseId,
    required this.name,
    this.company,
    this.type,
    this.defaultDose,
    this.unit,
    this.notes,
  });

  MedicineModel copyWith({
    int? id,
    String? firebaseId,
    String? name,
    String? company,
    String? type,
    String? defaultDose,
    String? unit,
    String? notes,
  }) {
    return MedicineModel(
      id: id ?? this.id,
      firebaseId: firebaseId ?? this.firebaseId,
      name: name ?? this.name,
      company: company ?? this.company,
      type: type ?? this.type,
      defaultDose: defaultDose ?? this.defaultDose,
      unit: unit ?? this.unit,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'company': company,
      'type': type,
      'default_dose': defaultDose,
      'unit': unit,
      'notes': notes,
    };
  }

  factory MedicineModel.fromMap(
      Map<String, dynamic> map,
      ) {
    return MedicineModel(
      id: map['id'] as int?,
      firebaseId: map['firebaseId']?.toString(),
      name: map['name']?.toString() ?? '',
      company: map['company']?.toString(),
      type: map['type']?.toString(),
      defaultDose: map['default_dose']?.toString(),
      unit: map['unit']?.toString(),
      notes: map['notes']?.toString(),
    );
  }
}