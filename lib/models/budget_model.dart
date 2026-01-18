class BudgetModel {
  final String id;
  final String userId;
  final String category;
  final double limitAmount;
  final double spentAmount;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;

  BudgetModel({
    required this.id,
    required this.userId,
    required this.category,
    required this.limitAmount,
    required this.spentAmount,
    required this.startDate,
    required this.endDate,
    required this.isActive,
  });

  factory BudgetModel.fromMap(Map<String, dynamic> map, String id) {
    return BudgetModel(
      id: id,
      userId: map['userId'] ?? '',
      category: map['category'] ?? '',
      limitAmount: (map['limitAmount'] ?? 0).toDouble(),
      spentAmount: (map['spentAmount'] ?? 0).toDouble(),
      startDate: map['startDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['startDate'])
          : DateTime.now(),
      endDate: map['endDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['endDate'])
          : DateTime.now().add(const Duration(days: 30)),
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'category': category,
      'limitAmount': limitAmount,
      'spentAmount': spentAmount,
      'startDate': startDate.millisecondsSinceEpoch,
      'endDate': endDate.millisecondsSinceEpoch,
      'isActive': isActive,
    };
  }

  double get remainingAmount => limitAmount - spentAmount;
  double get percentageUsed => (spentAmount / limitAmount * 100).clamp(0, 100);
}
