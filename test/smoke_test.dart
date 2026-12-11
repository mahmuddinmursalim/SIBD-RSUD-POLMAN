import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sibd_rsud_polman/core/auth_service.dart';
import 'package:sibd_rsud_polman/main.dart';
import 'package:sibd_rsud_polman/pages/app_shell.dart';
import 'package:sibd_rsud_polman/pages/search_page.dart';

void main() {
  testWidgets('alur login dan navigasi halaman utama', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    await AuthService.instance.init();

    await tester.pumpWidget(const SibdApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Selamat datang kembali'), findsOneWidget);

    final fillButton = find.text('Isi otomatis');
    await tester.ensureVisible(fillButton);
    await tester.tap(fillButton);
    await tester.pump();

    final loginButton = find.widgetWithText(FilledButton, 'Masuk');
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(AppShell), findsOneWidget);

    await tester.tap(find.text('Stok Darah').first);
    await tester.pumpAndSettle();
    expect(find.text('Perbarui Stok'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Pendonor').first);
    await tester.pumpAndSettle();
    expect(find.text('Tambah Pendonor'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Permintaan').first);
    await tester.pumpAndSettle();
    expect(find.text('Buat Permintaan'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Buat Permintaan'));
    await tester.pumpAndSettle();
    expect(find.text('Buat Permintaan Darah'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.widgetWithText(TextButton, 'Batal'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final navSearch = find.byType(TextField).first;
    await tester.enterText(navSearch, 'O+');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SearchPage), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
  });
}
