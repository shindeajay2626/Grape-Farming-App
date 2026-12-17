class ReminderModel {
  final int? id;
  final String title;
  final String description;
  final DateTime reminderDate;
  final bool isCompleted;

  const ReminderModel({
    this.id,
    required this.title,
    required this.description,
    required this.reminderDate,
    this.isCompleted = false,
  });

  ReminderModel copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? reminderDate,
    bool? isCompleted,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      reminderDate:
      reminderDate ?? this.reminderDate,
      isCompleted:
      isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'reminder_date':
      reminderDate.toIso8601String(),
      'is_completed': isCompleted ? 1 : 0,
    };
  }

  factory ReminderModel.fromMap(
      Map<String, dynamic> map,
      ) {
    return ReminderModel(
      id: map['id'] as int?,
      title:
      map['title']?.toString() ?? '',
      description:
      map['description']?.toString() ?? '',
      reminderDate:
      DateTime.tryParse(
        map['reminder_date']
            ?.toString() ??
            '',
      ) ??
          DateTime.now(),
      isCompleted:
      (map['is_completed'] as int? ?? 0) == 1,
    );
  }
}