import 'package:flutter/material.dart';

class WaterQuantityInput extends StatelessWidget {
  final TextEditingController controller;
  final String? label;
  final String? hint;
  final String? unit;

  const WaterQuantityInput({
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
        labelText:
        label ?? 'Water Quantity',
        hintText:
        hint ?? 'Enter water quantity',
        suffixText: unit ?? 'Litres',
        prefixIcon: const Icon(
          Icons.water_drop,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      validator: (String? value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter water quantity';
        }

        final double? water =
        double.tryParse(value.trim());

        if (water == null) {
          return 'Enter a valid number';
        }

        if (water <= 0) {
          return 'Water quantity must be greater than 0';
        }

        return null;
      },
    );
  }
}