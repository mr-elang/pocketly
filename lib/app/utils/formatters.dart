import 'package:intl/intl.dart';

/// Mengubah angka double menjadi format Rupiah, mis. 25000 -> "Rp 25.000".
String formatRupiah(double amount) {
  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  return formatter.format(amount);
}

/// Mengubah [DateTime] menjadi label tanggal yang ramah dibaca:
/// "Hari ini", "Kemarin", atau "8 Desember 2026".
String formatDisplayDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final target = DateTime(date.year, date.month, date.day);

  if (target == today) return 'Hari ini';
  if (target == yesterday) return 'Kemarin';

  return DateFormat('d MMMM yyyy', 'id_ID').format(date);
}
