import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../models/reminder_model.dart';

class ReminderCard extends StatelessWidget {
  final List<ReminderModel> reminders;

  const ReminderCard({
    super.key,
    required this.reminders,
  });

  String _formatDate(DateTime date) {
    final String day =
    date.day.toString().padLeft(2, '0');

    final String month =
    date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localization =
    AppLocalizations.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.notifications_active,
                  color: Colors.green,
                  size: 28,
                ),

                const SizedBox(width: 10),

                Text(
                  localization.upcomingReminders,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            if (reminders.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.notifications_none,
                      color: Colors.grey,
                    ),

                    const SizedBox(width: 10),

                    Text(
                      localization.noUpcomingReminders,
                    ),
                  ],
                ),
              )
            else
              ...reminders.map(
                    (ReminderModel reminder) {
                  return Padding(
                    padding:
                    const EdgeInsets.only(
                      bottom: 10,
                    ),
                    child: ListTile(
                      contentPadding:
                      EdgeInsets.zero,

                      leading: CircleAvatar(
                        backgroundColor:
                        Colors.green.shade100,
                        child: const Icon(
                          Icons.notifications,
                          color: Colors.green,
                        ),
                      ),

                      title: Text(
                        reminder.title,
                        style: const TextStyle(
                          fontWeight:
                          FontWeight.w600,
                        ),
                      ),

                      subtitle: Text(
                        '${_formatDate(reminder.reminderDate)} • '
                            '${TimeOfDay.fromDateTime(
                          reminder.reminderDate,
                        ).format(context)}',
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}