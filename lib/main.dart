import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'providers/kendaraan_provider.dart';
import 'screens/home_screen.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await NotificationService.instance.init();

  runApp(
    ChangeNotifierProvider(
      create: (_) => KendaraanProvider(),
      child: const OilReminderApp(),
    ),
  );
}

class OilReminderApp extends StatefulWidget {
  const OilReminderApp({super.key});

  @override
  State<OilReminderApp> createState() => _OilReminderAppState();
}

class _OilReminderAppState extends State<OilReminderApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<KendaraanProvider>();
      await NotificationService.instance.mintaIzin();
      await provider.muat();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pengingat Ganti Oli',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const HomeScreen(),
    );
  }
}
