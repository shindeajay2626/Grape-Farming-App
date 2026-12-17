import 'package:flutter/material.dart';

import '../../models/farm_model.dart';
import '../../repositories/farm_repository.dart';
import '../../services/firebase_farm_service.dart';

class AddFarmScreen extends StatefulWidget {
  const AddFarmScreen({super.key});

  @override
  State<AddFarmScreen> createState() =>
      _AddFarmScreenState();
}

class _AddFarmScreenState
    extends State<AddFarmScreen> {
  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  final FarmRepository _repository =
      FarmRepository.instance;

  final FirebaseFarmService _firebaseFarmService =
      FirebaseFarmService.instance;

  final TextEditingController _nameController =
  TextEditingController();

  final TextEditingController _locationController =
  TextEditingController();

  final TextEditingController _areaController =
  TextEditingController();

  final TextEditingController _notesController =
  TextEditingController();

  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _areaController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  Future<void> _saveFarm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final double? area =
    double.tryParse(_areaController.text.trim());

    if (area == null || area < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter a valid area',
          ),
        ),
      );

      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final FarmModel farm = FarmModel(
        name: _nameController.text.trim(),
        location: _locationController.text.trim(),
        area: area,
        notes: _notesController.text.trim(),
      );

      // =====================================================
      // SAVE TO LOCAL SQLITE
      // =====================================================

      final int localFarmId =
      await _repository.add(farm);

      // =====================================================
      // SAVE TO FIREBASE FIRESTORE
      // =====================================================

      await _firebaseFarmService.addFarm(
        farm,
        localFarmId: localFarmId,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Farm added successfully',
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
            'Failed to save farm: $e',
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
          'Add Farm',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Farm Name',
                    hintText: 'Enter farm name',
                    prefixIcon: const Icon(
                      Icons.agriculture,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                  ),
                  validator: (String? value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Please enter farm name';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _locationController,
                  decoration: InputDecoration(
                    labelText: 'Location',
                    hintText:
                    'Enter farm location',
                    prefixIcon: const Icon(
                      Icons.location_on,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _areaController,
                  keyboardType:
                  const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Area',
                    hintText: 'Enter farm area',
                    prefixIcon: const Icon(
                      Icons.crop_square,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                  ),
                  validator: (String? value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Please enter farm area';
                    }

                    final double? area =
                    double.tryParse(
                      value.trim(),
                    );

                    if (area == null ||
                        area < 0) {
                      return 'Enter a valid area';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _notesController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Notes',
                    hintText:
                    'Enter farm notes',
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

                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed:
                    _saving ? null : _saveFarm,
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
                      Icons.save,
                    ),
                    label: Text(
                      _saving
                          ? 'Saving...'
                          : 'Save Farm',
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