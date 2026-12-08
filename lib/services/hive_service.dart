import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:pocketly/models/transaction_model.dart';

/// Service khusus untuk mengelola database lokal Hive.
/// Semua operasi baca/tulis ke Box terpusat di sini agar Controller tetap bersih.
class HiveService {
  static const String _boxName = 'transactions_box';
  static late Box<TransactionModel> _box;

  /// Inisialisasi Hive, daftarkan TypeAdapter, lalu buka Box.
  /// Dipanggil sekali di `main()` sebelum `runApp()`.
  static Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TransactionModelAdapter());
    }

    _box = await Hive.openBox<TransactionModel>(_boxName);
  }

  /// Mengambil seluruh data transaksi dari Box.
  static List<TransactionModel> getAll() {
    return _box.values.toList();
  }

  /// Mengambil satu transaksi berdasarkan ID.
  static TransactionModel? getById(String id) {
    return _box.get(id);
  }

  /// Menyimpan transaksi baru atau memperbarui yang sudah ada (key = id).
  static Future<void> save(TransactionModel transaction) async {
    await _box.put(transaction.id, transaction);
  }

  /// Menghapus transaksi berdasarkan ID.
  static Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
