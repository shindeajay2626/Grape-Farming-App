import 'package:flutter/material.dart';

import '../../models/medicine_model.dart';
import '../../repositories/medicine_repository.dart';
import 'medicine_details_screen.dart';

class MedicineSearchScreen extends StatefulWidget {
  const MedicineSearchScreen({super.key});

  @override
  State<MedicineSearchScreen> createState() =>
      _MedicineSearchScreenState();
}

class _MedicineSearchScreenState
    extends State<MedicineSearchScreen> {
  final MedicineRepository _repository =
      MedicineRepository.instance;

  final TextEditingController _searchController =
  TextEditingController();

  List<MedicineModel> _medicines = [];

  @override
  void initState() {
    super.initState();
    _loadMedicines();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadMedicines() {
    final String query =
    _searchController.text.trim().toLowerCase();

    final List<MedicineModel> allMedicines =
    _repository.getAll();

    if (query.isEmpty) {
      setState(() {
        _medicines = allMedicines;
      });
      return;
    }

    final List<MedicineModel> filtered =
    allMedicines.where(
          (MedicineModel medicine) {
        final String name =
        medicine.name.toLowerCase();

        final String company =
            medicine.company?.toLowerCase() ?? '';

        final String type =
            medicine.type?.toLowerCase() ?? '';

        final String dose =
            medicine.defaultDose?.toLowerCase() ?? '';

        final String notes =
            medicine.notes?.toLowerCase() ?? '';

        return name.contains(query) ||
            company.contains(query) ||
            type.contains(query) ||
            dose.contains(query) ||
            notes.contains(query);
      },
    ).toList();

    setState(() {
      _medicines = filtered;
    });
  }

  void _openDetails(
      MedicineModel medicine,
      ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            MedicineDetailsScreen(
              medicine: medicine,
            ),
      ),
    );
  }

  Widget _medicineCard(
      MedicineModel medicine,
      ) {
    final String company =
        medicine.company ?? '';

    final String type =
        medicine.type ?? '';

    final String dose =
        medicine.defaultDose ?? '';

    return Card(
      margin: const EdgeInsets.only(
        bottom: 10,
      ),
      child: InkWell(
        onTap: () {
          _openDetails(medicine);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius:
                  BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.medication,
                  color: Colors.green,
                  size: 28,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      medicine.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    if (company.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(company),
                    ],

                    if (type.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(type),
                    ],

                    if (dose.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        'Default Dose: $dose',
                      ),
                    ],
                  ],
                ),
              ),

              const Icon(
                Icons.chevron_right,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Search Medicines',
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: (String value) {
                _loadMedicines();
              },
              decoration: InputDecoration(
                hintText:
                'Search medicine, company or type',
                prefixIcon:
                const Icon(Icons.search),
                suffixIcon:
                _searchController.text.isEmpty
                    ? null
                    : IconButton(
                  onPressed: () {
                    _searchController.clear();
                    _loadMedicines();
                  },
                  icon: const Icon(
                    Icons.clear,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          Expanded(
            child: _medicines.isEmpty
                ? const Center(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No medicines found',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 12,
              ),
              itemCount: _medicines.length,
              itemBuilder:
                  (BuildContext context,
                  int index) {
                return _medicineCard(
                  _medicines[index],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}