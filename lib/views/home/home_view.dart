import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pocketly/app/routes/app_routes.dart';
import 'package:pocketly/controllers/transaction_controller.dart';
import 'package:pocketly/models/transaction_model.dart';
import 'package:pocketly/views/widgets/summary_card.dart';
import 'package:pocketly/views/widgets/transaction_tile.dart';

/// Halaman utama aplikasi Pocketly.
/// Menggunakan [GetView] agar langsung terhubung ke [TransactionController].
class HomeView extends GetView<TransactionController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              Icons.account_balance_wallet_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text('Pocketly'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Mode Terang' : 'Mode Gelap',
            onPressed: () {
              Get.changeThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);
            },
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah Transaksi',
        onPressed: () => Get.toNamed(AppRoutes.form),
        child: const Icon(Icons.add_rounded),
      ),
      body: Obx(() {
        final items = controller.filteredTransactions;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            // 1. Kartu Ringkasan Keuangan
            SummaryCard(
              balance: controller.balance,
              totalIncome: controller.totalIncome,
              totalExpense: controller.totalExpense,
            ),
            const SizedBox(height: 20),

            // 2. Filter Tipe Transaksi
            Row(
              children: [
                _FilterChipItem(
                  label: 'Semua',
                  selected: controller.selectedFilter.value == 'ALL',
                  onSelected: () => controller.setFilter('ALL'),
                ),
                const SizedBox(width: 8),
                _FilterChipItem(
                  label: 'Pemasukan',
                  selected:
                      controller.selectedFilter.value == TransactionType.income,
                  onSelected: () =>
                      controller.setFilter(TransactionType.income),
                ),
                const SizedBox(width: 8),
                _FilterChipItem(
                  label: 'Pengeluaran',
                  selected: controller.selectedFilter.value ==
                      TransactionType.expense,
                  onSelected: () =>
                      controller.setFilter(TransactionType.expense),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 3. Header Daftar Transaksi
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Riwayat Transaksi',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  '${items.length} data',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 4. Daftar Transaksi atau Empty State
            if (items.isEmpty)
              _EmptyState(isFiltered: controller.selectedFilter.value != 'ALL')
            else
              ...items.map(
                (tx) => TransactionTile(
                  transaction: tx,
                  onTap: () => Get.toNamed(
                    AppRoutes.detail,
                    arguments: tx.id,
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isFiltered;

  const _EmptyState({required this.isFiltered});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 56,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            isFiltered
                ? 'Tidak ada transaksi pada filter ini'
                : 'Belum ada transaksi',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tekan tombol + di kanan bawah untuk mencatat transaksi baru.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}
