import 'package:flutter/material.dart';

import '../../core/utils/date_utils.dart';
import '../../models/spray_model.dart';
import '../../repositories/spray_repository.dart';
import 'edit_spray_screen.dart';

class SprayDetailsScreen extends StatelessWidget {
  final SprayModel spray;

  const SprayDetailsScreen({
    super.key,
    required this.spray,
  });

  Widget _infoRow(
      String title,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 8,
      ),
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Future<void> _editSpray(
      BuildContext context,
      ) async {
    final bool? result =
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            EditSprayScreen(
              spray: spray,
            ),
      ),
    );

    if (result == true && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  void _deleteSpray(
      BuildContext context,
      ) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(
            'Delete Spray Record',
          ),
          content: Text(
            'Delete "${spray.medicineName}" spray record?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Cancel',
              ),
            ),
            TextButton(
              onPressed: () {
                if (spray.id != null) {
                  SprayRepository.instance.delete(
                    spray.id!,
                  );
                }

                Navigator.pop(dialogContext);

                Navigator.pop(
                  context,
                  true,
                );

                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Spray record deleted',
                    ),
                  ),
                );
              },
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: Colors.red,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Spray Details',
        ),
        actions: [
          IconButton(
            onPressed: () {
              _editSpray(context);
            },
            icon: const Icon(
              Icons.edit,
            ),
            tooltip: 'Edit',
          ),
          IconButton(
            onPressed: () {
              _deleteSpray(context);
            },
            icon: const Icon(
              Icons.delete,
            ),
            tooltip: 'Delete',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.water_drop,
                  size: 55,
                  color: Colors.green,
                ),

                const SizedBox(height: 16),

                Text(
                  spray.medicineName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                const Divider(
                  height: 30,
                ),

                _infoRow(
                  'Date',
                  AppDateUtils.formatDate(
                    spray.sprayDate,
                  ),
                ),

                _infoRow(
                  'Day',
                  spray.day,
                ),

                _infoRow(
                  'Dose',
                  spray.dose,
                ),

                _infoRow(
                  'Water',
                  spray.waterQuantity,
                ),

                if (spray.farmName?.isNotEmpty ??
                    false)
                  _infoRow(
                    'Farm',
                    spray.farmName!,
                  ),

                if (spray.plotName?.isNotEmpty ??
                    false)
                  _infoRow(
                    'Plot',
                    spray.plotName!,
                  ),

                if (spray.notes?.isNotEmpty ??
                    false)
                  _infoRow(
                    'Notes',
                    spray.notes!,
                  ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child:
                      ElevatedButton.icon(
                        onPressed: () {
                          _editSpray(
                            context,
                          );
                        },
                        icon: const Icon(
                          Icons.edit,
                        ),
                        label: const Text(
                          'Edit',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child:
                      ElevatedButton.icon(
                        onPressed: () {
                          _deleteSpray(
                            context,
                          );
                        },
                        icon: const Icon(
                          Icons.delete,
                        ),
                        label: const Text(
                          'Delete',
                        ),
                        style:
                        ElevatedButton.styleFrom(
                          backgroundColor:
                          Colors.red,
                          foregroundColor:
                          Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}