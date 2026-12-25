enum JenisKendaraan { motor, mobil }

class Kendaraan {
  final int? id;
  final String nama;
  final String plat;
  final JenisKendaraan jenis;
  final int intervalKm;
  final int intervalHari;
  final int kmPerHari; // harus > 0

  const Kendaraan({
    this.id,
    required this.nama,
    required this.plat,
    required this.jenis,
    required this.intervalKm,
    required this.intervalHari,
    required this.kmPerHari,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'nama': nama,
        'plat': plat,
        'jenis': jenis.name,
        'interval_km': intervalKm,
        'interval_hari': intervalHari,
        'km_per_hari': kmPerHari,
      };

  factory Kendaraan.fromMap(Map<String, Object?> m) => Kendaraan(
        id: m['id'] as int,
        nama: m['nama'] as String,
        plat: m['plat'] as String,
        jenis: JenisKendaraan.values.byName(m['jenis'] as String),
        intervalKm: m['interval_km'] as int,
        intervalHari: m['interval_hari'] as int,
        kmPerHari: m['km_per_hari'] as int,
      );
}
