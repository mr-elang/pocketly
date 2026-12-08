import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';

/// Konstanta tipe transaksi yang valid.
class TransactionType {
  static const String income = 'INCOME';
  static const String expense = 'EXPENSE';
}

/// Daftar kategori bawaan berdasarkan tipe transaksi.
class TransactionCategories {
  static const List<String> expense = [
    'Makanan',
    'Transportasi',
    'Belanja',
    'Tagihan',
    'Hiburan',
    'Kesehatan',
    'Lainnya',
  ];

  static const List<String> income = [
    'Gaji',
    'Bonus',
    'Uang Saku',
    'Hadiah',
    'Lainnya',
  ];

  /// Mengembalikan ikon yang sesuai untuk setiap kategori.
  static IconData iconFor(String category) {
    switch (category) {
      case 'Makanan':
        return Icons.restaurant_rounded;
      case 'Transportasi':
        return Icons.directions_car_rounded;
      case 'Belanja':
        return Icons.shopping_bag_rounded;
      case 'Tagihan':
        return Icons.receipt_long_rounded;
      case 'Hiburan':
        return Icons.movie_rounded;
      case 'Kesehatan':
        return Icons.favorite_rounded;
      case 'Gaji':
        return Icons.payments_rounded;
      case 'Bonus':
        return Icons.star_rounded;
      case 'Uang Saku':
        return Icons.account_balance_wallet_rounded;
      case 'Hadiah':
        return Icons.card_giftcard_rounded;
      default:
        return Icons.category_rounded;
    }
  }
}

/// Model utama untuk satu data transaksi keuangan.
class TransactionModel {
  final String id;
  final String title;
  final double amount;
  final String type; // 'INCOME' atau 'EXPENSE'
  final String category;
  final DateTime date;
  final String note;

  const TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note = '',
  });

  bool get isIncome => type == TransactionType.income;

  TransactionModel copyWith({
    String? id,
    String? title,
    double? amount,
    String? type,
    String? category,
    DateTime? date,
    String? note,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }
}

/// TypeAdapter manual agar Hive bisa menyimpan & membaca [TransactionModel]
/// langsung dalam format biner tanpa perlu code generator (build_runner).
class TransactionModelAdapter extends TypeAdapter<TransactionModel> {
  @override
  final int typeId = 0;

  @override
  TransactionModel read(BinaryReader reader) {
    final id = reader.readString();
    final title = reader.readString();
    final amount = reader.readDouble();
    final type = reader.readString();
    final category = reader.readString();
    final dateMillis = reader.readInt();
    final note = reader.readString();

    return TransactionModel(
      id: id,
      title: title,
      amount: amount,
      type: type,
      category: category,
      date: DateTime.fromMillisecondsSinceEpoch(dateMillis),
      note: note,
    );
  }

  @override
  void write(BinaryWriter writer, TransactionModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.title);
    writer.writeDouble(obj.amount);
    writer.writeString(obj.type);
    writer.writeString(obj.category);
    writer.writeInt(obj.date.millisecondsSinceEpoch);
    writer.writeString(obj.note);
  }
}
