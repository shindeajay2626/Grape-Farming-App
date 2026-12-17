import 'package:flutter/material.dart';

import '../../models/reminder_model.dart';
import '../../repositories/reminder_repository.dart';
import 'add_reminder_screen.dart';
import 'reminder_details_screen.dart';

class ReminderListScreen extends StatefulWidget {
  const ReminderListScreen({super.key});

  @override
  State<ReminderListScreen> createState() =>
      _ReminderListScreenState();
}

class _ReminderListScreenState
    extends State<ReminderListScreen> {
  final ReminderRepository _repository =
      ReminderRepository.instance;

  List<ReminderModel> _reminders = [];

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  void _loadReminders() {
    final List<ReminderModel> reminders =
    List<ReminderModel>.from(
      _repository.getAll(),
    );

    reminders.sort(
          (ReminderModel a, ReminderModel b) {
        return a.reminderDate.compareTo(
          b.reminderDate,
        );
      },
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _reminders = reminders;
    });
  }

  String _formatDate(DateTime date) {
    final String day =
    date.day.toString().padLeft(2, '0');

    final String month =
    date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Future<void> _openAddReminder() async {
    final bool? result =
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
        const AddReminderScreen(),
      ),
    );

    if (result == true) {
      _loadReminders();
    }
  }

  Future<void> _openDetails(
      ReminderModel reminder,
      ) async {
    final bool? result =
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ReminderDetailsScreen(
              reminder: reminder,
            ),
      ),
    );

    if (result == true) {
      _loadReminders();
    }
  }

  Widget _reminderCard(
      ReminderModel reminder,
      ) {
    final bool completed =
        reminder.isCompleted;

    return Card(
      margin: const EdgeInsets.only(
        bottom: 10,
      ),
      child: ListTile(
        onTap: () => _openDetails(reminder),
        leading: CircleAvatar(
          backgroundColor: completed
              ? Colors.grey.shade200
              : Colors.green.shade100,
          child: Icon(
            completed
                ? Icons.check
                : Icons.notifications_active,
            color: completed
                ? Colors.grey
                : Colors.green,
          ),
        ),
        title: Text(
          reminder.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: completed
                ? TextDecoration.lineThrough
                : null,
          ),
        ),
        subtitle: Text(
          '${_formatDate(reminder.reminderDate)} • '
              '${TimeOfDay.fromDateTime(reminder.reminderDate).format(context)}',
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: Colors.grey.shade600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Reminders',
        ),
      ),
      body: _reminders.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_none,
              size: 70,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text(
              'No reminders',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Add your next spray reminder.',
            ),
          ],
        ),
      )
          : ListView.builder(
        padding:
        const EdgeInsets.all(12),
        itemCount: _reminders.length,
        itemBuilder:
            (
            BuildContext context,
            int index,
            ) {
          return _reminderCard(
            _reminders[index],
          );
        },
      ),
      floatingActionButton:
      FloatingActionButton.extended(
        onPressed: _openAddReminder,
        icon: const Icon(
          Icons.add_alert,
        ),
        label: const Text(
          'Add Reminder',
        ),
      ),
    );
  }
}