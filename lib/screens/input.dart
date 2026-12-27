import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Kolom teks wajib diisi.
Widget kolomTeks(TextEditingController c, String label) => TextFormField(
      controller: c,
      decoration: InputDecoration(labelText: label),
      validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
    );

/// Kolom angka bulat dengan batas minimum.
Widget kolomAngka(TextEditingController c, String label, {int min = 0}) =>
    TextFormField(
      controller: c,
      decoration: InputDecoration(labelText: label),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (v) {
        final n = int.tryParse(v ?? '');
        return (n == null || n < min) ? 'Isi angka minimal $min' : null;
      },
    );

class PilihTanggal extends StatelessWidget {
  const PilihTanggal({
    super.key,
    required this.label,
    required this.nilai,
    required this.onChanged,
  });

  final String label;
  final DateTime nilai;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label),
        subtitle: Text(DateFormat('d MMMM yyyy', 'id_ID').format(nilai)),
        trailing: const Icon(Icons.calendar_today),
        onTap: () async {
          final hasil = await showDatePicker(
            context: context,
            initialDate: nilai,
            firstDate: DateTime(2000),
            lastDate: DateTime.now(),
          );
          if (hasil != null) onChanged(hasil);
        },
      );
}
