import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pocketly/app/routes/app_routes.dart';
import 'package:pocketly/app/theme/app_theme.dart';
import 'package:pocketly/app/utils/formatters.dart';
import 'package:pocketly/controllers/transaction_controller.dart';
import 'package:pocketly/models/transaction_model.dart';

/// Halaman detail untuk satu transaksi, lengkap dengan aksi Edit & Hapus.
class TransactionDetailView extends GetView<TransactionController> {
  const TransactionDetailView({super.key});

  void _confirmDelete(BuildContext context, TransactionModel tx) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Transaksi'),
        content: Text('Yakin ingin menghapus "${tx.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await controller.deleteTransaction(tx.id);
              Get.back();
              Get.snackbar(
                'Terhapus',
                'Transaksi berhasil dihapus.',
                snackPosition: SnackPosition.BOTTOM,
                margin: const EdgeInsets.all(16),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final txId = Get.arguments as String;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Transaksi'),
      ),
      body: Obx(() {
        final tx = controller.findById(txId);

        if (tx == null) {
          return const Center(
            child: Text('Data transaksi tidak ditemukan.'),
          );
        }

        final isIncome = tx.isIncome;
        final accentColor = isIncome ? AppTheme.income : AppTheme.expense;
        final prefix = isIncome ? '+ ' : '- ';

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Kartu Header (Ikon, Judul, Nominal)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          TransactionCategories.iconFor(tx.category),
                          color: accentColor,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        tx.title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$prefix${formatRupiah(tx.amount)}',
                        style: TextStyle(
                          color: accentColor,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Kartu Informasi Detail
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _DetailRow(
                        icon: Icons.swap_vert_rounded,
                        label: 'Tipe',
                        value: isIncome ? 'Pemasukan' : 'Pengeluaran',
                      ),
                      const Divider(height: 24),
                      _DetailRow(
                        icon: Icons.category_outlined,
                        label: 'Kategori',
                        value: tx.category,
                      ),
                      const Divider(height: 24),
                      _DetailRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Tanggal',
                        value: formatDisplayDate(tx.date),
                      ),
                      if (tx.note.isNotEmpty) ...[
                        const Divider(height: 24),
                        _DetailRow(
                          icon: Icons.notes_rounded,
                          label: 'Catatan',
                          value: tx.note,
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // Tombol Aksi (Hapus & Edit)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmDelete(context, tx),
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Hapus'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        foregroundColor: Theme.of(context).colorScheme.error,
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.error,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => Get.toNamed(
                        AppRoutes.form,
                        arguments: tx,
                      ),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final mutedColor = Theme.of(context).colorScheme.onSurfaceVariant;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: mutedColor),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(color: mutedColor, fontSize: 14),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}
