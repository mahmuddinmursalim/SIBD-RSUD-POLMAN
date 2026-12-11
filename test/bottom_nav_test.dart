import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sibd_rsud_polman/core/auth_service.dart';
import 'package:sibd_rsud_polman/main.dart';
import 'package:sibd_rsud_polman/pages/search_page.dart';
import 'package:sibd_rsud_polman/widgets/bottom_nav.dart';

void main() {
  testWidgets('bottom navigation berpindah halaman dan aman di layar kecil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 820);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    await AuthService.instance.init();

    await tester.pumpWidget(const SibdApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Isi otomatis'));
    await tester.pump();
    final loginButton = find.widgetWithText(FilledButton, 'Masuk');
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(AppBottomNavBar), findsOneWidget);

    Finder bottomLabel(String label) => find.descendant(
          of: find.byType(AppBottomNavBar),
          matching: find.text(label),
        );

    await tester.tap(bottomLabel('Pendonor'));
    await tester.pumpAndSettle();
    expect(find.text('Tambah Pendonor'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(bottomLabel('Pencarian'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchPage), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Layar lebih sempit: label bottom nav tidak boleh overflow.
    tester.view.physicalSize = const Size(680, 900);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(AppBottomNavBar), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}
