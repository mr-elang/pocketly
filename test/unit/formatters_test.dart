import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pocketly/app/utils/formatters.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('formatRupiah', () {
    test('memformat nominal ke format Rupiah tanpa desimal', () {
      expect(formatRupiah(25000), 'Rp 25.000');
      expect(formatRupiah(1500000), 'Rp 1.500.000');
    });

    test('memformat nol dan nominal negatif', () {
      expect(formatRupiah(0), 'Rp 0');
      expect(formatRupiah(-1500), contains('1.500'));
      expect(formatRupiah(-1500), startsWith('-'));
    });
  });

  group('formatDisplayDate', () {
    test('mengembalikan label untuk hari ini dan kemarin', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day, 23, 59);
      final yesterday = today.subtract(const Duration(days: 1));

      expect(formatDisplayDate(today), 'Hari ini');
      expect(formatDisplayDate(yesterday), 'Kemarin');
    });

    test('memformat tanggal lain dengan nama bulan Indonesia', () {
      expect(formatDisplayDate(DateTime(2026, 12, 8)), '8 Desember 2026');
    });
  });
}
