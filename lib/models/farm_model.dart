class FarmModel {
  final int? id;
  final String name;
  final String? location;
  final double area;
  final String? notes;
  final DateTime createdAt;

  FarmModel({
    this.id,
    required this.name,
    this.location,
    required this.area,
    this.notes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  FarmModel copyWith({
    int? id,
    String? name,
    String? location,
    double? area,
    String? notes,
    DateTime? createdAt,
  }) {
    return FarmModel(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      area: area ?? this.area,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'area': area,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory FarmModel.fromMap(
      Map<String, dynamic> map,
      ) {
    return FarmModel(
      id: map['id'] as int?,
      name: map['name']?.toString() ?? '',
      location: map['location']?.toString(),
      area: _parseArea(map['area']),
      notes: map['notes']?.toString(),
      createdAt: _parseCreatedAt(
        map['created_at'],
      ),
    );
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

  static DateTime _parseCreatedAt(dynamic value) {
    if (value == null) {
      return DateTime.now();
    }

    final DateTime? parsed =
    DateTime.tryParse(
      value.toString(),
    );

    return parsed ?? DateTime.now();
  }
}