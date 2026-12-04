class TransactionModel {
  final String id;
  final String title;
  final String category;
  final double amount;
  final bool isIncome;
  final DateTime date;
  final String pocketId;

  TransactionModel({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.isIncome,
    required this.date,
    this.pocketId = 'main',
  });

  TransactionModel copyWith({
    String? id,
    String? title,
    String? category,
    double? amount,
    bool? isIncome,
    DateTime? date,
    String? pocketId,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      isIncome: isIncome ?? this.isIncome,
      date: date ?? this.date,
      pocketId: pocketId ?? this.pocketId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'amount': amount,
      'isIncome': isIncome,
      'date': date.toIso8601String(),
      'pocketId': pocketId,
    };
  }

  factory TransactionModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return TransactionModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      category: json['category'] ?? '',
      amount: (json['amount'] as num).toDouble(),
      isIncome: json['isIncome'] ?? false,
      date: DateTime.parse(
        json['date'],
      ),
      pocketId: json['pocketId']?.toString() ?? 'main',
    );
  }
}
