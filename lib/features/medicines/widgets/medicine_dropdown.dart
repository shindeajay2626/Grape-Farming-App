import 'package:flutter/material.dart';

import '../../../models/medicine_model.dart';

class MedicineDropdown extends StatelessWidget {
  final List<MedicineModel> medicines;
  final MedicineModel? value;
  final ValueChanged<MedicineModel?> onChanged;

  const MedicineDropdown({
    super.key,
    required this.medicines,
    required this.value,
    required this.onChanged,
  });

  void _openMedicineSearch(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext context) {
        return _MedicineSearchSheet(
          medicines: medicines,
          selectedMedicine: value,
          onSelected: (MedicineModel medicine) {
            onChanged(medicine);
            Navigator.pop(context);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        _openMedicineSearch(context);
      },
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Medicine',
          hintText: 'Search and select medicine',
          prefixIcon: Icon(Icons.medication),
          suffixIcon: Icon(Icons.search),
          border: OutlineInputBorder(),
        ),
        child: Text(
          value?.name ?? 'Search and select medicine',
          style: TextStyle(
            color: value == null
                ? Colors.grey.shade700
                : null,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}

class _MedicineSearchSheet extends StatefulWidget {
  final List<MedicineModel> medicines;
  final MedicineModel? selectedMedicine;
  final ValueChanged<MedicineModel> onSelected;

  const _MedicineSearchSheet({
    required this.medicines,
    required this.selectedMedicine,
    required this.onSelected,
  });

  @override
  State<_MedicineSearchSheet> createState() =>
      _MedicineSearchSheetState();
}

class _MedicineSearchSheetState
    extends State<_MedicineSearchSheet> {
  final TextEditingController _searchController =
  TextEditingController();

  List<MedicineModel> _filteredMedicines = [];

  @override
  void initState() {
    super.initState();

    _filteredMedicines =
    List<MedicineModel>.from(widget.medicines);

    _searchController.addListener(_searchMedicines);
  }

  @override
  void dispose() {
    _searchController.removeListener(_searchMedicines);
    _searchController.dispose();
    super.dispose();
  }

  void _searchMedicines() {
    final String query =
    _searchController.text.trim().toLowerCase();

    setState(() {
      if (query.isEmpty) {
        _filteredMedicines =
        List<MedicineModel>.from(widget.medicines);
        return;
      }

      _filteredMedicines =
          widget.medicines.where(
                (MedicineModel medicine) {
              return medicine.name
                  .toLowerCase()
                  .contains(query);
            },
          ).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              8,
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Select Medicine',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(
              16,
              4,
              16,
              12,
            ),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search medicine...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon:
                _searchController.text.isEmpty
                    ? null
                    : IconButton(
                  onPressed: () {
                    _searchController.clear();
                  },
                  icon: const Icon(Icons.clear),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          Expanded(
            child: _filteredMedicines.isEmpty
                ? const Center(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'No medicine found',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
              ),
              itemCount: _filteredMedicines.length,
              itemBuilder:
                  (BuildContext context, int index) {
                final MedicineModel medicine =
                _filteredMedicines[index];

                final bool isSelected =
                    widget.selectedMedicine?.id ==
                        medicine.id;

                return Card(
                  margin: const EdgeInsets.only(
                    bottom: 8,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: const Icon(
                        Icons.medication,
                      ),
                    ),
                    title: Text(
                      medicine.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle:
                    medicine.company != null &&
                        medicine.company!
                            .trim()
                            .isNotEmpty
                        ? Text(
                      medicine.company!,
                    )
                        : null,
                    trailing: isSelected
                        ? const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                    )
                        : null,
                    onTap: () {
                      widget.onSelected(
                        medicine,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}