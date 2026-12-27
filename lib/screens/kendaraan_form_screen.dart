import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/kendaraan.dart';
import '../providers/kendaraan_provider.dart';
import 'input.dart';

class KendaraanFormScreen extends StatefulWidget {
  const KendaraanFormScreen({super.key, this.awal});
  final Kendaraan? awal; // null = tambah baru

  @override
  State<KendaraanFormScreen> createState() => _KendaraanFormScreenState();
}

class _KendaraanFormScreenState extends State<KendaraanFormScreen> {
  // Contoh nilai awal: (km, hari). Sesuaikan dengan buku manual.
  static const _bawaan = {
    JenisKendaraan.motor: (4000, 60),
    JenisKendaraan.mobil: (9000, 180),
  };

  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _plat = TextEditingController();
  final _intervalKm = TextEditingController();
  final _intervalHari = TextEditingController();
  final _odometerAwal = TextEditingController();
  final _kmTerakhir = TextEditingController();

  JenisKendaraan _jenis = JenisKendaraan.motor;
  DateTime _tanggal = DateTime.now();
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    final k = widget.awal;
    if (k == null) {
      _isiBawaan();
    } else {
      _jenis = k.jenis;
      _nama.text = k.nama;
      _plat.text = k.plat;
      _intervalKm.text = '${k.intervalKm}';
      _intervalHari.text = '${k.intervalHari}';
      _odometerAwal.text = '${k.odometerAktual}';
    }
  }

  void _isiBawaan() {
    final (km, hari) = _bawaan[_jenis]!;
    _intervalKm.text = '$km';
    _intervalHari.text = '$hari';
  }

  @override
  void dispose() {
    for (final c in [
      _nama,
      _plat,
      _intervalKm,
      _intervalHari,
      _odometerAwal,
      _kmTerakhir,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _simpan() async {
    // Mencegah penyimpanan berulang
    if (_menyimpan) return;

    // Validasi seluruh input
    if (!_form.currentState!.validate()) return;

    setState(() {
      _menyimpan = true;
    });

    try {
      final odometer = int.parse(_odometerAwal.text);

      // Membuat objek kendaraan
      final k = Kendaraan(
        id: widget.awal?.id,
        nama: _nama.text.trim(),
        plat: _plat.text.trim().toUpperCase(),
        jenis: _jenis,
        intervalKm: int.parse(_intervalKm.text),
        intervalHari: int.parse(_intervalHari.text),
        odometerAktual: widget.awal == null
            ? odometer
            : widget.awal!.odometerAktual,
      );

      // Mengakses Provider
      final p = context.read<KendaraanProvider>();

      // Tambah atau ubah kendaraan
      if (widget.awal == null) {
        await p.tambah(k, _tanggal, odometer);
      } else {
        await p.ubah(k);
      }

      if (!mounted) return;

      // Pesan berhasil
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kendaraan berhasil disimpan'),
          backgroundColor: Colors.green,
        ),
      );

      // Kembali ke halaman sebelumnya
      Navigator.pop(context);
    } catch (e, stackTrace) {
      // Menampilkan error di Debug Console
      debugPrint('ERROR SIMPAN KENDARAAN: $e');
      debugPrint('$stackTrace');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan kendaraan: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      // Mengembalikan status tombol
      if (mounted) {
        setState(() {
          _menyimpan = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final baru = widget.awal == null;
    return Scaffold(
      appBar: AppBar(title: Text(baru ? 'Tambah Kendaraan' : 'Ubah Kendaraan')),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<JenisKendaraan>(
                segments: const [
                  ButtonSegment(
                    value: JenisKendaraan.motor,
                    label: Text('Motor'),
                    icon: Icon(Icons.two_wheeler),
                  ),
                  ButtonSegment(
                    value: JenisKendaraan.mobil,
                    label: Text('Mobil'),
                    icon: Icon(Icons.directions_car),
                  ),
                ],
                selected: {_jenis},
                onSelectionChanged: (s) => setState(() {
                  _jenis = s.first;
                  if (baru) _isiBawaan();
                }),
              ),
              kolomTeks(_nama, 'Nama kendaraan'),
              kolomTeks(_plat, 'Plat nomor'),
              kolomAngka(_intervalKm, 'Interval ganti oli (km)', min: 1),
              kolomAngka(_intervalHari, 'Interval ganti oli (hari)', min: 1),

              if (baru) ...[
                PilihTanggal(
                  label: 'Terakhir ganti oli',
                  nilai: _tanggal,
                  onChanged: (t) => setState(() => _tanggal = t),
                ),

                kolomAngka(_odometerAwal, 'Odometer saat ini (km)'),
              ],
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
