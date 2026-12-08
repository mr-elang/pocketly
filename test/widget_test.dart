import 'package:flutter_test/flutter_test.dart';
import 'package:pocketly/app/utils/formatters.dart';
import 'package:pocketly/models/transaction_model.dart';

void main() {
  test('formatRupiah memformat nominal ke format Rupiah tanpa desimal', () {
    expect(formatRupiah(25000), 'Rp 25.000');
    expect(formatRupiah(1500000), 'Rp 1.500.000');
  });

  test('TransactionModel.isIncome mengembalikan nilai sesuai tipe', () {
    final incomeTx = TransactionModel(
      id: '1',
      title: 'Gaji',
      amount: 5000000,
      type: TransactionType.income,
      category: 'Gaji',
      date: DateTime(2026, 12, 8),
    );
    final expenseTx = incomeTx.copyWith(type: TransactionType.expense);

    expect(incomeTx.isIncome, isTrue);
    expect(expenseTx.isIncome, isFalse);
  });
}
