import 'package:flutter/material.dart';

import 'add_expense_screen.dart';
import '../smart_action/smart_action_screen.dart';
import '../../core/services/financial_service.dart';
import '../auth/shiru_mascot.dart';

class ExpenseHistoryScreen extends StatefulWidget {
  const ExpenseHistoryScreen({super.key});

  @override
  State<ExpenseHistoryScreen> createState() => _ExpenseHistoryScreenState();
}

class _ExpenseHistoryScreenState extends State<ExpenseHistoryScreen> {
  final FinancialService _financialService = FinancialService();

  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _expenses = [];
  List<Map<String, dynamic>> _paymentMethods = [];
  DateTime _selectedMonth = DateTime.now();

  Map<String, double> get _categoryTotals {
    final totals = <String, double>{};

    for (final expense in _filteredExpenses) {
      final category = expense['category'] as String? ?? 'Other';
      final amount = (expense['amount'] as num?)?.toDouble() ?? 0;

      totals[category] = (totals[category] ?? 0) + amount;
    }

    return totals;
  }

  double get _total {
    return _filteredExpenses.fold<double>(
      0,
      (sum, expense) => sum + ((expense['amount'] as num?)?.toDouble() ?? 0),
    );
  }

  Future<void> _openAddExpense() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
    );

    // AddExpenseScreen returns the created expense map, not `true`.
    if (result != null && mounted) {
      await _loadExpenses();
    }
  }

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    try {
      final results = await Future.wait([
        _financialService.getExpenses(),
        _financialService.getPaymentMethods(),
      ]);

      if (!mounted) return;

      setState(() {
        _expenses = (results[0] as List<Map<String, dynamic>>).reversed
            .toList();
        _paymentMethods = results[1] as List<Map<String, dynamic>>;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not load expenses.';
      });
    }
  }

  String _amount(dynamic value) {
    final amount = (value as num?)?.toDouble() ?? 0;
    return '₹${amount.toStringAsFixed(0)}';
  }

  String _monthLabel(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[date.month - 1]} ${date.year}';
  }

  List<Map<String, dynamic>> get _filteredExpenses {
    return _expenses.where((expense) {
      final createdAt = DateTime.tryParse(
        expense['createdAt']?.toString() ?? '',
      );

      if (createdAt == null) return false;

      return createdAt.year == _selectedMonth.year &&
          createdAt.month == _selectedMonth.month;
    }).toList();
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant_outlined;
      case 'transport':
        return Icons.directions_car_outlined;
      case 'shopping':
        return Icons.shopping_bag_outlined;
      case 'bills':
        return Icons.receipt_long_outlined;
      case 'entertainment':
        return Icons.movie_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Expense History',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddExpense,
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _errorMessage = null;
                });
                _loadExpenses();
              },
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    if (_expenses.isEmpty) {
      return const Center(
        child: Text('No expenses yet.', style: TextStyle(fontSize: 16)),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadExpenses,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const ShiruCoachNote(message: 'No judgement here. Let’s understand where your money went.', mood: ShiruMood.thoughtful),
          _buildSummary(),
          const SizedBox(height: 16),
          _buildMonthSelector(),
          const SizedBox(height: 16),
          _buildCategoryBreakdown(),
          const SizedBox(height: 20),
          const Text(
            'All expenses',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ..._filteredExpenses.map(_buildExpenseTile),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () {
            setState(() {
              _selectedMonth = DateTime(
                _selectedMonth.year,
                _selectedMonth.month - 1,
              );
            });
          },
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          _monthLabel(_selectedMonth),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        IconButton(
          onPressed: () {
            final now = DateTime.now();

            final nextMonth = DateTime(
              _selectedMonth.year,
              _selectedMonth.month + 1,
            );

            // Don't allow going beyond the current month.
            if (nextMonth.year < now.year ||
                (nextMonth.year == now.year && nextMonth.month <= now.month)) {
              setState(() {
                _selectedMonth = nextMonth;
              });
            }
          },
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _buildCategoryBreakdown() {
    final totals = _categoryTotals;

    if (totals.isEmpty) {
      return const SizedBox.shrink();
    }

    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Spending by category',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          ...sorted.map((entry) {
            final percentage = _total == 0 ? 0 : (entry.value / _total) * 100;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Icon(
                    _categoryIcon(entry.key),
                    size: 20,
                    color: const Color(0xFF167D7F),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      entry.key,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  Text(
                    '${percentage.toStringAsFixed(0)}%',
                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _amount(entry.value),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF167D7F),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Total expenses', style: TextStyle(color: Colors.white70)),
              SizedBox(height: 6),
              Text(
                'This month',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Text(
            _amount(_total),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteExpense(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete expense?'),
        content: const Text('This expense will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _financialService.deleteExpense(id);

      if (!mounted) return;

      await _loadExpenses();

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Expense deleted')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not delete expense: $e')));
    }
  }

  Future<void> _editExpense(Map<String, dynamic> expense) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _EditExpenseDialog(expense: expense),
    );

    if (result == null) return;

    try {
      await _financialService.updateExpense(
        id: (expense['id'] as num).toInt(),
        amount: result['amount'] as double,
        category: result['category'] as String,
        paymentMethodId: result['paymentMethodId'] as int,
        note: result['note'] as String?,
      );
      if (!mounted) return;

      await _loadExpenses();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Expense updated')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update expense: $e')));
    }
  }

  String _paymentMethodName(dynamic paymentMethodId) {
    if (paymentMethodId == null) {
      return 'Payment method not set';
    }

    final id = (paymentMethodId as num).toInt();

    for (final method in _paymentMethods) {
      final methodId = (method['id'] as num?)?.toInt();

      if (methodId == id) {
        return method['name'] as String? ?? 'Unknown';
      }
    }

    return 'Unknown payment method';
  }

  Widget _buildExpenseTile(Map<String, dynamic> expense) {
    final category = expense['category'] as String? ?? 'Other';
    final note = expense['note'] as String?;
    final id = (expense['id'] as num).toInt();

    final paymentMethod = _paymentMethodName(expense['paymentMethodId']);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFE6F4F4),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(_categoryIcon(category), color: const Color(0xFF167D7F)),
        ),
        title: Text(
          category,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Paid from $paymentMethod',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            if (note != null && note.isNotEmpty)
              Text(note, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '-${_amount(expense['amount'])}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _editExpense(expense),
              tooltip: 'Edit expense',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _deleteExpense(id),
              tooltip: 'Delete expense',
            ),
          ],
        ),
      ),
    );
  }
}

class _EditExpenseDialog extends StatefulWidget {
  final Map<String, dynamic> expense;

  const _EditExpenseDialog({required this.expense});

  @override
  State<_EditExpenseDialog> createState() => _EditExpenseDialogState();
}

class _EditExpenseDialogState extends State<_EditExpenseDialog> {
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  late String _category;
  int? _paymentMethodId;

  bool _isLoadingPaymentMethods = true;

  final FinancialService _financialService = FinancialService();

  static const List<String> _defaultCategories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Entertainment',
    'Other',
  ];

  List<Map<String, dynamic>> _paymentMethods = [];

  List<String> get _categories {
    final existing = widget.expense['category'] as String?;

    final values = <String>[
      ..._defaultCategories,
      if (existing != null && existing.isNotEmpty) existing,
    ];

    return values.toSet().toList();
  }

  @override
  void initState() {
    super.initState();

    _amountController = TextEditingController(
      text: ((widget.expense['amount'] as num?)?.toDouble() ?? 0)
          .toStringAsFixed(0),
    );

    _noteController = TextEditingController(
      text: widget.expense['note'] as String? ?? '',
    );

    _category = widget.expense['category'] as String? ?? 'Other';

    final existingPaymentMethodId = (widget.expense['paymentMethodId'] as num?)
        ?.toInt();

    _paymentMethodId = existingPaymentMethodId;

    _loadPaymentMethods();
  }

  Future<void> _loadPaymentMethods() async {
    try {
      final data = await _financialService.getPaymentMethods();

      if (!mounted) return;

      setState(() {
        _paymentMethods = data;

        // If this expense doesn't have a payment method yet,
        // use the first available method.
        if (_paymentMethodId == null && _paymentMethods.isNotEmpty) {
          _paymentMethodId = (_paymentMethods.first['id'] as num).toInt();
        }

        _isLoadingPaymentMethods = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingPaymentMethods = false;
      });
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _save() {
    final amount = double.tryParse(_amountController.text.trim());

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter a valid amount')));
      return;
    }

    if (_paymentMethodId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a payment method')),
      );
      return;
    }

    Navigator.of(context).pop({
      'amount': amount,
      'category': _category,
      'paymentMethodId': _paymentMethodId!,
      'note': _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit expense'),

      content: _isLoadingPaymentMethods
          ? const SizedBox(
              width: 280,
              height: 100,
              child: Center(child: CircularProgressIndicator()),
            )
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      prefixText: '₹ ',
                    ),
                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: _categories
                        .map(
                          (category) => DropdownMenuItem<String>(
                            value: category,
                            child: Text(category),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        _category = value;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<int>(
                    initialValue: _paymentMethodId,
                    decoration: const InputDecoration(labelText: 'Paid from'),
                    items: _paymentMethods
                        .map(
                          (method) => DropdownMenuItem<int>(
                            value: (method['id'] as num).toInt(),
                            child: Text(method['name'] as String? ?? 'Unknown'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _paymentMethodId = value;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: _noteController,
                    decoration: const InputDecoration(labelText: 'Note'),
                    maxLines: 2,
                  ),
                ],
              ),
            ),

      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
