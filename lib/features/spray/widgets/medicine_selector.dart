import 'package:flutter/material.dart';

import '../../../models/medicine_model.dart';
import '../../medicines/widgets/medicine_dropdown.dart';

class MedicineSelector extends StatelessWidget {
  final List<MedicineModel> medicines;
  final MedicineModel? selectedMedicine;
  final ValueChanged<MedicineModel?> onChanged;

  const MedicineSelector({
    super.key,
    required this.medicines,
    required this.selectedMedicine,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (medicines.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.orange,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.warning_amber,
              color: Colors.orange,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'No medicine available. Please add medicine first.',
              ),
            ),
          ],
        ),
      );
    }

    return MedicineDropdown(
      medicines: medicines,
      value: selectedMedicine,
      onChanged: onChanged,
    );
  }
}