import 'package:flutter/material.dart';

/// R24: a readOnly field that opens showDatePicker. Validated like any field.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.validator,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final FormFieldValidator<DateTime> validator;

  @override
  Widget build(BuildContext context) {
    final date = value;
    return TextFormField(
      // The key makes the field show the new date when the value changes.
      key: ValueKey(date),
      readOnly: true,
      initialValue: date == null
          ? ''
          : MaterialLocalizations.of(context).formatMediumDate(date),
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_today),
      ),
      validator: (_) => validator(value),
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? now,
          firstDate: DateTime(now.year - 1),
          lastDate: DateTime(now.year + 5),
        );
        if (picked != null) onChanged(picked);
      },
    );
  }
}
