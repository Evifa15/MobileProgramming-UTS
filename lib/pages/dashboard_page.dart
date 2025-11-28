// lib/pages/dashboard_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/finance_provider.dart';
import '../models/finance_model.dart';
import 'all_transactions_page.dart';
import 'notifications_page.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 10),
            Text('Keluar Aplikasi'),
          ],
        ),
        content: const Text('Apakah Anda yakin ingin menutup aplikasi ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              SystemNavigator.pop(); 
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalBalance = ref.watch(totalBalanceProvider);
    final latestTransactions = ref.watch(latestTransactionsProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Overview Keuangan'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NotificationsPage()),
              );
            }, 
            icon: const Icon(Icons.notifications_outlined)
          ),
          IconButton(
            onPressed: () => _showExitDialog(context),
            icon: const Icon(Icons.exit_to_app_rounded, color: Colors.redAccent),
            tooltip: 'Keluar Aplikasi',
          ),
          const SizedBox(width: 8), 
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTotalBalanceCard(context, totalBalance, colorScheme),
            
            const SizedBox(height: 25),

            _buildIncomeExpenseSummary(context, ref),

            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Transaksi Terbaru',
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    fontWeight: FontWeight.bold, color: colorScheme.primary
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AllTransactionsPage()),
                    );
                  }, 
                  child: const Text('Lihat Semua')
                )
              ],
            ),
            const SizedBox(height: 15),
            _buildLatestTransactionsList(context, latestTransactions),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalBalanceCard(BuildContext context, double balance, ColorScheme colors) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary, colors.primary.withValues(alpha: 0.8), colors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(color: colors.primary.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined, color: Colors.white.withValues(alpha: 0.8)),
              const SizedBox(width: 8),
              const Text(
                'Saldo Total Saat Ini',
                style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            'Rp ${balance.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
            style: Theme.of(context).textTheme.displaySmall!.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 32,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIncomeExpenseSummary(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(financeProvider);
    final totalIncome = transactions.where((t) => t.type == TransactionType.income).fold(0.0, (sum, t) => sum + t.amount);
    final totalExpense = transactions.where((t) => t.type == TransactionType.expense).fold(0.0, (sum, t) => sum + t.amount);

    return Row(
      children: [
        _buildSummaryItem(context, 'Pemasukan', totalIncome, Icons.arrow_upward_rounded, Colors.green),
        const SizedBox(width: 15),
        _buildSummaryItem(context, 'Pengeluaran', totalExpense, Icons.arrow_downward_rounded, Colors.red),
      ],
    );
  }
  Widget _buildSummaryItem(BuildContext context, String title, double amount, IconData icon, Color iconColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor, 
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(height: 15),
            Text(title, style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w500)),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Rp ${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.w800,
                  color: iconColor.withValues(alpha: 0.8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildLatestTransactionsList(BuildContext context, List<Transaction> transactions) {
    return Column(
      children: List.from(transactions.map((t) {
        final isIncome = t.type == TransactionType.income;
        final color = isIncome ? Colors.green : Colors.red;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor, 
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05), blurRadius: 5, offset: const Offset(0, 3)),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.1),
              child: Icon(isIncome ? Icons.north_east : Icons.south_west, color: color),
            ),
            title: Text(t.description, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            subtitle: Text(t.category, style: TextStyle(color: Colors.grey[600])), 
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
      })),
    );
  }
}