import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../services/transaction_service.dart';
import '../services/auth_service.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  final TransactionService _transactionService = TransactionService();
  final AuthService _authService = AuthService();
  final NumberFormat _currencyFormat = NumberFormat.currency(name: 'MYR', symbol: 'RM', decimalDigits: 2);

  String _filterType = 'all'; // 'all', 'sent', 'received', 'budget'

  @override
  Widget build(BuildContext context) {
    final userId = _authService.currentUser?.uid;

    if (userId == null) {
      return const Scaffold(
        body: Center(child: Text('User not found')),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Transaction History'),
        backgroundColor: Colors.purple.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Filter chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('All', 'all'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Sent', 'sent'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Received', 'received'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Expenses', 'budget'),
                ],
              ),
            ),
          ),
          // Transactions list
          Expanded(
            child: StreamBuilder<List<TransactionModel>>(
              stream: _transactionService.getUserTransactions(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // --- ADD THIS BLOCK TO SEE THE ERROR ---
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        'Error: ${snapshot.error}', 
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                // ---------------------------------------

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 100,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No transactions yet',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Filter transactions
                List<TransactionModel> filteredTransactions = snapshot.data!;
                if (_filterType != 'all') {
                  if (_filterType == 'sent') {
                    filteredTransactions = filteredTransactions
                        .where((t) => t.fromUserId == userId && (t.type == 'send' || t.type == 'transfer'))
                        .toList();
                  } else if (_filterType == 'received') {
                    filteredTransactions = filteredTransactions
                        .where((t) => t.toUserId == userId && t.type == 'send')
                        .toList();
                  } else if (_filterType == 'budget') {
                    filteredTransactions = filteredTransactions
                        .where((t) => t.type == 'budget')
                        .toList();
                  }
                }

                if (filteredTransactions.isEmpty) {
                  return Center(
                    child: Text(
                      'No ${_filterType} transactions',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  );
                }

                // Group transactions by date
                Map<String, List<TransactionModel>> groupedTransactions = {};
                for (var transaction in filteredTransactions) {
                  String dateKey = DateFormat('yyyy-MM-dd').format(transaction.createdAt);
                  if (!groupedTransactions.containsKey(dateKey)) {
                    groupedTransactions[dateKey] = [];
                  }
                  groupedTransactions[dateKey]!.add(transaction);
                }

                List<String> sortedDates = groupedTransactions.keys.toList()
                  ..sort((a, b) => b.compareTo(a));

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: sortedDates.length,
                  itemBuilder: (context, index) {
                    String dateKey = sortedDates[index];
                    List<TransactionModel> dayTransactions = groupedTransactions[dateKey]!;
                    DateTime date = DateTime.parse(dateKey);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            _formatDate(date),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                        ...dayTransactions.map((transaction) {
                          return _buildTransactionCard(transaction, userId);
                        }),
                        const SizedBox(height: 12),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filterType == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _filterType = value;
        });
      },
      selectedColor: Colors.purple.shade100,
      checkmarkColor: Colors.purple.shade700,
      labelStyle: TextStyle(
        color: isSelected ? Colors.purple.shade700 : Colors.grey.shade700,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildTransactionCard(TransactionModel transaction, String currentUserId) {
    final isReceived = transaction.toUserId == currentUserId && 
                        transaction.fromUserId != currentUserId;
    final isBudget = transaction.type == 'budget';
    
    Color cardColor;
    IconData icon;
    String title;
    String subtitle;

    if (isBudget) {
      cardColor = Colors.orange;
      icon = Icons.shopping_bag;
      title = transaction.category.toUpperCase();
      subtitle = transaction.note.isNotEmpty ? transaction.note : 'Expense';
    } else if (isReceived) {
      cardColor = Colors.green;
      icon = Icons.arrow_downward;
      title = 'From ${transaction.fromUserName ?? 'Unknown'}';
      subtitle = transaction.note.isNotEmpty ? transaction.note : 'Money received';
    } else {
      cardColor = Colors.red;
      icon = Icons.arrow_upward;
      title = 'To ${transaction.toUserName ?? 'Unknown'}';
      subtitle = transaction.note.isNotEmpty ? transaction.note : 'Money sent';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cardColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: cardColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('hh:mm a').format(transaction.createdAt),
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isReceived ? '+' : '-'}${_currencyFormat.format(transaction.amount)}',
                style: TextStyle(
                  color: cardColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: cardColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  transaction.category.toUpperCase(),
                  style: TextStyle(
                    color: cardColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateToCheck = DateTime(date.year, date.month, date.day);

    if (dateToCheck == today) {
      return 'Today';
    } else if (dateToCheck == yesterday) {
      return 'Yesterday';
    } else if (now.difference(date).inDays < 7) {
      return DateFormat('EEEE').format(date);
    } else {
      return DateFormat('MMMM dd, yyyy').format(date);
    }
  }
}
