import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pocketly/app/routes/app_pages.dart';
import 'package:pocketly/app/routes/app_routes.dart';
import 'package:pocketly/app/theme/app_theme.dart';
import 'package:pocketly/services/hive_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi format tanggal Bahasa Indonesia & database lokal Hive
  await initializeDateFormatting('id_ID');
  await HiveService.init();

  runApp(const PocketlyApp());
}

class PocketlyApp extends StatelessWidget {
  const PocketlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Pocketly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.home,
      getPages: AppPages.pages,
    );
  }
}
