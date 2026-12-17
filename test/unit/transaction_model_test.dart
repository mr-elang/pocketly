import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketly/models/transaction_model.dart';

void main() {
  group('TransactionModel', () {
    final income = TransactionModel(
      id: '1',
      title: 'Gaji',
      amount: 5000000,
      type: TransactionType.income,
      category: 'Gaji',
      date: DateTime(2026, 12, 8),
      note: 'Gaji bulanan',
    );

    test('isIncome mencerminkan tipe transaksi', () {
      final expense = income.copyWith(type: TransactionType.expense);

      expect(income.isIncome, isTrue);
      expect(expense.isIncome, isFalse);
    });

    test(
      'copyWith mengganti properti yang diberikan dan mempertahankan sisanya',
      () {
        final updated = income.copyWith(
          title: 'Bonus',
          amount: 750000,
          note: 'Bonus akhir tahun',
        );

        expect(updated.title, 'Bonus');
        expect(updated.amount, 750000);
        expect(updated.note, 'Bonus akhir tahun');
        expect(updated.id, income.id);
        expect(updated.type, income.type);
        expect(updated.category, income.category);
        expect(updated.date, income.date);
      },
    );

    test('copyWith tanpa argumen menghasilkan nilai yang sama', () {
      final copy = income.copyWith();

      expect(copy.id, income.id);
      expect(copy.title, income.title);
      expect(copy.amount, income.amount);
      expect(copy.type, income.type);
      expect(copy.category, income.category);
      expect(copy.date, income.date);
      expect(copy.note, income.note);
    });
  });

  group('TransactionCategories', () {
    test('mengembalikan ikon yang sesuai untuk kategori yang dikenal', () {
      expect(
        TransactionCategories.iconFor('Makanan'),
        Icons.restaurant_rounded,
      );
      expect(TransactionCategories.iconFor('Gaji'), Icons.payments_rounded);
    });

    test('menggunakan ikon umum untuk kategori yang tidak dikenal', () {
      expect(
        TransactionCategories.iconFor('Kategori baru'),
        Icons.category_rounded,
      );
    });
  });
}
