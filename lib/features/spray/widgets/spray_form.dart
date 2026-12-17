import 'package:flutter/material.dart';

import '../../../models/farm_model.dart';
import '../../../models/medicine_model.dart';
import '../../../models/plot_model.dart';
import 'dose_input.dart';
import 'water_quantity_input.dart';

class SprayForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;

  // =========================================================
  // MEDICINES
  // =========================================================

  final List<MedicineModel> medicines;

  final List<MedicineModel?> selectedMedicines;

  final List<TextEditingController> doseControllers;

  final ValueChanged<int> onAddMedicine;

  final ValueChanged<int> onRemoveMedicine;

  final void Function(
      int index,
      MedicineModel? medicine,
      ) onMedicineChanged;

  // =========================================================
  // WATER / NOTES
  // =========================================================

  final TextEditingController waterController;

  final TextEditingController notesController;

  // =========================================================
  // FARM
  // =========================================================

  final List<FarmModel> farms;

  final FarmModel? selectedFarm;

  final ValueChanged<FarmModel?> onFarmChanged;

  // =========================================================
  // PLOT
  // =========================================================

  final List<PlotModel> plots;

  final PlotModel? selectedPlot;

  final ValueChanged<PlotModel?> onPlotChanged;

  // =========================================================
  // CONSTRUCTOR
  // =========================================================

  const SprayForm({
    super.key,
    required this.formKey,
    required this.medicines,
    required this.selectedMedicines,
    required this.doseControllers,
    required this.onAddMedicine,
    required this.onRemoveMedicine,
    required this.onMedicineChanged,
    required this.waterController,
    required this.notesController,
    required this.farms,
    required this.selectedFarm,
    required this.onFarmChanged,
    required this.plots,
    required this.selectedPlot,
    required this.onPlotChanged,
  });

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ===================================================
          // FARM
          // ===================================================

          DropdownButtonFormField<FarmModel>(
            initialValue: selectedFarm,
            decoration: InputDecoration(
              labelText: 'Farm',
              hintText: 'Select farm',
              prefixIcon: const Icon(
                Icons.agriculture,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: farms.map(
                  (FarmModel farm) {
                return DropdownMenuItem<FarmModel>(
                  value: farm,
                  child: Text(farm.name),
                );
              },
            ).toList(),
            onChanged: onFarmChanged,
            validator: (FarmModel? value) {
              if (value == null) {
                return 'Please select farm';
              }

              return null;
            },
          ),

          const SizedBox(height: 16),

          // ===================================================
          // PLOT
          // ===================================================

          DropdownButtonFormField<PlotModel>(
            initialValue: selectedPlot,
            decoration: InputDecoration(
              labelText: 'Plot',
              hintText: selectedFarm == null
                  ? 'Select farm first'
                  : 'Select plot',
              prefixIcon: const Icon(
                Icons.grid_view,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: plots.map(
                  (PlotModel plot) {
                return DropdownMenuItem<PlotModel>(
                  value: plot,
                  child: Text(plot.name),
                );
              },
            ).toList(),
            onChanged:
            selectedFarm == null ? null : onPlotChanged,
            validator: (PlotModel? value) {
              if (value == null) {
                return 'Please select plot';
              }

              return null;
            },
          ),

          const SizedBox(height: 20),

          // ===================================================
          // MEDICINES TITLE
          // ===================================================

          Row(
            children: [
              const Icon(
                Icons.medication_outlined,
                color: Colors.green,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Medicines',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${selectedMedicines.length}/5',
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ===================================================
          // MEDICINE 1-5
          // ===================================================

          ...List.generate(
            selectedMedicines.length,
                (int index) {
              return _MedicineItem(
                key: ValueKey(
                  'medicine_row_$index',
                ),
                index: index,
                medicines: medicines,
                selectedMedicines: selectedMedicines,
                doseControllers: doseControllers,
                onMedicineChanged: onMedicineChanged,
                onRemoveMedicine: onRemoveMedicine,
              );
            },
          ),

          const SizedBox(height: 12),

          // ===================================================
          // ADD MEDICINE BUTTON
          // ===================================================

          if (selectedMedicines.length < 5)
            OutlinedButton.icon(
              onPressed: () {
                onAddMedicine(
                  selectedMedicines.length,
                );
              },
              icon: const Icon(
                Icons.add,
              ),
              label: Text(
                selectedMedicines.isEmpty
                    ? 'Add Medicine'
                    : 'Add Medicine ${selectedMedicines.length + 1}',
              ),
            ),

          const SizedBox(height: 20),

          // ===================================================
          // WATER
          // ===================================================

          WaterQuantityInput(
            controller: waterController,
            label: 'Water Quantity',
            hint: 'Enter water quantity',
            unit: 'Litres',
          ),

          const SizedBox(height: 16),

          // ===================================================
          // NOTES
          // ===================================================

          TextFormField(
            controller: notesController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Notes',
              hintText: 'Enter notes',
              prefixIcon: const Icon(
                Icons.notes,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// MEDICINE ITEM
// =============================================================

class _MedicineItem extends StatelessWidget {
  final int index;

  final List<MedicineModel> medicines;

  final List<MedicineModel?> selectedMedicines;

  final List<TextEditingController> doseControllers;

  final void Function(
      int index,
      MedicineModel? medicine,
      ) onMedicineChanged;

  final ValueChanged<int> onRemoveMedicine;

  const _MedicineItem({
    super.key,
    required this.index,
    required this.medicines,
    required this.selectedMedicines,
    required this.doseControllers,
    required this.onMedicineChanged,
    required this.onRemoveMedicine,
  });

  // ===========================================================
  // SEARCH MEDICINE DIALOG
  // ===========================================================

  Future<void> _showMedicineSearch(
      BuildContext context,
      List<MedicineModel> availableMedicines,
      MedicineModel? selectedMedicine,
      ) async {
    final TextEditingController searchController =
    TextEditingController();

    List<MedicineModel> filteredMedicines =
    List<MedicineModel>.from(
      availableMedicines,
    );

    MedicineModel? result;

    try {
      result = await showDialog<MedicineModel>(
        context: context,
        barrierDismissible: true,
        builder: (BuildContext dialogContext) {
          return StatefulBuilder(
            builder: (
                BuildContext dialogBuildContext,
                StateSetter setDialogState,
                ) {
              return AlertDialog(
                title: const Text(
                  'Search Medicine',
                ),
                content: SizedBox(
                  width: double.maxFinite,
                  height: 450,
                  child: Column(
                    children: [
                      // -----------------------------------------
                      // SEARCH BOX
                      // -----------------------------------------

                      TextField(
                        controller: searchController,
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText: 'Search medicine...',
                          prefixIcon: const Icon(
                            Icons.search,
                          ),
                          suffixIcon:
                          searchController.text.isEmpty
                              ? null
                              : IconButton(
                            onPressed: () {
                              searchController.clear();

                              setDialogState(() {
                                filteredMedicines =
                                List<MedicineModel>.from(
                                  availableMedicines,
                                );
                              });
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
                        onChanged: (String value) {
                          final String query =
                          value.trim().toLowerCase();

                          setDialogState(() {
                            if (query.isEmpty) {
                              filteredMedicines =
                              List<MedicineModel>.from(
                                availableMedicines,
                              );
                            } else {
                              filteredMedicines =
                                  availableMedicines.where(
                                        (MedicineModel medicine) {
                                      return medicine.name
                                          .toLowerCase()
                                          .contains(query);
                                    },
                                  ).toList();
                            }
                          });
                        },
                      ),

                      const SizedBox(height: 12),

                      // -----------------------------------------
                      // MEDICINE LIST
                      // -----------------------------------------

                      Expanded(
                        child: filteredMedicines.isEmpty
                            ? const Center(
                          child: Column(
                            mainAxisAlignment:
                            MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 50,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'No medicine found',
                              ),
                            ],
                          ),
                        )
                            : ListView.builder(
                          itemCount:
                          filteredMedicines.length,
                          itemBuilder: (
                              BuildContext listContext,
                              int listIndex,
                              ) {
                            final MedicineModel medicine =
                            filteredMedicines[listIndex];

                            final bool isSelected =
                                selectedMedicine?.id ==
                                    medicine.id;

                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                Colors.green.shade100,
                                child: const Icon(
                                  Icons.medication,
                                  color: Colors.green,
                                ),
                              ),
                              title: Text(
                                medicine.name,
                                style: const TextStyle(
                                  fontWeight:
                                  FontWeight.w600,
                                ),
                              ),
                              subtitle:
                              medicine.company != null &&
                                  medicine.company!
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
                                Navigator.of(
                                  dialogContext,
                                ).pop(
                                  medicine,
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(
                        dialogContext,
                      ).pop();
                    },
                    child: const Text(
                      'Cancel',
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      // IMPORTANT:
      // Do NOT dispose the controller immediately after
      // showDialog returns. Flutter's route transition may
      // still be using the TextField/listener.
      //
      // Wait until the dialog's closing transition has finished.
      await Future<void>.delayed(
        const Duration(
          milliseconds: 350,
        ),
      );

      searchController.dispose();
    }

    if (result != null) {
      onMedicineChanged(
        index,
        result,
      );
    }
  }

  // ===========================================================
  // BUILD
  // ===========================================================

  @override
  Widget build(BuildContext context) {
    final MedicineModel? selectedMedicine =
    selectedMedicines[index];

    // Medicines already selected in other rows
    // should not appear in this row.
    final List<MedicineModel> availableMedicines =
    medicines.where(
          (MedicineModel medicine) {
        for (int i = 0;
        i < selectedMedicines.length;
        i++) {
          if (i == index) {
            continue;
          }

          final MedicineModel? selected =
          selectedMedicines[i];

          if (selected?.id == medicine.id) {
            return false;
          }
        }

        return true;
      },
    ).toList();

    return Card(
      margin: const EdgeInsets.only(
        bottom: 12,
      ),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.stretch,
          children: [
            // =================================================
            // HEADER
            // =================================================

            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius:
                    BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: Colors.green.shade800,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    'Medicine ${index + 1}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                if (selectedMedicines.length > 1)
                  IconButton(
                    onPressed: () {
                      onRemoveMedicine(index);
                    },
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    tooltip: 'Remove medicine',
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // =================================================
            // SEARCHABLE MEDICINE SELECTOR
            // =================================================

            InkWell(
              onTap: () {
                _showMedicineSearch(
                  context,
                  availableMedicines,
                  selectedMedicine,
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Medicine',
                  hintText:
                  'Tap to search and select medicine',
                  prefixIcon: const Icon(
                    Icons.medication,
                  ),
                  suffixIcon: const Icon(
                    Icons.search,
                  ),
                  border: OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  selectedMedicine?.name ??
                      'Search medicine',
                  style: TextStyle(
                    color: selectedMedicine == null
                        ? Colors.grey.shade600
                        : Colors.black,
                    fontSize: 16,
                  ),
                ),
              ),
            ),

            // =================================================
            // VALIDATION
            // =================================================

            FormField<MedicineModel>(
              initialValue: selectedMedicine,
              validator: (MedicineModel? value) {
                if (selectedMedicines[index] == null) {
                  return 'Please select medicine';
                }

                return null;
              },
              builder: (
                  FormFieldState<MedicineModel> field,
                  ) {
                return field.hasError
                    ? Padding(
                  padding:
                  const EdgeInsets.only(
                    left: 12,
                    top: 5,
                  ),
                  child: Text(
                    field.errorText ?? '',
                    style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .error,
                      fontSize: 12,
                    ),
                  ),
                )
                    : const SizedBox.shrink();
              },
            ),

            const SizedBox(height: 12),

            // =================================================
            // DOSE
            // =================================================

            DoseInput(
              controller:
              doseControllers[index],
              label: 'Dose',
              hint:
              'Enter dose for Medicine ${index + 1}',
            ),
          ],
        ),
      ),
    );
  }
}