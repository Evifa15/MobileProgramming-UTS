// lib/pages/all_transactions_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/finance_provider.dart';
import '../models/finance_model.dart';


class AllTransactionsPage extends ConsumerWidget {
  const AllTransactionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allTransactions = ref.watch(financeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Semua Transaksi'),
      ),
      body: allTransactions.isEmpty
          ? const Center(child: Text('Belum ada transaksi tercatat.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: allTransactions.length,
              itemBuilder: (context, index) {
                final t = allTransactions[index];
                return _buildTransactionItem(context, t);
              },
            ),
    );
  }

  Widget _buildTransactionItem(BuildContext context, Transaction t) {
    final isIncome = t.type == TransactionType.income;
    final color = isIncome ? Colors.green : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(isIncome ? Icons.north_east : Icons.south_west, color: color),
        ),
        title: Text(
          t.description, 
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.category, style: TextStyle(color: Colors.grey[600])),
            Text(
              '${t.date.day}/${t.date.month}/${t.date.year}',
              style: TextStyle(color: Colors.grey[400], fontSize: 12),
            ),
          ],
        ),
        trailing: Text(
          '${isIncome ? '+' : '-'} Rp ${t.amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}