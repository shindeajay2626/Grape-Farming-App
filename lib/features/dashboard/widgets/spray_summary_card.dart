import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';

class SpraySummaryCard extends StatelessWidget {
  final int totalSprays;
  final int monthlySprays;

  const SpraySummaryCard({
    super.key,
    required this.totalSprays,
    required this.monthlySprays,
  });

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
                  Icons.water_drop,
                  color: Colors.green,
                  size: 28,
                ),
                const SizedBox(width: 10),
                Text(
                  localization.spraySummary,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _SprayItem(
                    icon: Icons.water_drop,
                    title: localization.totalSprays,
                    value: totalSprays.toString(),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _SprayItem(
                    icon: Icons.calendar_month,
                    title: localization.thisMonth,
                    value: monthlySprays.toString(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SprayItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _SprayItem({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.green,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(title),
              ],
            ),
          ),
        ],
      ),
    );
  }
}