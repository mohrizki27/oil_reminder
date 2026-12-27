class Servis {
  final int? id;
  final int kendaraanId;
  final DateTime tanggal;
  final int km;
  final int biaya;

  const Servis({
    this.id,
    required this.kendaraanId,
    required this.tanggal,
    required this.km,
    this.biaya = 0,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'kendaraan_id': kendaraanId,
        'tanggal': tanggal.toIso8601String(),
        'km': km,
        'biaya': biaya,
      };

  factory Servis.fromMap(Map<String, Object?> m) => Servis(
        id: m['id'] as int,
        kendaraanId: m['kendaraan_id'] as int,
        tanggal: DateTime.parse(m['tanggal'] as String),
        km: m['km'] as int,
        biaya: m['biaya'] as int,
      );
}
