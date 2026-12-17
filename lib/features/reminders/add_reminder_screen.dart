import 'package:flutter/material.dart';

import '../../models/reminder_model.dart';
import '../../repositories/reminder_repository.dart';
import '../../services/notification_service.dart';

class AddReminderScreen extends StatefulWidget {
  const AddReminderScreen({super.key});

  @override
  State<AddReminderScreen> createState() =>
      _AddReminderScreenState();
}

class _AddReminderScreenState
    extends State<AddReminderScreen> {
  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  final ReminderRepository _repository =
      ReminderRepository.instance;

  final TextEditingController _titleController =
  TextEditingController();

  final TextEditingController _descriptionController =
  TextEditingController();

  DateTime _reminderDate = DateTime.now().add(
    const Duration(days: 1),
  );

  TimeOfDay _reminderTime = const TimeOfDay(
    hour: 9,
    minute: 0,
  );

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? selected = await showDatePicker(
      context: context,
      initialDate: _reminderDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (selected == null) {
      return;
    }

    setState(() {
      _reminderDate = DateTime(
        selected.year,
        selected.month,
        selected.day,
        _reminderTime.hour,
        _reminderTime.minute,
      );
    });
  }

  Future<void> _selectTime() async {
    final TimeOfDay? selected = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );

    if (selected == null) {
      return;
    }

    setState(() {
      _reminderTime = selected;

      _reminderDate = DateTime(
        _reminderDate.year,
        _reminderDate.month,
        _reminderDate.day,
        selected.hour,
        selected.minute,
      );
    });
  }

  String _formatDate(DateTime date) {
    final String day =
    date.day.toString().padLeft(2, '0');

    final String month =
    date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Future<void> _saveReminder() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_reminderDate.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select a future date and time',
          ),
        ),
      );
      return;
    }

    final ReminderModel reminder = ReminderModel(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      reminderDate: _reminderDate,
    );

    // ReminderRepository.add() returns Future<int>.
    final int id = await _repository.add(reminder);

    await NotificationService.instance.scheduleReminder(
      id: id,
      title: reminder.title,
      body: reminder.description.isEmpty
          ? 'Spray reminder'
          : reminder.description,
      dateTime: reminder.reminderDate,
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Reminder added successfully',
        ),
      ),
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Reminder',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: 'Reminder Title',
                    hintText: 'Example: Next spray',
                    prefixIcon: const Icon(
                      Icons.notifications,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                  ),
                  validator: (String? value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Please enter reminder title';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    hintText: 'Enter reminder details',
                    prefixIcon: const Icon(
                      Icons.notes,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.calendar_month,
                      color: Colors.green,
                    ),
                    title: const Text(
                      'Reminder Date',
                    ),
                    subtitle: Text(
                      _formatDate(
                        _reminderDate,
                      ),
                    ),
                    trailing: IconButton(
                      onPressed: _selectDate,
                      icon: const Icon(
                        Icons.edit_calendar,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.access_time,
                      color: Colors.green,
                    ),
                    title: const Text(
                      'Reminder Time',
                    ),
                    subtitle: Text(
                      _reminderTime.format(context),
                    ),
                    trailing: IconButton(
                      onPressed: _selectTime,
                      icon: const Icon(
                        Icons.schedule,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _saveReminder,
                    icon: const Icon(
                      Icons.notifications_active,
                    ),
                    label: const Text(
                      'Save Reminder',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}