import 'package:atur_dompet/core/services/home_widget_service.dart';
import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/route.dart';
import 'package:atur_dompet/core/repositories/auth_repository.dart';
import 'package:atur_dompet/core/services/notification_service.dart';
import 'package:atur_dompet/modules/auth/controller/auth_controller.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://qcbkjsvinecykjmonjya.supabase.co',
    publishableKey: 'sb_publishable_7-UCT39pkdfpLlisl-d_UA_XB3RaohI',
  );

  try {
    await NotificationService.instance.init();
  } catch (e) {
    debugPrint('Init notifikasi gagal: $e');
  }

  await HomeWidgetService.init();

  final authRepo = Get.put(AuthRepository());
  Get.put(AuthController(authRepo), permanent: true);

  await initializeDateFormatting('id_ID', null).then((_) {
    runApp(const MyApp());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: Dictionary.appTitle,
      theme: AppTheme.lightTheme,
      initialRoute: RouteNames.initial,
      getPages: Routes.pages,
      debugShowCheckedModeBanner: false,
    );
  }
}
