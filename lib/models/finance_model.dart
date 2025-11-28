// lib/models/finance_model.dart

enum TransactionType { income, expense }

class Transaction {
  final String id;
  final String description;
  final double amount;
  final DateTime date;
  final TransactionType type;
  final String category;

  Transaction({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
    required this.type,
    required this.category,
  });
}

class Goal {
  final String id;
  final String name;
  final double targetAmount;
  final double currentAmount;

  Goal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
  });

  double get progressPercentage => currentAmount / targetAmount;
}