class TransactionModel {
  final int id;
  final String type; // 'income' or 'expense'
  final String category;
  final double amount;
  final String note;
  final String date;

  TransactionModel({
    required this.id,
    required this.type,
    required this.category,
    required this.amount,
    required this.note,
    required this.date,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: int.parse(json['id'].toString()),
      type: json['type'],
      category: json['category'],
      amount: double.parse(json['amount'].toString()),
      note: json['note'] ?? '',
      date: json['date'],
    );
  }
}
