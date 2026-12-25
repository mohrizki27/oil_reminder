import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/jadwal.dart';
import '../models/servis.dart';
import '../providers/kendaraan_provider.dart';
import 'input.dart';

class ServisFormScreen extends StatefulWidget {
  const ServisFormScreen(this.jadwal, {super.key});
  final Jadwal jadwal;

  @override
  State<ServisFormScreen> createState() => _ServisFormScreenState();
}

class _ServisFormScreenState extends State<ServisFormScreen> {
  final _form = GlobalKey<FormState>();
  final _km = TextEditingController();
  final _oli = TextEditingController();
  final _biaya = TextEditingController(text: '0');
  DateTime _tanggal = DateTime.now();
  bool _menyimpan = false;

  @override
  void dispose() {
    _km.dispose();
    _oli.dispose();
    _biaya.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_menyimpan || !_form.currentState!.validate()) return;
    setState(() => _menyimpan = true);

    await context.read<KendaraanProvider>().gantiOli(
          Servis(
            kendaraanId: widget.jadwal.kendaraan.id!,
            tanggal: _tanggal,
            km: int.parse(_km.text),
            oli: _oli.text.trim(),
            biaya: int.parse(_biaya.text),
          ),
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ganti Oli ${widget.jadwal.kendaraan.nama}'),
      ),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PilihTanggal(
                label: 'Tanggal ganti oli',
                nilai: _tanggal,
                onChanged: (t) => setState(() => _tanggal = t),
              ),
              kolomAngka(_km, 'Odometer (km)',
                  min: widget.jadwal.terakhir.km),
              TextFormField(
                controller: _oli,
                decoration:
                    const InputDecoration(labelText: 'Jenis oli (opsional)'),
              ),
              kolomAngka(_biaya, 'Biaya (Rp)'),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _menyimpan ? null : _simpan,
                child: const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
