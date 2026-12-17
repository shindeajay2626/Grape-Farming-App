import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';

class FarmSummaryCard extends StatelessWidget {
  final int farmCount;
  final int plotCount;

  const FarmSummaryCard({
    super.key,
    required this.farmCount,
    required this.plotCount,
  });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localization =
    AppLocalizations.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.agriculture,
                  color: Colors.green,
                  size: 28,
                ),
                const SizedBox(width: 10),
                Text(
                  localization.farmSummary,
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
                  child: _SummaryItem(
                    icon: Icons.agriculture,
                    title: localization.farms,
                    value: farmCount.toString(),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _SummaryItem(
                    icon: Icons.grid_view,
                    title: localization.plots,
                    value: plotCount.toString(),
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

class _SummaryItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _SummaryItem({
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