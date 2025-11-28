// lib/providers/finance_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/finance_model.dart'; 

// ==========================================
// 1. DATA DUMMY (INITIAL STATE)
// ==========================================

// Daftar Transaksi Awal (Sesuai Permintaan)
final List<Transaction> initialTransactions = [
  // 1. Pemasukan Freelance : Sampingan Rp. 1.550.000
  Transaction(
    id: 't1', 
    description: 'Pemasukan Freelance', 
    amount: 1550000, 
    date: DateTime.now(), // Hari ini
    type: TransactionType.income, 
    category: 'Sampingan'
  ),
  // 2. Kopi : 40.000 (Pengeluaran)
  Transaction(
    id: 't2', 
    description: 'Kopi', 
    amount: 40000, 
    date: DateTime.now().subtract(const Duration(hours: 2)), // 2 jam lalu
    type: TransactionType.expense, 
    category: 'Makanan'
  ),
  // 3. Service HP : 400.000 (Pengeluaran)
  Transaction(
    id: 't3', 
    description: 'Service HP', 
    amount: 400000, 
    date: DateTime.now().subtract(const Duration(days: 1)), // Kemarin
    type: TransactionType.expense, 
    category: 'Kebutuhan'
  ),
  // 4. Graduation Gift : 150.000 (Pengeluaran)
  Transaction(
    id: 't4', 
    description: 'Graduation Gift', 
    amount: 150000, 
    date: DateTime.now().subtract(const Duration(days: 3)), // 3 hari lalu
    type: TransactionType.expense, 
    category: 'Lain-lain'
  ),
];

// Daftar Target Tabungan Awal (Dummy)
final List<Goal> initialGoals = [
  Goal(
    id: 'g1', 
    name: 'Beli Laptop Baru', 
    targetAmount: 15000000, 
    currentAmount: 3500000
  ),
  Goal(
    id: 'g2', 
    name: 'Dana Liburan Bali', 
    targetAmount: 5000000, 
    currentAmount: 4800000
  ),
  Goal(
    id: 'g3', 
    name: 'Dana Darurat', 
    targetAmount: 10000000, 
    currentAmount: 2000000
  ),
];

// ==========================================
// 2. NOTIFIERS (LOGIC STATE MANAGEMENT)
// ==========================================

// Mengelola State Daftar Transaksi
class FinanceNotifier extends StateNotifier<List<Transaction>> {
  FinanceNotifier() : super(initialTransactions);

  // Fungsi Menambah Transaksi (Update State)
  void addTransaction(Transaction transaction) {
    // Menambahkan item baru ke awal list agar muncul paling atas
    state = [transaction, ...state];
  }

  // Getter: Menghitung Total Saldo (Pemasukan - Pengeluaran)
  double get totalBalance {
    double income = state
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
    
    double expense = state
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
        
    return income - expense;
  }
  
  // Getter: Mengambil 5 Transaksi Terbaru
  List<Transaction> get latestTransactions {
    // Mengurutkan berdasarkan tanggal (terbaru di atas) lalu ambil 5
    final sorted = List<Transaction>.from(state)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(5).toList();
  }
}

// Mengelola State Target Tabungan
class GoalsNotifier extends StateNotifier<List<Goal>> {
  GoalsNotifier() : super(initialGoals);
  
  void addGoal(Goal goal) {
     state = [...state, goal];
  }
}

// ==========================================
// 3. PROVIDERS (GLOBAL ACCESS)
// ==========================================

// Provider Utama untuk Transaksi
final financeProvider = StateNotifierProvider<FinanceNotifier, List<Transaction>>((ref) {
  return FinanceNotifier();
});

// Provider Utama untuk Goals
final goalsProvider = StateNotifierProvider<GoalsNotifier, List<Goal>>((ref) {
  return GoalsNotifier();
});

// Provider Khusus: Saldo Total (Auto-update saat transaksi berubah)
final totalBalanceProvider = Provider<double>((ref) {
  return ref.watch(financeProvider.notifier).totalBalance;
});

// Provider Khusus: Daftar Transaksi Terbaru (Auto-update)
final latestTransactionsProvider = Provider<List<Transaction>>((ref) {
  return ref.watch(financeProvider.notifier).latestTransactions;
});