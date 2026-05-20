/// 交易类型枚举
enum TransactionType {
  expense, // 支出
  income,  // 收入
}

extension TransactionTypeExtension on TransactionType {
  String get value {
    switch (this) {
      case TransactionType.expense:
        return 'expense';
      case TransactionType.income:
        return 'income';
    }
  }

  String get label {
    switch (this) {
      case TransactionType.expense:
        return '支出';
      case TransactionType.income:
        return '收入';
    }
  }
}

/// 交易记录模型（支持收入和支出）
class Transaction {
  final String id;
  final double amount;
  final String category;
  final String date;
  final String note;
  final TransactionType type;

  Transaction({
    required this.id,
    required this.amount,
    required this.category,
    required this.date,
    this.note = '',
    required this.type,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      category: json['category'] ?? '',
      date: json['date'] ?? '',
      note: json['note'] ?? '',
      type: json['type'] == 'income' 
          ? TransactionType.income 
          : TransactionType.expense,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'category': category,
      'date': date,
      'note': note,
      'type': type.value,
    };
  }

  Transaction copyWith({
    String? id,
    double? amount,
    String? category,
    String? date,
    String? note,
    TransactionType? type,
  }) {
    return Transaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
      type: type ?? this.type,
    );
  }
}


