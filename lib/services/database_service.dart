import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/jadwal.dart';
import '../models/kendaraan.dart';
import '../models/servis.dart';

class DatabaseService {
  DatabaseService._();
  static final instance = DatabaseService._();

  Future<Database>? _db;
  Future<Database> get db => _db ??= _buka();

  Future<Database> _buka() async {
    return openDatabase(
      join(await getDatabasesPath(), 'oil_reminder.db'),
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE kendaraan(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            plat TEXT NOT NULL,
            jenis TEXT NOT NULL,
            interval_km INTEGER NOT NULL,
            interval_hari INTEGER NOT NULL,
            km_per_hari INTEGER NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE servis(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kendaraan_id INTEGER NOT NULL
              REFERENCES kendaraan(id) ON DELETE CASCADE,
            tanggal TEXT NOT NULL,
            km INTEGER NOT NULL,
            oli TEXT NOT NULL,
            biaya INTEGER NOT NULL
          )''');
      },
    );
  }

  /// Simpan kendaraan baru sekaligus catatan ganti oli terakhirnya.
  Future<void> tambahKendaraan(
      Kendaraan k, DateTime tanggal, int km) async {
    final d = await db;
    await d.transaction((txn) async {
      final id = await txn.insert('kendaraan', k.toMap());
      await txn.insert(
        'servis',
        Servis(kendaraanId: id, tanggal: tanggal, km: km).toMap(),
      );
    });
  }

  Future<void> ubahKendaraan(Kendaraan k) async {
    final d = await db;
    await d.update('kendaraan', k.toMap(), where: 'id = ?', whereArgs: [k.id]);
  }

  Future<void> hapusKendaraan(int id) async {
    final d = await db;
    await d.delete('kendaraan', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> tambahServis(Servis s) async {
    final d = await db;
    await d.insert('servis', s.toMap());
  }

  /// Urut dari yang terbaru.
  Future<List<Servis>> riwayat(int kendaraanId) async {
    final d = await db;
    final rows = await d.query(
      'servis',
      where: 'kendaraan_id = ?',
      whereArgs: [kendaraanId],
      orderBy: 'tanggal DESC, id DESC',
    );
    return rows.map(Servis.fromMap).toList();
  }

  /// Daftar jadwal, yang paling mendesak di atas.
  Future<List<Jadwal>> semuaJadwal() async {
    final d = await db;
    final hasil = <Jadwal>[];
    for (final row in await d.query('kendaraan')) {
      final k = Kendaraan.fromMap(row);
      final r = await riwayat(k.id!);
      if (r.isNotEmpty) hasil.add(Jadwal(k, r.first));
    }
    hasil.sort((a, b) => a.jatuhTempo.compareTo(b.jatuhTempo));
    return hasil;
  }
}
