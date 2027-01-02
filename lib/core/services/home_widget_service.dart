import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/config/utils/route.dart';
import 'package:atur_dompet/modules/dashboard/controllers/home_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';

class HomeWidgetService {
  static const _provider = 'com.salsabilafnp.atur_dompet.DompetWidgetProvider';
  static Uri? _pending;
  static bool _listening = false;

  static bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Panggil sekali dari main().
  static Future<void> init() async {
    if (!_supported || _listening) return;
    _listening = true;
    HomeWidget.widgetClicked.listen((uri) {
      _pending = uri;
      debugPrint('Widget diklik: $uri');
      // Kalau home belum siap, dibuka nanti oleh openPending().
      if (Get.isRegistered<HomeController>()) openPending();
    });
    _pending = await HomeWidget.initiallyLaunchedFromHomeWidget();
  }

  static void openPending() {
    final uri = _pending;
    _pending = null;
    if (uri?.host == 'add-transaction' &&
        Get.currentRoute != RouteNames.addTransaction) {
      Get.toNamed(RouteNames.addTransaction);
    }
  }

  static Future<void> update({
    required double main,
    required double savings,
    required double income,
    required double expense,
  }) {
    final money = FormatHelper.currencyFormatter;
    return _save({
      'main': money.format(main),
      'savings': money.format(savings),
      'income': '+ ${money.format(income)}',
      'expense': '- ${money.format(expense)}',
      'month': DateFormat('MMMM yyyy', 'id_ID').format(DateTime.now()),
    });
  }

  /// Hapus data dari widget saat logout.
  static Future<void> clear() =>
      _save({'main': null, 'savings': null, 'income': null, 'expense': null, 'month': null});

  static Future<void> _save(Map<String, String?> data) async {
    if (!_supported) return;
    try {
      for (final e in data.entries) {
        await HomeWidget.saveWidgetData<String>(e.key, e.value);
      }
      await HomeWidget.updateWidget(qualifiedAndroidName: _provider);
      debugPrint('Widget diperbarui (${data.length} nilai)');
    } catch (e) {
      debugPrint('Update widget gagal: $e');
    }
  }
}
