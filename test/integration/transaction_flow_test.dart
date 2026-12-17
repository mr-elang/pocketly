import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pocketly/main.dart';
import 'package:pocketly/services/hive_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pengguna dapat menambah, mengedit, dan menghapus transaksi', (
    tester,
  ) async {
    await initializeDateFormatting('id_ID');
    await HiveService.init();
    for (final transaction in HiveService.getAll()) {
      await HiveService.delete(transaction.id);
    }

    await tester.pumpWidget(const PocketlyApp());
    await tester.pumpAndSettle();

    expect(find.text('Belum ada transaksi'), findsOneWidget);

    await tester.tap(find.byTooltip('Tambah Transaksi'));
    await tester.pumpAndSettle();

    expect(find.text('Tambah Transaksi'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Makan Siang');
    await tester.enterText(find.byType(TextFormField).at(1), '25000');
    await tester.enterText(find.byType(TextFormField).at(2), 'Makan bersama');
    await tester.ensureVisible(find.text('Simpan Transaksi'));
    await tester.tap(find.text('Simpan Transaksi'));
    await tester.pumpAndSettle();

    expect(find.text('Makan Siang'), findsOneWidget);
    expect(find.text('1 data'), findsOneWidget);
    expect(find.text('Rp 25.000'), findsOneWidget);

    await tester.tap(find.text('Makan Siang'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Transaksi'), findsOneWidget);
    expect(find.text('Makan bersama'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Makan Malam');
    await tester.ensureVisible(find.text('Perbarui Transaksi'));
    await tester.tap(find.text('Perbarui Transaksi'));
    await tester.pumpAndSettle();

    expect(find.text('Makan Malam'), findsOneWidget);
    expect(find.text('Makan Siang'), findsNothing);

    await tester.tap(find.text('Makan Malam'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Hapus Transaksi'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada transaksi'), findsOneWidget);
    expect(find.text('0 data'), findsOneWidget);
  });
}
