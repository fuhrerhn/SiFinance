import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tekber/features/home/presentation/home_page.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('Beranda menampilkan transaksi yang baru disimpan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();

    // Ringkasan mode demo langsung menampilkan contoh transaksi.
    expect(find.text('Transaksi Terakhir'), findsOneWidget);
    expect(find.text('-Rp 25.000'), findsOneWidget);

    // Catat pengeluaran baru dari Beranda.
    await tester.tap(find.text('Catat'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '123000');
    await tester.tap(find.text('Tentukan kategori'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluarga'));
    await tester.pump();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();

    // Tanpa membuka ulang aplikasi, Beranda sudah memuat transaksi terbaru.
    expect(find.text('Keluarga'), findsOneWidget);
    expect(find.text('-Rp 123.000'), findsOneWidget);
  });
}
