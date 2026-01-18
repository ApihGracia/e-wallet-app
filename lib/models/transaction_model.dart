class TransactionModel {
  final String id;
  final String fromUserId;
  final String toUserId;
  final double amount;
  final String type; // 'send', 'receive', 'budget'
  final String category; // 'transfer', 'food', 'shopping', 'transport', 'other'
  final String note;
  final DateTime createdAt;
  final String? fromUserName;
  final String? toUserName;
  final List<String> participants; // Add this

  TransactionModel({
    required this.id,
    required this.fromUserId,
    required this.toUserId,
    required this.amount,
    required this.type,
    required this.category,
    required this.note,
    required this.createdAt,
    this.fromUserName,
    this.toUserName,
    required this.participants,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map, String id) {
    return TransactionModel(
      id: id,
      fromUserId: map['fromUserId'] ?? '',
      toUserId: map['toUserId'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      type: map['type'] ?? '',
      category: map['category'] ?? '',
      note: map['note'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),
      fromUserName: map['fromUserName'],
      toUserName: map['toUserName'],

      // Handle the case where old data doesn't have this field yet
      participants: List<String>.from(map['participants'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'amount': amount,
      'type': type,
      'category': category,
      'note': note,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'fromUserName': fromUserName,
      'toUserName': toUserName,
      'participants': participants, // Add this
    };
  }
}
