import 'package:flutter/material.dart';

import '../../models/medicine_model.dart';
import '../../repositories/medicine_repository.dart';

class AddMedicineScreen extends StatefulWidget {
  const AddMedicineScreen({super.key});

  @override
  State<AddMedicineScreen> createState() =>
      _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  final TextEditingController _nameController =
  TextEditingController();

  final TextEditingController _companyController =
  TextEditingController();

  final TextEditingController _typeController =
  TextEditingController();

  final TextEditingController _doseController =
  TextEditingController();

  final TextEditingController _unitController =
  TextEditingController();

  final TextEditingController _notesController =
  TextEditingController();

  final MedicineRepository _repository =
      MedicineRepository.instance;

  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _typeController.dispose();
    _doseController.dispose();
    _unitController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  // =========================================================
  // SAVE MEDICINE
  // =========================================================

  Future<void> _saveMedicine() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final MedicineModel medicine = MedicineModel(
        name: _nameController.text.trim(),
        company: _companyController.text.trim(),
        type: _typeController.text.trim(),
        defaultDose: _doseController.text.trim(),
        unit: _unitController.text.trim(),
        notes: _notesController.text.trim(),
      );

      // =====================================================
      // SAVE
      //
      // MedicineRepository handles:
      // 1. Local SQLite
      // 2. Firebase Firestore
      //
      // Do NOT call FirebaseMedicineService here again.
      // =====================================================

      await _repository.add(medicine);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Medicine added successfully',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to save medicine: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Medicine',
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Medicine Name',
                    hintText: 'Enter medicine name',
                    prefixIcon: Icon(
                      Icons.medication,
                    ),
                  ),
                  validator: (String? value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Please enter medicine name';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _companyController,
                  decoration: const InputDecoration(
                    labelText: 'Company',
                    hintText: 'Enter company name',
                    prefixIcon: Icon(
                      Icons.business,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _typeController,
                  decoration: const InputDecoration(
                    labelText: 'Type',
                    hintText: 'Example: Fungicide',
                    prefixIcon: Icon(
                      Icons.category,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _doseController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Default Dose',
                    hintText: 'Enter default dose',
                    prefixIcon: Icon(
                      Icons.science,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _unitController,
                  decoration: const InputDecoration(
                    labelText: 'Dose Unit',
                    hintText: 'Example: ml, gm, kg',
                    prefixIcon: Icon(
                      Icons.straighten,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _notesController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    hintText: 'Enter notes',
                    prefixIcon: Icon(
                      Icons.notes,
                    ),
                    alignLabelWithHint: true,
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed:
                    _saving ? null : _saveMedicine,
                    icon: _saving
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                        : const Icon(
                      Icons.save,
                    ),
                    label: Text(
                      _saving
                          ? 'Saving...'
                          : 'Save Medicine',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}