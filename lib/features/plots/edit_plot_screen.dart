import 'package:flutter/material.dart';

import '../../models/plot_model.dart';
import '../../repositories/plot_repository.dart';

class EditPlotScreen extends StatefulWidget {
  final PlotModel plot;
  final String farmName;

  const EditPlotScreen({
    super.key,
    required this.plot,
    required this.farmName,
  });

  @override
  State<EditPlotScreen> createState() =>
      _EditPlotScreenState();
}

class _EditPlotScreenState
    extends State<EditPlotScreen> {
  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  final PlotRepository _repository =
      PlotRepository.instance;

  late final TextEditingController _nameController;
  late final TextEditingController _areaController;
  late final TextEditingController _notesController;

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.plot.name,
    );

    _areaController = TextEditingController(
      text: _formatArea(widget.plot.area),
    );

    _notesController = TextEditingController(
      text: widget.plot.notes ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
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

  Future<void> _updatePlot() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final double? area = double.tryParse(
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

    if (widget.plot.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Plot ID is missing',
          ),
        ),
      );

      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final PlotModel updatedPlot =
      widget.plot.copyWith(
        name: _nameController.text.trim(),
        area: area,
        notes: _notesController.text.trim(),
      );

      await _repository.update(
        updatedPlot,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Plot updated successfully',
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
            'Failed to update plot: $e',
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
          'Edit Plot',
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
                    hintText: 'Enter plot name',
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
                    _saving ? null : _updatePlot,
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
                          : 'Update Plot',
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