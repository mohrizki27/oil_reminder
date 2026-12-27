import 'dart:math';

import 'kendaraan.dart';
import 'servis.dart';

class Jadwal {
  final Kendaraan kendaraan;
  final Servis terakhir;

  const Jadwal(this.kendaraan, this.terakhir);

  int get targetOdometer => terakhir.km + kendaraan.intervalKm;
  int get sisaKm => targetOdometer - kendaraan.odometerAktual;

  DateTime get jatuhTempo {
    final t = terakhir.tanggal;

    return DateTime(t.year, t.month, t.day + kendaraan.intervalHari, 9);
  }

  int get sisaHari => _selisihHari(DateTime.now(), jatuhTempo);

  bool get perluGantiOli => sisaKm <= 0 || sisaHari <= 0;

  static int _selisihHari(DateTime a, DateTime b) => DateTime.utc(
    b.year,
    b.month,
    b.day,
  ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
}
// import 'dart:math';

// import 'kendaraan.dart';
// import 'servis.dart';

// /// Gabungan kendaraan + servis terakhir, beserta perhitungan jadwalnya.
// class Jadwal {
//   final Kendaraan kendaraan;
//   final Servis terakhir;

//   const Jadwal(this.kendaraan, this.terakhir);

//   /// Mana yang lebih dulu tercapai: jarak atau waktu.
//   DateTime get jatuhTempo {
//     final hariDariKm = kendaraan.intervalKm ~/ kendaraan.kmPerHari;
//     final hari = min(hariDariKm, kendaraan.intervalHari);
//     final t = terakhir.tanggal;
//     return DateTime(t.year, t.month, t.day + hari, 9);
//   }

//   /// Negatif berarti sudah terlambat.
//   int get sisaHari => _selisihHari(DateTime.now(), jatuhTempo);

//   /// Perkiraan, dihitung dari rata-rata km per hari.
//   int get sisaKm {
//     final hariBerlalu = _selisihHari(terakhir.tanggal, DateTime.now());
//     return kendaraan.intervalKm - hariBerlalu * kendaraan.kmPerHari;
//   }

//   static int _selisihHari(DateTime a, DateTime b) =>
//       DateTime.utc(b.year, b.month, b.day)
//           .difference(DateTime.utc(a.year, a.month, a.day))
//           .inDays;
// }
