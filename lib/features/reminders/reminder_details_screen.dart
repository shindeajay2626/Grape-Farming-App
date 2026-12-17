import 'package:flutter/material.dart';

import '../../models/reminder_model.dart';
import '../../repositories/reminder_repository.dart';
import '../../services/notification_service.dart';
import 'edit_reminder_screen.dart';

class ReminderDetailsScreen extends StatefulWidget {
  final ReminderModel reminder;

  const ReminderDetailsScreen({
    super.key,
    required this.reminder,
  });

  @override
  State<ReminderDetailsScreen> createState() =>
      _ReminderDetailsScreenState();
}

class _ReminderDetailsScreenState
    extends State<ReminderDetailsScreen> {
  final ReminderRepository _repository =
      ReminderRepository.instance;

  late ReminderModel _reminder;

  @override
  void initState() {
    super.initState();
    _reminder = widget.reminder;
  }

  String _formatDate(DateTime date) {
    final String day =
    date.day.toString().padLeft(2, '0');

    final String month =
    date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Future<void> _editReminder() async {
    final bool? result =
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditReminderScreen(
          reminder: _reminder,
        ),
      ),
    );

    if (result != true) {
      return;
    }

    if (_reminder.id == null) {
      return;
    }

    final ReminderModel? updatedReminder =
    _repository.getById(
      _reminder.id!,
    );

    if (updatedReminder == null) {
      return;
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _reminder = updatedReminder;
    });
  }

  Future<void> _completeReminder() async {
    if (_reminder.id == null) {
      return;
    }

    _repository.markCompleted(
      _reminder.id!,
    );

    await NotificationService.instance
        .cancelReminder(
      _reminder.id!,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _reminder = _reminder.copyWith(
        isCompleted: true,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Reminder completed',
        ),
      ),
    );
  }

  Future<void> _deleteReminder() async {
    if (_reminder.id == null) {
      return;
    }

    final bool? confirmed =
    await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Delete Reminder',
          ),
          content: const Text(
            'Are you sure you want to delete this reminder?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                'Cancel',
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child: const Text(
                'Delete',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    await NotificationService.instance
        .cancelReminder(
      _reminder.id!,
    );

    await _repository.delete(
      _reminder.id!,
    );

    if (!mounted) {
      return;
    }

    Navigator.pop(
      context,
      true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final String time =
    TimeOfDay.fromDateTime(
      _reminder.reminderDate,
    ).format(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Reminder Details',
        ),
        actions: [
          IconButton(
            onPressed: _editReminder,
            tooltip: 'Edit Reminder',
            icon: const Icon(
              Icons.edit,
            ),
          ),
          IconButton(
            onPressed: _deleteReminder,
            tooltip: 'Delete Reminder',
            icon: const Icon(
              Icons.delete_outline,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor:
                      _reminder.isCompleted
                          ? Colors.grey.shade200
                          : Colors.green.shade100,
                      child: Icon(
                        _reminder.isCompleted
                            ? Icons.check
                            : Icons.notifications_active,
                        size: 36,
                        color: _reminder.isCompleted
                            ? Colors.grey
                            : Colors.green,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      _reminder.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    if (_reminder
                        .description.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        _reminder.description,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.calendar_month,
                      color: Colors.green,
                    ),
                    title: const Text(
                      'Date',
                    ),
                    subtitle: Text(
                      _formatDate(
                        _reminder.reminderDate,
                      ),
                    ),
                  ),

                  const Divider(height: 1),

                  ListTile(
                    leading: const Icon(
                      Icons.access_time,
                      color: Colors.green,
                    ),
                    title: const Text(
                      'Time',
                    ),
                    subtitle: Text(time),
                  ),

                  const Divider(height: 1),

                  ListTile(
                    leading: Icon(
                      _reminder.isCompleted
                          ? Icons.check_circle
                          : Icons.notifications_active,
                      color: _reminder.isCompleted
                          ? Colors.green
                          : Colors.orange,
                    ),
                    title: const Text(
                      'Status',
                    ),
                    subtitle: Text(
                      _reminder.isCompleted
                          ? 'Completed'
                          : 'Pending',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            if (!_reminder.isCompleted)
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _completeReminder,
                  icon: const Icon(
                    Icons.check,
                  ),
                  label: const Text(
                    'Mark as Completed',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}