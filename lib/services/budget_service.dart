import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/budget_model.dart';
import 'auth_service.dart';

class BudgetService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();
  final Uuid _uuid = const Uuid();

  // Create a new budget
  Future<void> createBudget({
    required String category,
    required double limitAmount,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      String currentUserId = _authService.currentUser!.uid;
      String budgetId = _uuid.v4();

      BudgetModel budget = BudgetModel(
        id: budgetId,
        userId: currentUserId,
        category: category,
        limitAmount: limitAmount,
        spentAmount: 0,
        startDate: startDate,
        endDate: endDate,
        isActive: true,
      );

      await _firestore
          .collection('budgets')
          .doc(budgetId)
          .set(budget.toMap());
    } catch (e) {
      throw Exception('Failed to create budget: ${e.toString()}');
    }
  }

  // Get user budgets
  Stream<List<BudgetModel>> getUserBudgets(String userId) {
    return _firestore
        .collection('budgets')
        .where('userId', isEqualTo: userId)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BudgetModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Update budget spent amount
  Future<void> updateBudgetSpent({
    required String budgetId,
    required double spentAmount,
  }) async {
    try {
      await _firestore.collection('budgets').doc(budgetId).update({
        'spentAmount': spentAmount,
      });
    } catch (e) {
      throw Exception('Failed to update budget: ${e.toString()}');
    }
  }

  // Add expense to budget
  Future<void> addExpenseToBudget({
    required String category,
    required double amount,
  }) async {
    try {
      String currentUserId = _authService.currentUser!.uid;

      // Find active budget for this category
      QuerySnapshot snapshot = await _firestore
          .collection('budgets')
          .where('userId', isEqualTo: currentUserId)
          .where('category', isEqualTo: category)
          .where('isActive', isEqualTo: true)
          .get();

      if (snapshot.docs.isNotEmpty) {
        var budgetDoc = snapshot.docs.first;
        BudgetModel budget = BudgetModel.fromMap(
          budgetDoc.data() as Map<String, dynamic>,
          budgetDoc.id,
        );

        // Update spent amount
        await updateBudgetSpent(
          budgetId: budget.id,
          spentAmount: budget.spentAmount + amount,
        );
      }
    } catch (e) {
      throw Exception('Failed to add expense to budget: ${e.toString()}');
    }
  }

  // Delete budget
  Future<void> deleteBudget(String budgetId) async {
    try {
      await _firestore.collection('budgets').doc(budgetId).update({
        'isActive': false,
      });
    } catch (e) {
      throw Exception('Failed to delete budget: ${e.toString()}');
    }
  }

  // Get budget by category
  Future<BudgetModel?> getBudgetByCategory(String userId, String category) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('budgets')
          .where('userId', isEqualTo: userId)
          .where('category', isEqualTo: category)
          .where('isActive', isEqualTo: true)
          .get();

      if (snapshot.docs.isNotEmpty) {
        var doc = snapshot.docs.first;
        return BudgetModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get budget: ${e.toString()}');
    }
  }
}
