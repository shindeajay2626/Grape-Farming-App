import 'package:flutter/material.dart';

class DoseInput extends StatelessWidget {
  final TextEditingController controller;
  final String? label;
  final String? hint;
  final String? unit;

  const DoseInput({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType:
      const TextInputType.numberWithOptions(
        decimal: true,
      ),
      decoration: InputDecoration(
        labelText: label ?? 'Dose',
        hintText: hint ?? 'Enter dose',
        suffixText: unit,
        prefixIcon: const Icon(
          Icons.science,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      validator: (String? value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter dose';
        }

        final double? dose =
        double.tryParse(value.trim());

        if (dose == null) {
          return 'Enter a valid number';
        }

        if (dose <= 0) {
          return 'Dose must be greater than 0';
        }

        return null;
      },
    );
  }
}