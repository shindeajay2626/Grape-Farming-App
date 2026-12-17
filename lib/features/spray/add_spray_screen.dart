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
import 'widgets/spray_form.dart';

class AddSprayScreen extends StatefulWidget {
  const AddSprayScreen({super.key});

  @override
  State<AddSprayScreen> createState() =>
      _AddSprayScreenState();
}

class _AddSprayScreenState extends State<AddSprayScreen> {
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

  late List<MedicineModel> _medicines;

  List<FarmModel> _farms = [];

  List<PlotModel> _plots = [];

  // =========================================================
  // MULTI MEDICINE
  // =========================================================

  final List<MedicineModel?> _selectedMedicines = [];

  final List<TextEditingController> _doseControllers = [];

  DateTime _sprayDate = DateTime.now();

  // =========================================================
  // FARM / PLOT
  // =========================================================

  FarmModel? _selectedFarm;

  PlotModel? _selectedPlot;

  // =========================================================
  // INIT
  // =========================================================

  @override
  void initState() {
    super.initState();

    _medicines = _medicineRepository.getAll();

    _addMedicineRow();

    _loadFarms();
  }

  // =========================================================
  // ADD MEDICINE ROW
  // =========================================================

  void _addMedicineRow() {
    if (_selectedMedicines.length >= 5) {
      return;
    }

    setState(() {
      _selectedMedicines.add(null);

      _doseControllers.add(
        TextEditingController(),
      );
    });
  }

  // =========================================================
  // REMOVE MEDICINE ROW
  // =========================================================

  void _removeMedicineRow(int index) {
    if (_selectedMedicines.length <= 1) {
      return;
    }

    setState(() {
      _selectedMedicines.removeAt(index);

      final TextEditingController controller =
      _doseControllers.removeAt(index);

      controller.dispose();
    });
  }

  // =========================================================
  // MEDICINE CHANGED
  // =========================================================

  void _onMedicineChanged(
      int index,
      MedicineModel? medicine,
      ) {
    setState(() {
      _selectedMedicines[index] = medicine;

      if (medicine?.defaultDose != null) {
        _doseControllers[index].text =
        medicine!.defaultDose!;
      } else {
        _doseControllers[index].clear();
      }
    });
  }

  // =========================================================
  // LOAD FARMS
  // =========================================================

  Future<void> _loadFarms() async {
    final List<FarmModel> farms =
    await _farmRepository.getAll();

    if (!mounted) {
      return;
    }

    setState(() {
      _farms = farms;
    });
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

    if (selectedDate == null) {
      return;
    }

    setState(() {
      _sprayDate = selectedDate;
    });
  }

  // =========================================================
  // SAVE
  // =========================================================

  Future<void> _saveSpray() async {
    // -------------------------------------------------------
    // FARM
    // -------------------------------------------------------

    if (_selectedFarm == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select farm',
          ),
        ),
      );

      return;
    }

    // -------------------------------------------------------
    // PLOT
    // -------------------------------------------------------

    if (_selectedPlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select plot',
          ),
        ),
      );

      return;
    }

    // -------------------------------------------------------
    // FORM VALIDATION
    // -------------------------------------------------------

    if (!_formKey.currentState!.validate()) {
      return;
    }

    // -------------------------------------------------------
    // CREATE MEDICINES
    // -------------------------------------------------------

    final List<SprayMedicine> sprayMedicines =
    <SprayMedicine>[];

    for (
    int i = 0;
    i < _selectedMedicines.length;
    i++
    ) {
      final MedicineModel? medicine =
      _selectedMedicines[i];

      if (medicine == null) {
        continue;
      }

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

    // -------------------------------------------------------
    // SAFETY
    // -------------------------------------------------------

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
    // CREATE SPRAY
    // -------------------------------------------------------

    final SprayModel spray = SprayModel(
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

    // -------------------------------------------------------
    // SAVE
    //
    // SprayRepository.add() already:
    //
    // 1. Saves to SQLite
    // 2. Saves to Firebase
    //
    // DO NOT call FirebaseSprayService.addSpray()
    // again here.
    // -------------------------------------------------------

    await _sprayRepository.add(spray);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Spray record added successfully',
        ),
      ),
    );

    Navigator.pop(context, true);
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {
    for (
    final TextEditingController controller
    in _doseControllers
    ) {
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

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Spray',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // =================================================
              // DATE CARD
              // =================================================

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month,
                        color: Colors.green,
                        size: 30,
                      ),

                      const SizedBox(
                        width: 14,
                      ),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              date,
                              style: const TextStyle(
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

              const SizedBox(
                height: 16,
              ),

              // =================================================
              // SPRAY FORM
              // =================================================

              SprayForm(
                formKey: _formKey,
                medicines: _medicines,
                selectedMedicines:
                _selectedMedicines,
                doseControllers:
                _doseControllers,

                onAddMedicine: (_) {
                  _addMedicineRow();
                },

                onRemoveMedicine:
                _removeMedicineRow,

                onMedicineChanged:
                _onMedicineChanged,

                waterController:
                _waterController,

                notesController:
                _notesController,

                farms: _farms,

                selectedFarm:
                _selectedFarm,

                onFarmChanged:
                    (FarmModel? farm) {
                  setState(() {
                    _selectedFarm = farm;
                    _selectedPlot = null;
                    _plots = [];
                  });

                  if (farm?.id != null) {
                    _loadPlots(
                      farm!.id!,
                    );
                  }
                },

                plots: _plots,

                selectedPlot:
                _selectedPlot,

                onPlotChanged:
                    (PlotModel? plot) {
                  setState(() {
                    _selectedPlot = plot;
                  });
                },
              ),

              const SizedBox(
                height: 24,
              ),

              // =================================================
              // SAVE BUTTON
              // =================================================

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveSpray,
                  icon: const Icon(
                    Icons.save,
                  ),
                  label: const Text(
                    'Save Spray',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}