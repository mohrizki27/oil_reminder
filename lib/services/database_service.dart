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
      join(await getDatabasesPath(), 'oil_reminder.db',),
      version: 2,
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
            odometer_aktual INTEGER NOT NULL DEFAULT 0
          )''');
        await db.execute('''
          CREATE TABLE servis(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kendaraan_id INTEGER NOT NULL
              REFERENCES kendaraan(id) ON DELETE CASCADE,
            tanggal TEXT NOT NULL,
            km INTEGER NOT NULL,
            biaya INTEGER NOT NULL
          )''');
      },

    //   onUpgrade: (db, oldVersion, newVersion) async {
    //     if (oldVersion < 2) {
    //       await db.execute('''
    //   ALTER TABLE kendaraan
    //   ADD COLUMN odometer_aktual INTEGER NOT NULL DEFAULT 0
    // ''');
    //       // Ambil odometer dari riwayat servis terakhir
    //       // untuk mengisi data kendaraan lama.
    //       await db.execute('''
    //   UPDATE kendaraan
    //   SET odometer_aktual = COALESCE(
    //     (
    //       SELECT km
    //       FROM servis
    //       WHERE servis.kendaraan_id = kendaraan.id
    //       ORDER BY tanggal DESC, id DESC
    //       LIMIT 1
    //     ),
    //     0
    //   )
    // ''');
    //     }
    //   },
    );
  }

  /// Simpan kendaraan baru sekaligus catatan ganti oli terakhirnya.


Future<void> tambahKendaraan(
  Kendaraan k,
  DateTime tanggal,
  int km,
) async {
  final d = await db;

  // Periksa struktur tabel kendaraan
  final kolomKendaraan = await d.rawQuery(
    'PRAGMA table_info(kendaraan)',
  );

  final adaKmPerHari = kolomKendaraan.any(
    (c) => c['name'] == 'km_per_hari',
  );

  // Periksa struktur tabel servis
  final kolomServis = await d.rawQuery(
    'PRAGMA table_info(servis)',
  );

  final adaKolomOli = kolomServis.any(
    (c) => c['name'] == 'oli',
  );

  // Siapkan data kendaraan
  final dataKendaraan = k.toMap();

  if (adaKmPerHari) {
    dataKendaraan['km_per_hari'] = 0;
  }

  // Siapkan data servis
  final dataServis = Servis(
    kendaraanId: 0, // Akan diganti setelah insert kendaraan
    tanggal: tanggal,
    km: km,
  ).toMap();

  if (adaKolomOli) {
    dataServis['oli'] = '';
  }

  // Hanya menggunakan satu transaksi
  await d.transaction((txn) async {
    // Simpan kendaraan
    final id = await txn.insert(
      'kendaraan',
      dataKendaraan,
    );

    // Hubungkan riwayat servis dengan kendaraan
    dataServis['kendaraan_id'] = id;

    // Simpan riwayat servis
    await txn.insert(
      'servis',
      dataServis,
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
    await d.transaction((txn) async {
      final hasil = await txn.update(
        'kendaraan',
        {'odometer_aktual': s.km},
        where: 'id = ? AND odometer_aktual <= ?',
        whereArgs: [s.kendaraanId, s.km],
      );

      if (hasil == 0) {
        throw Exception(
          'Odometer servis tidak boleh lebih kecil '
          'dari odometer aktual.',
        );
      }

      await txn.insert('servis', s.toMap());
    });
  }

  Future<void> updateOdometer(int kendaraanId, int odometerBaru) async {
    final d = await db;

    final hasil = await d.update(
      'kendaraan',
      {'odometer_aktual': odometerBaru},
      where: 'id = ? AND odometer_aktual <= ?',
      whereArgs: [kendaraanId, odometerBaru],
    );

    if (hasil == 0) {
      throw Exception('Odometer tidak boleh lebih kecil dari data sebelumnya.');
    }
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
