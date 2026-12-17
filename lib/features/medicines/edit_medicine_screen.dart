import 'package:flutter/material.dart';

import '../../models/medicine_model.dart';
import '../../repositories/medicine_repository.dart';
import '../../services/firebase_medicine_service.dart';

class EditMedicineScreen extends StatefulWidget {
  final MedicineModel medicine;

  const EditMedicineScreen({
    super.key,
    required this.medicine,
  });

  @override
  State<EditMedicineScreen> createState() =>
      _EditMedicineScreenState();
}

class _EditMedicineScreenState
    extends State<EditMedicineScreen> {
  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _companyController;
  late final TextEditingController _typeController;
  late final TextEditingController _doseController;
  late final TextEditingController _unitController;
  late final TextEditingController _notesController;

  final MedicineRepository _repository =
      MedicineRepository.instance;

  final FirebaseMedicineService
  _firebaseMedicineService =
      FirebaseMedicineService.instance;

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.medicine.name,
    );

    _companyController = TextEditingController(
      text: widget.medicine.company ?? '',
    );

    _typeController = TextEditingController(
      text: widget.medicine.type ?? '',
    );

    _doseController = TextEditingController(
      text: widget.medicine.defaultDose ?? '',
    );

    _unitController = TextEditingController(
      text: widget.medicine.unit ?? '',
    );

    _notesController = TextEditingController(
      text: widget.medicine.notes ?? '',
    );
  }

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

  Future<void> _updateMedicine() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (widget.medicine.id == null) {
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final MedicineModel medicine =
      MedicineModel(
        id: widget.medicine.id,
        firebaseId: widget.medicine.firebaseId,
        name: _nameController.text.trim(),
        company: _companyController.text.trim(),
        type: _typeController.text.trim(),
        defaultDose: _doseController.text.trim(),
        unit: _unitController.text.trim(),
        notes: _notesController.text.trim(),
      );

      // =====================================================
      // UPDATE LOCAL SQLITE
      // =====================================================

      await _repository.update(medicine);

      // =====================================================
      // UPDATE FIREBASE FIRESTORE
      // =====================================================

      await _firebaseMedicineService.updateMedicine(
        medicine: medicine,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Medicine updated successfully',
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
            'Failed to update medicine: $e',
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Medicine',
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
                    prefixIcon:
                    Icon(Icons.medication),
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
                    prefixIcon:
                    Icon(Icons.business),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _typeController,
                  decoration: const InputDecoration(
                    labelText: 'Type',
                    prefixIcon:
                    Icon(Icons.category),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _doseController,
                  keyboardType:
                  TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Default Dose',
                    prefixIcon:
                    Icon(Icons.science),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _unitController,
                  decoration: const InputDecoration(
                    labelText: 'Dose Unit',
                    prefixIcon:
                    Icon(Icons.straighten),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _notesController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    prefixIcon:
                    Icon(Icons.notes),
                    alignLabelWithHint: true,
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed:
                    _saving
                        ? null
                        : _updateMedicine,
                    icon: _saving
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child:
                      CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                        : const Icon(
                      Icons.update,
                    ),
                    label: Text(
                      _saving
                          ? 'Updating...'
                          : 'Update Medicine',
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