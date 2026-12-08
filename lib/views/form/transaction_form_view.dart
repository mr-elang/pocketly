import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pocketly/app/utils/formatters.dart';
import 'package:pocketly/controllers/transaction_controller.dart';
import 'package:pocketly/models/transaction_model.dart';

/// Halaman Form untuk Tambah sekaligus Edit transaksi.
/// Jika `Get.arguments` berisi [TransactionModel], form otomatis masuk mode Edit.
class TransactionFormView extends StatefulWidget {
  const TransactionFormView({super.key});

  @override
  State<TransactionFormView> createState() => _TransactionFormViewState();
}

class _TransactionFormViewState extends State<TransactionFormView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  final _controller = Get.find<TransactionController>();

  TransactionModel? _editingTx;
  String _selectedType = TransactionType.expense;
  late String _selectedCategory;
  DateTime _selectedDate = DateTime.now();

  bool get _isEditMode => _editingTx != null;

  List<String> get _categories => _selectedType == TransactionType.income
      ? TransactionCategories.income
      : TransactionCategories.expense;

  @override
  void initState() {
    super.initState();

    // Cek apakah halaman dibuka dalam mode Edit
    if (Get.arguments is TransactionModel) {
      _editingTx = Get.arguments as TransactionModel;
      _titleController.text = _editingTx!.title;
      _amountController.text = _editingTx!.amount.toStringAsFixed(0);
      _noteController.text = _editingTx!.note;
      _selectedType = _editingTx!.type;
      _selectedCategory = _editingTx!.category;
      _selectedDate = _editingTx!.date;
    } else {
      _selectedCategory = TransactionCategories.expense.first;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountController.text.trim());

    if (_isEditMode) {
      final updated = _editingTx!.copyWith(
        title: _titleController.text.trim(),
        amount: amount,
        type: _selectedType,
        category: _selectedCategory,
        date: _selectedDate,
        note: _noteController.text.trim(),
      );
      await _controller.updateTransaction(updated);
      Get.back();
      Get.snackbar(
        'Berhasil',
        'Transaksi berhasil diperbarui.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } else {
      await _controller.addTransaction(
        title: _titleController.text,
        amount: amount,
        type: _selectedType,
        category: _selectedCategory,
        date: _selectedDate,
        note: _noteController.text,
      );
      Get.back();
      Get.snackbar(
        'Berhasil',
        'Transaksi baru berhasil disimpan.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Transaksi' : 'Tambah Transaksi'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 1. Pemilih Tipe Transaksi (Pengeluaran / Pemasukan)
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text('Pengeluaran'),
                  icon: Icon(Icons.arrow_upward_rounded),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text('Pemasukan'),
                  icon: Icon(Icons.arrow_downward_rounded),
                ),
              ],
              selected: {_selectedType},
              onSelectionChanged: (selection) {
                setState(() {
                  _selectedType = selection.first;
                  _selectedCategory = _categories.first;
                });
              },
            ),
            const SizedBox(height: 20),

            // 2. Judul Transaksi
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Judul Transaksi',
                hintText: 'mis. Makan Siang, Gaji Bulanan',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Judul transaksi tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // 3. Nominal (Rp)
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Nominal (Rp)',
                hintText: 'mis. 25000',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: (value) {
                final parsed = double.tryParse(value?.trim() ?? '');
                if (parsed == null || parsed <= 0) {
                  return 'Masukkan nominal yang valid (> 0)';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // 4. Kategori (dinamis mengikuti tipe)
            DropdownButtonFormField<String>(
              key: ValueKey(_selectedType),
              initialValue: _categories.contains(_selectedCategory)
                  ? _selectedCategory
                  : _categories.first,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: _categories
                  .map(
                    (cat) => DropdownMenuItem(
                      value: cat,
                      child: Text(cat),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCategory = value);
                }
              },
            ),
            const SizedBox(height: 16),

            // 5. Tanggal (DatePicker)
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                  suffixIcon: Icon(Icons.arrow_drop_down_rounded),
                ),
                child: Text(formatDisplayDate(_selectedDate)),
              ),
            ),
            const SizedBox(height: 16),

            // 6. Catatan Opsional
            TextFormField(
              controller: _noteController,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Catatan (Opsional)',
                hintText: 'Tambahkan keterangan singkat...',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 28),

            // 7. Tombol Simpan
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.check_rounded),
              label: Text(
                _isEditMode ? 'Perbarui Transaksi' : 'Simpan Transaksi',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
