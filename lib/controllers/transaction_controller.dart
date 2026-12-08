import 'package:get/get.dart';
import 'package:pocketly/models/transaction_model.dart';
import 'package:pocketly/services/hive_service.dart';

/// Controller utama (MVC + GetX) untuk mengelola state transaksi & logika CRUD.
class TransactionController extends GetxController {
  /// Daftar seluruh transaksi (reaktif).
  final transactions = <TransactionModel>[].obs;

  /// Filter aktif di halaman Home: 'ALL', 'INCOME', atau 'EXPENSE'.
  final selectedFilter = 'ALL'.obs;

  @override
  void onInit() {
    super.onInit();
    loadTransactions();
  }

  /// Total seluruh pemasukan.
  double get totalIncome => transactions
      .where((tx) => tx.isIncome)
      .fold(0.0, (sum, tx) => sum + tx.amount);

  /// Total seluruh pengeluaran.
  double get totalExpense => transactions
      .where((tx) => !tx.isIncome)
      .fold(0.0, (sum, tx) => sum + tx.amount);

  /// Total saldo (pemasukan - pengeluaran).
  double get balance => totalIncome - totalExpense;

  /// Daftar transaksi sesuai filter yang dipilih di Home.
  List<TransactionModel> get filteredTransactions {
    if (selectedFilter.value == TransactionType.income) {
      return transactions.where((tx) => tx.isIncome).toList();
    }
    if (selectedFilter.value == TransactionType.expense) {
      return transactions.where((tx) => !tx.isIncome).toList();
    }
    return transactions.toList();
  }

  /// Memuat ulang semua transaksi dari Hive lalu mengurutkannya dari terbaru.
  void loadTransactions() {
    final data = HiveService.getAll();
    data.sort((a, b) {
      final dateCompare = b.date.compareTo(a.date);
      if (dateCompare != 0) return dateCompare;
      return b.id.compareTo(a.id);
    });
    transactions.assignAll(data);
  }

  /// Mengubah filter aktif.
  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  /// Mencari transaksi berdasarkan ID dari state yang ada.
  TransactionModel? findById(String id) {
    return transactions.firstWhereOrNull((tx) => tx.id == id) ??
        HiveService.getById(id);
  }

  /// Menambah transaksi baru ke Hive.
  Future<void> addTransaction({
    required String title,
    required double amount,
    required String type,
    required String category,
    required DateTime date,
    String note = '',
  }) async {
    final newTransaction = TransactionModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      amount: amount,
      type: type,
      category: category,
      date: date,
      note: note.trim(),
    );

    await HiveService.save(newTransaction);
    loadTransactions();
  }

  /// Memperbarui transaksi yang sudah ada di Hive.
  Future<void> updateTransaction(TransactionModel updated) async {
    await HiveService.save(updated);
    loadTransactions();
  }

  /// Menghapus transaksi dari Hive berdasarkan ID.
  Future<void> deleteTransaction(String id) async {
    await HiveService.delete(id);
    loadTransactions();
  }
}
