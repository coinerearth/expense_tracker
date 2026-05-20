class Statistics {
  final double total;
  final int count;
  final Map<String, double> categoryStats;
  final double average;

  Statistics({
    required this.total,
    required this.count,
    required this.categoryStats,
    required this.average,
  });

  factory Statistics.fromJson(Map<String, dynamic> json) {
    return Statistics(
      total: (json['total'] ?? 0).toDouble(),
      count: json['count'] ?? 0,
      categoryStats: (json['categoryStats'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, (v as num).toDouble())) ?? {},
      average: (json['average'] ?? 0).toDouble(),
    );
  }
}
