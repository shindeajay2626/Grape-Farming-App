import 'package:flutter/material.dart';

import '../../models/medicine_model.dart';

class MedicineDetailsScreen extends StatelessWidget {
  final MedicineModel medicine;

  const MedicineDetailsScreen({
    super.key,
    required this.medicine,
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
        crossAxisAlignment: CrossAxisAlignment.start,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medicine Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.medication,
                  size: 60,
                  color: Colors.green,
                ),

                const SizedBox(height: 16),

                Text(
                  medicine.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const Divider(height: 30),

                if (medicine.company?.isNotEmpty ?? false)
                  _infoRow(
                    'Company',
                    medicine.company!,
                  ),

                if (medicine.type?.isNotEmpty ?? false)
                  _infoRow(
                    'Type',
                    medicine.type!,
                  ),

                if (medicine.defaultDose?.isNotEmpty ?? false)
                  _infoRow(
                    'Default Dose',
                    '${medicine.defaultDose} ${medicine.unit ?? ''}',
                  ),

                if (medicine.notes?.isNotEmpty ?? false)
                  _infoRow(
                    'Notes',
                    medicine.notes!,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}