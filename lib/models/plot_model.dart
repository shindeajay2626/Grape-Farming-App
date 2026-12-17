class PlotModel {
  final int? id;
  final int farmId;
  final String name;
  final double area;
  final String? notes;

  const PlotModel({
    this.id,
    required this.farmId,
    required this.name,
    required this.area,
    this.notes,
  });

  PlotModel copyWith({
    int? id,
    int? farmId,
    String? name,
    double? area,
    String? notes,
  }) {
    return PlotModel(
      id: id ?? this.id,
      farmId: farmId ?? this.farmId,
      name: name ?? this.name,
      area: area ?? this.area,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'farm_id': farmId,
      'name': name,
      'area': area,
      'notes': notes,
    };
  }

  factory PlotModel.fromMap(
      Map<String, dynamic> map,
      ) {
    return PlotModel(
      id: map['id'] as int?,
      farmId: _parseInt(map['farm_id']),
      name: map['name']?.toString() ?? '',
      area: _parseArea(map['area']),
      notes: map['notes']?.toString(),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value.toString(),
    ) ??
        0;
  }

  static double _parseArea(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
      value.toString(),
    ) ??
        0;
  }
}