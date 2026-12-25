import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/jadwal.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tzdata.initializeTimeZones();
    final zona = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zona.identifier));

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  Future<void> mintaIzin() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// Hapus semua jadwal lama lalu buat ulang. Sederhana dan selalu sinkron.
  /// Catatan: iOS hanya menyimpan 64 notifikasi terjadwal.
  Future<void> jadwalkanUlang(List<Jadwal> daftar) async {
    await _plugin.cancelAll();
    for (final j in daftar) {
      final id = j.kendaraan.id!;
      final t = j.jatuhTempo;
      await _jadwalkan(
        id * 10,
        'Segera ganti oli ${j.kendaraan.nama}',
        'Kurang 7 hari lagi.',
        DateTime(t.year, t.month, t.day - 7, 9),
      );
      await _jadwalkan(
        id * 10 + 1,
        'Waktunya ganti oli ${j.kendaraan.nama}',
        'Jadwal ganti oli ${j.kendaraan.plat} jatuh hari ini.',
        t,
      );
    }
  }

  Future<void> _jadwalkan(
      int id, String judul, String isi, DateTime waktu) async {
    if (!waktu.isAfter(DateTime.now())) return; // waktu sudah lewat

    await _plugin.zonedSchedule(
      id: id,
      title: judul,
      body: isi,
      scheduledDate: tz.TZDateTime.from(waktu, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'ganti_oli',
          'Pengingat Ganti Oli',
          channelDescription: 'Pengingat jadwal ganti oli kendaraan',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      // Tidak perlu izin alarm presisi; jamnya bisa sedikit meleset.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}
