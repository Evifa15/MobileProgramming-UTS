// lib/pages/entries_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart'; 
import '../providers/finance_provider.dart';
import '../models/finance_model.dart';

class EntriesPage extends ConsumerStatefulWidget {
  const EntriesPage({super.key});

  @override
  ConsumerState<EntriesPage> createState() => _EntriesPageState();
}

class _EntriesPageState extends ConsumerState<EntriesPage> {
  TransactionType _selectedType = TransactionType.expense;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  
  String _selectedCategory = 'Lain-lain';
  List<String> _categories = ['Makanan', 'Transportasi', 'Gaji', 'Sampingan', 'Kebutuhan', 'Lain-lain'];

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _showAddCategoryDialog() {
    final TextEditingController newCatController = TextEditingController();
    
    showDialog(
      context: context, 
      builder: (context) => AlertDialog(
        title: const Text('Tambah Kategori Baru'),
        content: TextField(
          controller: newCatController,
          decoration: const InputDecoration(
            hintText: 'Nama Kategori (misal: Investasi)',
            border: OutlineInputBorder(),
          ),
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text('Batal')
          ),
          ElevatedButton(
            onPressed: () {
              if (newCatController.text.isNotEmpty) {
                setState(() {
                  _categories.insert(_categories.length - 1, newCatController.text); 
                  _selectedCategory = newCatController.text;
                });
                Navigator.pop(context);
              }
            }, 
            child: const Text('Tambah')
          ),
        ],
      )
    );
  }

  void _submitTransaction() {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0 || _descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon lengkapi data nominal dan deskripsi.')),
      );
      return;
    }

    final newTransaction = Transaction(
      id: const Uuid().v4(), 
      description: _descriptionController.text,
      amount: amount,
      date: DateTime.now(), 
      type: _selectedType,
      category: _selectedCategory,
    );

    ref.read(financeProvider.notifier).addTransaction(newTransaction);

    _amountController.clear();
    _descriptionController.clear();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: _selectedType == TransactionType.income ? Colors.green.shade600 : Colors.red.shade600,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 10),
            Text('Transaksi berhasil disimpan!'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isExpense = _selectedType == TransactionType.expense;
    final activeColor = isExpense ? Colors.red : Colors.green;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, // Perbaikan: Menggunakan tema background
      appBar: AppBar(title: const Text('Catat Transaksi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildTypeCard(
                    context,
                    title: 'Pengeluaran',
                    icon: Icons.arrow_downward_rounded,
                    color: Colors.red,
                    isSelected: _selectedType == TransactionType.expense,
                    onTap: () => setState(() => _selectedType = TransactionType.expense),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTypeCard(
                    context,
                    title: 'Pemasukan',
                    icon: Icons.arrow_upward_rounded,
                    color: Colors.green,
                    isSelected: _selectedType == TransactionType.income,
                    onTap: () => setState(() => _selectedType = TransactionType.income),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),
            Text('Berapa nominalnya?', style: TextStyle(color: Colors.grey[500], fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor, 
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.05 : 1)), // border disesuaikan
              ),
              child: TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: activeColor),
                decoration: InputDecoration(
                  prefixText: 'Rp ',
                  prefixStyle: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: activeColor.withValues(alpha: 0.5)),
                  hintText: '0',
                  hintStyle: TextStyle(color: Colors.grey[300]),
                  border: InputBorder.none,
                  fillColor: Theme.of(context).cardColor,
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 15),
                ),
              ),
            ),

            const SizedBox(height: 25),
            Text('Untuk keperluan apa?', style: TextStyle(color: Colors.grey[500], fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor, 
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.05 : 1)),
              ),
              child: TextField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  icon: Icon(Icons.edit_note_rounded, color: colorScheme.primary),
                  hintText: 'Tulis catatan...',
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),

            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Kategori', style: TextStyle(color: Colors.grey[500], fontSize: 14, fontWeight: FontWeight.w500)),
                TextButton.icon(
                  onPressed: _showAddCategoryDialog,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Tambah'),
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                )
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ..._categories.map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? colorScheme.primary : Theme.of(context).cardColor, // Perbaikan: Menggunakan CardColor
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: isSelected ? Colors.transparent : Colors.grey.shade300,
                        ),
                        boxShadow: isSelected 
                          ? [BoxShadow(color: colorScheme.primary.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))] 
                          : [],
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          color: isSelected ? Colors.white : (Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.grey[700]),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }),
                GestureDetector(
                  onTap: _showAddCategoryDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor, 
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                    ),
                    child: Icon(Icons.add, color: Colors.grey[600], size: 20),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 40),
            Container(
              width: double.infinity,
              height: 55,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  )
                ],
                gradient: LinearGradient(
                  colors: isExpense 
                    ? [Colors.redAccent, Colors.red] 
                    : [Colors.greenAccent.shade700, Colors.green],
                ),
              ),
              child: ElevatedButton(
                onPressed: _submitTransaction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                child: const Text(
                  'Simpan Transaksi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
  Widget _buildTypeCard(BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 100, 
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : Theme.of(context).cardColor, 
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade200,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? color : Colors.grey, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? color : Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}