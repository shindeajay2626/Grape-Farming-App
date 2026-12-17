import 'package:flutter/material.dart';

import '../../models/farm_model.dart';
import '../../repositories/farm_repository.dart';

class EditFarmScreen extends StatefulWidget {
  final FarmModel farm;

  const EditFarmScreen({
    super.key,
    required this.farm,
  });

  @override
  State<EditFarmScreen> createState() =>
      _EditFarmScreenState();
}

class _EditFarmScreenState extends State<EditFarmScreen> {
  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  final FarmRepository _repository =
      FarmRepository.instance;

  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _areaController;
  late final TextEditingController _notesController;

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.farm.name,
    );

    _locationController = TextEditingController(
      text: widget.farm.location ?? '',
    );

    _areaController = TextEditingController(
      text: _formatArea(widget.farm.area),
    );

    _notesController = TextEditingController(
      text: widget.farm.notes ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _areaController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  String _formatArea(double area) {
    if (area == area.roundToDouble()) {
      return area.toInt().toString();
    }

    return area.toString();
  }

  Future<void> _updateFarm() async {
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

    if (widget.farm.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Farm ID not found',
          ),
        ),
      );

      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final FarmModel updatedFarm =
      widget.farm.copyWith(
        name: _nameController.text.trim(),
        location: _locationController.text.trim(),
        area: area,
        notes: _notesController.text.trim(),
      );

      await _repository.update(updatedFarm);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Farm updated successfully',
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
            'Failed to update farm: $e',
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
          'Edit Farm',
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
                  textInputAction:
                  TextInputAction.next,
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
                  controller:
                  _locationController,
                  textInputAction:
                  TextInputAction.next,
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
                  textInputAction:
                  TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Area',
                    hintText:
                    'Enter farm area',
                    prefixIcon: const Icon(
                      Icons.crop_square,
                    ),
                    suffixText: 'acre',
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
                    _saving
                        ? null
                        : _updateFarm,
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
                          ? 'Updating...'
                          : 'Update Farm',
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