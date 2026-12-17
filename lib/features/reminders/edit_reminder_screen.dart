import 'package:flutter/material.dart';

import '../../models/reminder_model.dart';
import '../../repositories/reminder_repository.dart';
import '../../services/notification_service.dart';

class EditReminderScreen extends StatefulWidget {
  final ReminderModel reminder;

  const EditReminderScreen({
    super.key,
    required this.reminder,
  });

  @override
  State<EditReminderScreen> createState() =>
      _EditReminderScreenState();
}

class _EditReminderScreenState
    extends State<EditReminderScreen> {
  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  final ReminderRepository _repository =
      ReminderRepository.instance;

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  late DateTime _reminderDate;
  late TimeOfDay _reminderTime;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(
      text: widget.reminder.title,
    );

    _descriptionController =
        TextEditingController(
          text: widget.reminder.description,
        );

    _reminderDate =
        widget.reminder.reminderDate;

    _reminderTime = TimeOfDay.fromDateTime(
      widget.reminder.reminderDate,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  String _formatDate(DateTime date) {
    final String day =
    date.day.toString().padLeft(2, '0');

    final String month =
    date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Future<void> _selectDate() async {
    final DateTime? selected =
    await showDatePicker(
      context: context,
      initialDate: _reminderDate.isBefore(
          DateTime.now())
          ? DateTime.now()
          : _reminderDate,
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
    final TimeOfDay? selected =
    await showTimePicker(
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

  Future<void> _updateReminder() async {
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

    if (widget.reminder.id == null) {
      return;
    }

    final ReminderModel updatedReminder =
    ReminderModel(
      id: widget.reminder.id,
      title: _titleController.text.trim(),
      description:
      _descriptionController.text.trim(),
      reminderDate: _reminderDate,
      isCompleted: false,
    );

    await _repository.update(
      updatedReminder,
    );

    await NotificationService.instance
        .cancelReminder(
      widget.reminder.id!,
    );

    await NotificationService.instance
        .scheduleReminder(
      id: widget.reminder.id!,
      title: updatedReminder.title,
      body: updatedReminder.description.isEmpty
          ? 'Spray reminder'
          : updatedReminder.description,
      dateTime: updatedReminder.reminderDate,
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Reminder updated successfully',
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
          'Edit Reminder',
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
                  controller:
                  _descriptionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    hintText:
                    'Enter reminder details',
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
                      _reminderTime.format(
                        context,
                      ),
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
                    onPressed: _updateReminder,
                    icon: const Icon(
                      Icons.update,
                    ),
                    label: const Text(
                      'Update Reminder',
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