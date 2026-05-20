class Expense {
  final String id;
  final double amount;
  final String category;
  final String date;
  final String note;

  Expense({
    required this.id,
    required this.amount,
    required this.category,
    required this.date,
    this.note = '',
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      category: json['category'] ?? '',
      date: json['date'] ?? '',
      note: json['note'] ?? '',
    );
  }
}
