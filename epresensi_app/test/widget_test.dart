import 'package:flutter_test/flutter_test.dart';
import 'package:epresensi_app/main.dart'; // Pastikan path ini sesuai nama projectmu

void main() {
  testWidgets('Aplikasi berjalan tanpa crash', (WidgetTester tester) async {
    // Membangun aplikasi kita
    await tester.pumpWidget(const EPresensiApp());

    // Memastikan widget EPresensiApp berhasil dimuat
    expect(find.byType(EPresensiApp), findsOneWidget);
  });
}