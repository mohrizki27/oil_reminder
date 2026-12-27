import 'package:flutter/foundation.dart';

import '../models/jadwal.dart';
import '../models/kendaraan.dart';
import '../models/servis.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class KendaraanProvider extends ChangeNotifier {
  final _db = DatabaseService.instance;

  List<Jadwal> daftar = [];
  bool memuat = true;

  Future<void> muat() async {
    daftar = await _db.semuaJadwal();
    memuat = false;
    notifyListeners();
    await NotificationService.instance.jadwalkanUlang(daftar);
  }

  Future<void> tambah(Kendaraan k, DateTime tanggal, int km) async {
    await _db.tambahKendaraan(k, tanggal, km);
    await muat();
  }

  Future<void> ubah(Kendaraan k) async {
    await _db.ubahKendaraan(k);
    await muat();
  }

  Future<void> hapus(int id) async {
    await _db.hapusKendaraan(id);
    await muat();
  }

  Future<void> updateOdometer(int kendaraanId, int odometerBaru) async {
    await _db.updateOdometer(kendaraanId, odometerBaru);

    await muat();
  }

  Future<void> gantiOli(Servis s) async {
    await _db.tambahServis(s);
    await muat();
  }
}
