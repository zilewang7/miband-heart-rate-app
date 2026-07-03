import 'package:flutter/material.dart';

/// Text field bound to a string getter/setter on a mutable config object.
class ConfigTextField extends StatelessWidget {
  final String label;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final String? hint;
  final bool obscure;

  const ConfigTextField({
    super.key,
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.hint,
    this.obscure = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        initialValue: initialValue,
        obscureText: obscure,
        decoration: InputDecoration(labelText: label, hintText: hint, border: const OutlineInputBorder()),
        onChanged: onChanged,
      ),
    );
  }
}

/// Int field: keeps the previous value when the input does not parse.
class ConfigIntField extends StatelessWidget {
  final String label;
  final int initialValue;
  final ValueChanged<int> onChanged;
  final String? hint;

  const ConfigIntField({
    super.key,
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        initialValue: initialValue.toString(),
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label, hintText: hint, border: const OutlineInputBorder()),
        onChanged: (text) {
          final value = int.tryParse(text);
          if (value != null) {
            onChanged(value);
          }
        },
      ),
    );
  }
}
