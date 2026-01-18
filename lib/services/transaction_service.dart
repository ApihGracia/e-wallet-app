import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

class TransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();
  final Uuid _uuid = const Uuid();

  // Send money to another user
  Future<void> sendMoney({
    required String toUserId,
    required double amount,
    required String category,
    String note = '',
  }) async {
    try {
      String currentUserId = _authService.currentUser!.uid;

      // Get sender and receiver data
      UserModel? sender = await _authService.getUserData(currentUserId);
      UserModel? receiver = await _authService.getUserData(toUserId);

      if (sender == null || receiver == null) {
        throw Exception('User not found');
      }

      if (sender.balance < amount) {
        throw Exception('Insufficient balance');
      }

      // Create transaction record in Firestore
      String transactionId = _uuid.v4();
      TransactionModel transactionModel = TransactionModel(
        id: transactionId,
        fromUserId: currentUserId,
        toUserId: toUserId,
        participants: [currentUserId, toUserId], // <--- Add BOTH users here
        amount: amount,
        type: 'send',
        category: category,
        note: note,
        createdAt: DateTime.now(),
        fromUserName: sender.fullName,
        toUserName: receiver.fullName,
      );

      // Update balances separately (not in transaction to avoid permission issues)
      await _firestore
          .collection('users')
          .doc(currentUserId)
          .update({'balance': sender.balance - amount});

      await _firestore
          .collection('users')
          .doc(toUserId)
          .update({'balance': receiver.balance + amount});

      // Create transaction record
      await _firestore
          .collection('transactions')
          .doc(transactionId)
          .set(transactionModel.toMap());
    } catch (e) {
      throw Exception('Transfer failed: ${e.toString()}');
    }
  }

  // Get user transactions
  Stream<List<TransactionModel>> getUserTransactions(String userId) {
    // 1. Fetch ALL transactions, ordered by date
    return _firestore
        .collection('transactions')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      // 2. Filter the list on the client side to show only YOUR transactions
      return snapshot.docs
          .map((doc) => TransactionModel.fromMap(doc.data(), doc.id))
          .where((transaction) {
            // Keep if you are the sender OR the receiver
            return transaction.fromUserId == userId || 
                   transaction.toUserId == userId;
          })
          .toList();
    });
  }

  // Get recent transactions (limited)
  Future<List<TransactionModel>> getRecentTransactions(String userId, {int limit = 10}) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('transactions')
          .orderBy('createdAt', descending: true)
          .limit(limit * 2) // Get more to ensure we have enough after filtering
          .get();

      List<TransactionModel> transactions = [];

      for (var doc in snapshot.docs) {
        TransactionModel transaction = TransactionModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
        
        // Include transactions where user is sender or receiver
        if (transaction.fromUserId == userId || transaction.toUserId == userId) {
          transactions.add(transaction);
          if (transactions.length >= limit) break;
        }
      }

      return transactions;
    } catch (e) {
      throw Exception('Failed to get transactions: ${e.toString()}');
    }
  }

  // Create budget expense transaction
  Future<void> createBudgetExpense({
    required double amount,
    required String category,
    required String note,
  }) async {
    try {
      String currentUserId = _authService.currentUser!.uid;
      UserModel? user = await _authService.getUserData(currentUserId);

      if (user == null) {
        throw Exception('User not found');
      }

      if (user.balance < amount) {
        throw Exception('Insufficient balance');
      }

      // Use Firestore transaction
      await _firestore.runTransaction((transaction) async {
        // Update user balance
        transaction.update(
          _firestore.collection('users').doc(currentUserId),
          {'balance': user.balance - amount},
        );

        // Create transaction record
        String transactionId = _uuid.v4();
        TransactionModel transactionModel = TransactionModel(
          id: transactionId,
          fromUserId: currentUserId,
          toUserId: currentUserId,
          participants: [currentUserId], // <--- Only the current user for budget expense
          amount: amount,
          type: 'budget',
          category: category,
          note: note,
          createdAt: DateTime.now(),
          fromUserName: user.fullName,
          toUserName: 'Expense',
        );

        transaction.set(
          _firestore.collection('transactions').doc(transactionId),
          transactionModel.toMap(),
        );
      });
    } catch (e) {
      throw Exception('Expense creation failed: ${e.toString()}');
    }
  }
}
