import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/core/components/auth_template.dart';
import 'package:atur_dompet/modules/dashboard/views/report_export_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  testWidgets('report export dialog presents PDF and Excel options', (
    tester,
  ) async {
    await initializeDateFormatting('id_ID');

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ReportExportDialog(transactions: [], savingsWalletIds: {}),
        ),
      ),
    );

    expect(find.text(Dictionary.report), findsOneWidget);
    expect(find.text(Dictionary.exportReportPDF), findsOneWidget);
    expect(find.text(Dictionary.exportReportExcel), findsOneWidget);
  });

  testWidgets('authentication template lays out on tablet width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: AuthTemplate(
          header: Text('Masuk'),
          child: Text('Form autentikasi'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(Dictionary.appTitle), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
