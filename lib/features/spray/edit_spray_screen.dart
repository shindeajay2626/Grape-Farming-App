import 'package:flutter/material.dart';

import '../../core/utils/date_utils.dart';
import '../../models/farm_model.dart';
import '../../models/medicine_model.dart';
import '../../models/plot_model.dart';
import '../../models/spray_model.dart';
import '../../repositories/farm_repository.dart';
import '../../repositories/medicine_repository.dart';
import '../../repositories/plot_repository.dart';
import '../../repositories/spray_repository.dart';

class EditSprayScreen extends StatefulWidget {
  final SprayModel spray;

  const EditSprayScreen({
    super.key,
    required this.spray,
  });

  @override
  State<EditSprayScreen> createState() =>
      _EditSprayScreenState();
}

class _EditSprayScreenState extends State<EditSprayScreen> {
  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  final MedicineRepository _medicineRepository =
      MedicineRepository.instance;

  final FarmRepository _farmRepository =
      FarmRepository.instance;

  final PlotRepository _plotRepository =
      PlotRepository.instance;

  final SprayRepository _sprayRepository =
      SprayRepository.instance;

  final TextEditingController _waterController =
  TextEditingController();

  final TextEditingController _notesController =
  TextEditingController();

  List<MedicineModel> _medicines = [];

  List<FarmModel> _farms = [];

  List<PlotModel> _plots = [];

  final List<MedicineModel?> _selectedMedicines = [];

  final List<TextEditingController> _doseControllers = [];

  DateTime _sprayDate = DateTime.now();

  FarmModel? _selectedFarm;

  PlotModel? _selectedPlot;

  bool _loading = true;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  // =========================================================
  // INITIALIZE
  // =========================================================

  Future<void> _initialize() async {
    _medicines = _medicineRepository.getAll();

    _sprayDate = widget.spray.sprayDate;

    _waterController.text =
        widget.spray.waterQuantity;

    _notesController.text =
        widget.spray.notes ?? '';

    // -------------------------------------------------------
    // LOAD EXISTING MEDICINES
    // -------------------------------------------------------

    for (final SprayMedicine sprayMedicine
    in widget.spray.medicines) {
      MedicineModel? medicine;

      // First try ID
      for (final MedicineModel item in _medicines) {
        if (item.id == sprayMedicine.medicineId) {
          medicine = item;
          break;
        }
      }

      // Fallback by name
      if (medicine == null) {
        for (final MedicineModel item in _medicines) {
          if (item.name.trim().toLowerCase() ==
              sprayMedicine.medicineName
                  .trim()
                  .toLowerCase()) {
            medicine = item;
            break;
          }
        }
      }

      _selectedMedicines.add(medicine);

      _doseControllers.add(
        TextEditingController(
          text: sprayMedicine.dose,
        ),
      );
    }

    // -------------------------------------------------------
    // SAFETY
    // -------------------------------------------------------

    if (_selectedMedicines.isEmpty) {
      _addMedicineRowWithoutSetState();
    }

    // -------------------------------------------------------
    // LOAD FARMS
    // -------------------------------------------------------

    final List<FarmModel> farms =
    await _farmRepository.getAll();

    if (!mounted) {
      return;
    }

    _farms = farms;

    // -------------------------------------------------------
    // FIND EXISTING FARM
    // -------------------------------------------------------

    if (widget.spray.farmName != null &&
        widget.spray.farmName!.trim().isNotEmpty) {
      for (final FarmModel farm in _farms) {
        if (farm.name.trim().toLowerCase() ==
            widget.spray.farmName!
                .trim()
                .toLowerCase()) {
          _selectedFarm = farm;
          break;
        }
      }
    }

    // -------------------------------------------------------
    // LOAD EXISTING PLOTS
    // -------------------------------------------------------

    if (_selectedFarm?.id != null) {
      final List<PlotModel> plots =
      await _plotRepository.getAll(
        _selectedFarm!.id!,
      );

      if (!mounted) {
        return;
      }

      _plots = plots;

      if (widget.spray.plotName != null &&
          widget.spray.plotName!.trim().isNotEmpty) {
        for (final PlotModel plot in _plots) {
          if (plot.name.trim().toLowerCase() ==
              widget.spray.plotName!
                  .trim()
                  .toLowerCase()) {
            _selectedPlot = plot;
            break;
          }
        }
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _loading = false;
    });
  }

  // =========================================================
  // ADD MEDICINE
  // =========================================================

  void _addMedicineRowWithoutSetState() {
    if (_selectedMedicines.length >= 5) {
      return;
    }

    _selectedMedicines.add(null);

    _doseControllers.add(
      TextEditingController(),
    );
  }

  void _addMedicineRow() {
    if (_selectedMedicines.length >= 5) {
      return;
    }

    setState(() {
      _addMedicineRowWithoutSetState();
    });
  }

  // =========================================================
  // REMOVE MEDICINE
  // =========================================================

  void _removeMedicineRow(int index) {
    if (index < 0 ||
        index >= _selectedMedicines.length) {
      return;
    }

    if (_selectedMedicines.length <= 1) {
      return;
    }

    final TextEditingController controller =
    _doseControllers[index];

    setState(() {
      _selectedMedicines.removeAt(index);
      _doseControllers.removeAt(index);
    });

    controller.dispose();
  }

  // =========================================================
  // SELECT MEDICINE
  // =========================================================

  Future<void> _selectMedicine(int index) async {
    if (index < 0 ||
        index >= _selectedMedicines.length) {
      return;
    }

    final List<MedicineModel> availableMedicines =
    _medicines.where(
          (MedicineModel medicine) {
        for (int i = 0;
        i < _selectedMedicines.length;
        i++) {
          if (i == index) {
            continue;
          }

          final MedicineModel? selected =
          _selectedMedicines[i];

          if (selected?.id == medicine.id) {
            return false;
          }
        }

        return true;
      },
    ).toList();

    // -------------------------------------------------------
    // OPEN DIALOG
    // -------------------------------------------------------

    final MedicineModel? result =
    await _showMedicineSearch(
      availableMedicines,
      _selectedMedicines[index],
    );

    // -------------------------------------------------------
    // IMPORTANT:
    // Dialog completely close hone ke baad hi setState.
    // -------------------------------------------------------

    if (!mounted || result == null) {
      return;
    }

    if (index < 0 ||
        index >= _selectedMedicines.length ||
        index >= _doseControllers.length) {
      return;
    }

    setState(() {
      _selectedMedicines[index] = result;

      if (result.defaultDose != null &&
          result.defaultDose!.trim().isNotEmpty) {
        _doseControllers[index].text =
            result.defaultDose!.trim();
      }
    });
  }

  // =========================================================
  // MEDICINE SEARCH DIALOG
  // =========================================================

  Future<MedicineModel?> _showMedicineSearch(
      List<MedicineModel> availableMedicines,
      MedicineModel? selectedMedicine,
      ) async {
    if (!mounted) {
      return null;
    }

    return showDialog<MedicineModel>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return _MedicineSearchDialog(
          medicines: availableMedicines,
          selectedMedicine: selectedMedicine,
        );
      },
    );
  }

  // =========================================================
  // LOAD PLOTS
  // =========================================================

  Future<void> _loadPlots(int farmId) async {
    final List<PlotModel> plots =
    await _plotRepository.getAll(farmId);

    if (!mounted) {
      return;
    }

    setState(() {
      _plots = plots;
      _selectedPlot = null;
    });
  }

  // =========================================================
  // DATE
  // =========================================================

  Future<void> _selectDate() async {
    final DateTime? selectedDate =
    await showDatePicker(
      context: context,
      initialDate: _sprayDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (!mounted || selectedDate == null) {
      return;
    }

    setState(() {
      _sprayDate = selectedDate;
    });
  }

  // =========================================================
  // VALIDATE MEDICINES
  // =========================================================

  bool _validateMedicines() {
    if (_selectedMedicines.isEmpty) {
      return false;
    }

    for (final MedicineModel? medicine
    in _selectedMedicines) {
      if (medicine == null) {
        return false;
      }
    }

    return true;
  }

  // =========================================================
  // UPDATE SPRAY
  // =========================================================

  Future<void> _updateSpray() async {
    if (_saving) {
      return;
    }

    if (_selectedFarm == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select farm'),
        ),
      );
      return;
    }

    if (_selectedPlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select plot'),
        ),
      );
      return;
    }

    if (!_validateMedicines()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select all medicines',
          ),
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    // -------------------------------------------------------
    // CREATE SPRAY MEDICINES
    // -------------------------------------------------------

    final List<SprayMedicine> sprayMedicines =
    <SprayMedicine>[];

    for (int i = 0;
    i < _selectedMedicines.length;
    i++) {
      final MedicineModel medicine =
      _selectedMedicines[i]!;

      sprayMedicines.add(
        SprayMedicine(
          medicineId: medicine.id ?? 0,
          medicineName: medicine.name,
          dose: _doseControllers[i]
              .text
              .trim(),
        ),
      );
    }

    if (sprayMedicines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select at least one medicine',
          ),
        ),
      );
      return;
    }

    // -------------------------------------------------------
    // UPDATED MODEL
    // -------------------------------------------------------

    final SprayModel updatedSpray =
    widget.spray.copyWith(
      medicines: sprayMedicines,
      sprayDate: _sprayDate,
      day: AppDateUtils.getDayName(
        _sprayDate,
      ),
      waterQuantity:
      _waterController.text.trim(),
      farmName: _selectedFarm!.name,
      plotName: _selectedPlot!.name,
      notes: _notesController.text.trim(),
    );

    setState(() {
      _saving = true;
    });

    try {
      await _sprayRepository.update(
        updatedSpray,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Spray record updated successfully',
          ),
        ),
      );

      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _saving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to update spray: $e',
          ),
        ),
      );
    }
  }

  // =========================================================
  // MEDICINE CARD
  // =========================================================

  Widget _medicineCard(int index) {
    final MedicineModel? selectedMedicine =
    _selectedMedicines[index];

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
                if (_selectedMedicines.length > 1)
                  IconButton(
                    onPressed: () {
                      _removeMedicineRow(index);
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

            // -------------------------------------------------
            // MEDICINE SELECTOR
            // -------------------------------------------------

            InkWell(
              onTap: () {
                _selectMedicine(index);
              },
              borderRadius:
              BorderRadius.circular(12),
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

            if (selectedMedicine == null)
              const Padding(
                padding: EdgeInsets.only(
                  left: 12,
                  top: 5,
                ),
                child: Text(
                  'Please select medicine',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                  ),
                ),
              ),

            const SizedBox(height: 12),

            // -------------------------------------------------
            // DOSE
            // -------------------------------------------------

            TextFormField(
              controller:
              _doseControllers[index],
              decoration: InputDecoration(
                labelText: 'Dose',
                hintText:
                'Enter dose for Medicine ${index + 1}',
                prefixIcon: const Icon(
                  Icons.science_outlined,
                ),
                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(12),
                ),
              ),
              validator: (String? value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return 'Please enter dose';
                }

                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {
    for (final TextEditingController controller
    in _doseControllers) {
      controller.dispose();
    }

    _waterController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    final String date =
    AppDateUtils.formatDate(_sprayDate);

    final String day =
    AppDateUtils.getDayName(_sprayDate);

    if (_loading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Edit Spray'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Spray'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.stretch,
              children: [
                // =================================================
                // DATE
                // =================================================

                Card(
                  child: Padding(
                    padding:
                    const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month,
                          color: Colors.green,
                          size: 30,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                date,
                                style:
                                const TextStyle(
                                  fontSize: 18,
                                  fontWeight:
                                  FontWeight.bold,
                                ),
                              ),
                              const SizedBox(
                                height: 4,
                              ),
                              Text(day),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _selectDate,
                          icon: const Icon(
                            Icons.edit_calendar,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // =================================================
                // FARM
                // =================================================

                DropdownButtonFormField<FarmModel>(
                  initialValue: _selectedFarm,
                  decoration: InputDecoration(
                    labelText: 'Farm',
                    hintText: 'Select farm',
                    prefixIcon: const Icon(
                      Icons.agriculture,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                  ),
                  items: _farms.map(
                        (FarmModel farm) {
                      return DropdownMenuItem<
                          FarmModel>(
                        value: farm,
                        child: Text(farm.name),
                      );
                    },
                  ).toList(),
                  onChanged:
                      (FarmModel? farm) {
                    if (farm == null) {
                      return;
                    }

                    setState(() {
                      _selectedFarm = farm;
                      _selectedPlot = null;
                      _plots = [];
                    });

                    if (farm.id != null) {
                      _loadPlots(farm.id!);
                    }
                  },
                  validator:
                      (FarmModel? value) {
                    if (value == null) {
                      return 'Please select farm';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // =================================================
                // PLOT
                // =================================================

                DropdownButtonFormField<PlotModel>(
                  initialValue: _selectedPlot,
                  decoration: InputDecoration(
                    labelText: 'Plot',
                    hintText:
                    _selectedFarm == null
                        ? 'Select farm first'
                        : 'Select plot',
                    prefixIcon: const Icon(
                      Icons.grid_view,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                  ),
                  items: _plots.map(
                        (PlotModel plot) {
                      return DropdownMenuItem<
                          PlotModel>(
                        value: plot,
                        child: Text(plot.name),
                      );
                    },
                  ).toList(),
                  onChanged:
                  _selectedFarm == null
                      ? null
                      : (PlotModel? plot) {
                    setState(() {
                      _selectedPlot =
                          plot;
                    });
                  },
                  validator:
                      (PlotModel? value) {
                    if (value == null) {
                      return 'Please select plot';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // =================================================
                // MEDICINES TITLE
                // =================================================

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
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      '${_selectedMedicines.length}/5',
                      style: TextStyle(
                        color:
                        Colors.grey.shade700,
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // =================================================
                // MEDICINE LIST
                // =================================================

                ...List.generate(
                  _selectedMedicines.length,
                      (int index) {
                    return _medicineCard(index);
                  },
                ),

                const SizedBox(height: 4),

                // =================================================
                // ADD MEDICINE
                // =================================================

                if (_selectedMedicines.length < 5)
                  OutlinedButton.icon(
                    onPressed:
                    _addMedicineRow,
                    icon: const Icon(Icons.add),
                    label: Text(
                      'Add Medicine ${_selectedMedicines.length + 1}',
                    ),
                  ),

                const SizedBox(height: 20),

                // =================================================
                // WATER
                // =================================================

                TextFormField(
                  controller: _waterController,
                  keyboardType:
                  const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Water Quantity',
                    hintText:
                    'Enter water quantity',
                    prefixIcon: const Icon(
                      Icons.water_drop,
                    ),
                    suffixText: 'Litres',
                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                  ),
                  validator: (String? value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Please enter water quantity';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // =================================================
                // NOTES
                // =================================================

                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Notes',
                    hintText: 'Enter notes',
                    prefixIcon: const Icon(
                      Icons.notes,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // =================================================
                // UPDATE BUTTON
                // =================================================

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saving
                        ? null
                        : _updateSpray,
                    icon: _saving
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child:
                      CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : const Icon(Icons.save),
                    label: Text(
                      _saving
                          ? 'Updating...'
                          : 'Update Spray',
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =================================================================
// MEDICINE SEARCH DIALOG
// =================================================================

class _MedicineSearchDialog extends StatefulWidget {
  final List<MedicineModel> medicines;
  final MedicineModel? selectedMedicine;

  const _MedicineSearchDialog({
    required this.medicines,
    required this.selectedMedicine,
  });

  @override
  State<_MedicineSearchDialog> createState() =>
      _MedicineSearchDialogState();
}

class _MedicineSearchDialogState
    extends State<_MedicineSearchDialog> {
  late final TextEditingController _searchController;

  late List<MedicineModel> _filteredMedicines;

  @override
  void initState() {
    super.initState();

    _searchController =
        TextEditingController();

    _filteredMedicines =
    List<MedicineModel>.from(
      widget.medicines,
    );
  }

  // ===========================================================
  // SEARCH
  // ===========================================================

  void _search(String value) {
    final String query =
    value.trim().toLowerCase();

    setState(() {
      if (query.isEmpty) {
        _filteredMedicines =
        List<MedicineModel>.from(
          widget.medicines,
        );
      } else {
        _filteredMedicines =
            widget.medicines.where(
                  (MedicineModel medicine) {
                return medicine.name
                    .toLowerCase()
                    .contains(query);
              },
            ).toList();
      }
    });
  }

  // ===========================================================
  // CLEAR
  // ===========================================================

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      _filteredMedicines =
      List<MedicineModel>.from(
        widget.medicines,
      );
    });
  }

  // ===========================================================
  // DISPOSE
  // ===========================================================

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ===========================================================
  // BUILD
  // ===========================================================

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Search Medicine',
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: 450,
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText:
                'Search medicine...',
                prefixIcon:
                const Icon(Icons.search),
                suffixIcon:
                _searchController.text.isEmpty
                    ? null
                    : IconButton(
                  onPressed:
                  _clearSearch,
                  icon: const Icon(
                    Icons.clear,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(12),
                ),
              ),
              onChanged: _search,
            ),

            const SizedBox(height: 12),

            Expanded(
              child: _filteredMedicines.isEmpty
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
                _filteredMedicines.length,
                itemBuilder:
                    (
                    BuildContext context,
                    int index,
                    ) {
                  final MedicineModel
                  medicine =
                  _filteredMedicines[
                  index];

                  final bool isSelected =
                      widget.selectedMedicine
                          ?.id ==
                          medicine.id;

                  return ListTile(
                    leading:
                    CircleAvatar(
                      backgroundColor:
                      Colors.green
                          .shade100,
                      child: const Icon(
                        Icons.medication,
                        color:
                        Colors.green,
                      ),
                    ),
                    title: Text(
                      medicine.name,
                      style:
                      const TextStyle(
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),
                    subtitle:
                    medicine.company !=
                        null &&
                        medicine
                            .company!
                            .trim()
                            .isNotEmpty
                        ? Text(
                      medicine
                          .company!,
                    )
                        : null,
                    trailing: isSelected
                        ? const Icon(
                      Icons
                          .check_circle,
                      color:
                      Colors.green,
                    )
                        : null,
                    onTap: () {
                      Navigator.of(
                        context,
                      ).pop(medicine);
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
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}