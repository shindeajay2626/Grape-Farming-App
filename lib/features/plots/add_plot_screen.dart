import 'package:flutter/material.dart';

import '../../models/plot_model.dart';
import '../../repositories/plot_repository.dart';
import '../../services/firebase_farm_service.dart';
import '../../services/firebase_plot_service.dart';

class AddPlotScreen extends StatefulWidget {
  final int farmId;
  final String farmName;

  const AddPlotScreen({
    super.key,
    required this.farmId,
    required this.farmName,
  });

  @override
  State<AddPlotScreen> createState() =>
      _AddPlotScreenState();
}

class _AddPlotScreenState
    extends State<AddPlotScreen> {
  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  final PlotRepository _repository =
      PlotRepository.instance;

  final FirebaseFarmService _firebaseFarmService =
      FirebaseFarmService.instance;

  final FirebasePlotService _firebasePlotService =
      FirebasePlotService.instance;

  final TextEditingController _nameController =
  TextEditingController();

  final TextEditingController _areaController =
  TextEditingController();

  final TextEditingController _notesController =
  TextEditingController();

  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _savePlot() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final double? area =
    double.tryParse(
      _areaController.text.trim(),
    );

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
      final PlotModel plot = PlotModel(
        farmId: widget.farmId,
        name: _nameController.text.trim(),
        area: area,
        notes: _notesController.text.trim(),
      );

      // =====================================================
      // SAVE TO LOCAL SQLITE
      // =====================================================

      await _repository.add(plot);

      // =====================================================
      // FIND FIREBASE FARM ID
      // =====================================================

      final String? firebaseFarmId =
      await _firebaseFarmService.getFirebaseFarmId(
        widget.farmId,
      );

      if (firebaseFarmId == null) {
        throw Exception(
          'Firebase farm not found for local farm ID ${widget.farmId}.',
        );
      }

      // =====================================================
      // SAVE PLOT TO FIREBASE FIRESTORE
      // =====================================================

      await _firebasePlotService.addPlot(
        firebaseFarmId: firebaseFarmId,
        plot: plot,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Plot added successfully',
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
            'Failed to save plot: $e',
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
          'Add Plot',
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
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.agriculture,
                    ),
                    title: const Text(
                      'Farm',
                    ),
                    subtitle: Text(
                      widget.farmName,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Plot Name',
                    hintText: 'Example: Plot 1',
                    prefixIcon: const Icon(
                      Icons.grid_view,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                  ),
                  validator: (String? value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Please enter plot name';
                    }

                    return null;
                  },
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
                    hintText: 'Enter plot area',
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
                      return 'Please enter plot area';
                    }

                    final double? area =
                    double.tryParse(
                      value.trim(),
                    );

                    if (area == null) {
                      return 'Enter a valid number';
                    }

                    if (area < 0) {
                      return 'Area cannot be negative';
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
                    hintText: 'Enter plot notes',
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
                    _saving ? null : _savePlot,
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
                          : 'Save Plot',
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