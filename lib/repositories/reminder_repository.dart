import '../models/reminder_model.dart';
import '../services/database_service.dart';

class ReminderRepository {
  ReminderRepository._();

  static final ReminderRepository instance =
  ReminderRepository._();

  final DatabaseService _databaseService =
      DatabaseService.instance;

  List<ReminderModel> _reminders = [];

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    _reminders =
    await _databaseService.getReminders();

    _initialized = true;
  }

  List<ReminderModel> getAll() {
    final List<ReminderModel> result =
    List<ReminderModel>.from(_reminders);

    result.sort(
          (ReminderModel a, ReminderModel b) =>
          a.reminderDate.compareTo(
            b.reminderDate,
          ),
    );

    return List.unmodifiable(result);
  }

  ReminderModel? getById(int id) {
    for (final ReminderModel reminder
    in _reminders) {
      if (reminder.id == id) {
        return reminder;
      }
    }

    return null;
  }

  Future<int> add(
      ReminderModel reminder,
      ) async {
    final int id =
    await _databaseService.insertReminder(
      reminder,
    );

    final ReminderModel newReminder =
    reminder.copyWith(id: id);

    _reminders.add(newReminder);

    return id;
  }

  Future<void> update(
      ReminderModel reminder,
      ) async {
    if (reminder.id == null) {
      return;
    }

    await _databaseService.updateReminder(
      reminder,
    );

    final int index =
    _reminders.indexWhere(
          (ReminderModel item) =>
      item.id == reminder.id,
    );

    if (index != -1) {
      _reminders[index] = reminder;
    }
  }

  Future<void> delete(int id) async {
    await _databaseService.deleteReminder(id);

    _reminders.removeWhere(
          (ReminderModel reminder) =>
      reminder.id == id,
    );
  }

  Future<void> markCompleted(int id) async {
    final ReminderModel? reminder =
    getById(id);

    if (reminder == null) {
      return;
    }

    final ReminderModel updated =
    reminder.copyWith(
      isCompleted: true,
    );

    await update(updated);
  }
}