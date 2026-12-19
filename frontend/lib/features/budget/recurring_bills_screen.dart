import 'package:flutter/material.dart';
import '../auth/shiru_mascot.dart';

import '../../core/services/financial_service.dart';

class RecurringBillsScreen extends StatefulWidget {
  const RecurringBillsScreen({super.key});

  @override
  State<RecurringBillsScreen> createState() => _RecurringBillsScreenState();
}

class _RecurringBillsScreenState extends State<RecurringBillsScreen> {
  final FinancialService _financialService = FinancialService();

  List<Map<String, dynamic>> _bills = [];
  bool _isLoading = true;
  bool _openingBillDialog = false;

  static const List<String> _defaultCategories = [
    'Bills',
    'Food',
    'Transport',
    'Shopping',
    'Entertainment',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _loadBills();
  }

  Future<void> _loadBills() async {
    try {
      final bills = await _financialService.getRecurringBills();

      if (!mounted) return;

      setState(() {
        _bills = bills;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not load bills: $e')));
    }
  }

  Future<void> _addBill() async {
    if (_openingBillDialog) return;
    setState(() => _openingBillDialog = true);

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => const _RecurringBillDialog(),
    );

    if (!mounted) return;
    setState(() => _openingBillDialog = false);
    if (result == null) return;

    try {
      await _financialService.createRecurringBill(
        name: result['name'] as String,
        amount: result['amount'] as double,
        category: result['category'] as String,
        dueDay: result['dueDay'] as int,
        frequency: result['frequency'] as String,
      );

      if (!mounted) return;

      await _loadBills();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Recurring bill added')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not add bill: $e')));
    }
  }

  Future<void> _editBill(Map<String, dynamic> bill) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _RecurringBillDialog(
        bill: bill,
        categories: [
          ..._defaultCategories,
          if ((bill['category'] as String?)?.isNotEmpty == true)
            bill['category'] as String,
        ],
      ),
    );

    if (result == null) return;

    try {
      await _financialService.updateRecurringBill(
        id: (bill['id'] as num).toInt(),
        name: result['name'] as String,
        amount: result['amount'] as double,
        category: result['category'] as String,
        dueDay: result['dueDay'] as int,
        frequency: result['frequency'] as String,
      );

      if (!mounted) return;

      await _loadBills();

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Recurring bill updated')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not update bill: $e')));
    }
  }

  Future<void> _confirmDeleteBill(Map<String, dynamic> bill) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete recurring bill?'),
          content: Text(
            'Remove "${bill['name'] ?? 'this bill'}" from recurring bills?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await _financialService.deleteRecurringBill((bill['id'] as num).toInt());

      if (!mounted) return;

      await _loadBills();

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Recurring bill deleted')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not delete bill: $e')));
    }
  }

  String _formatAmount(dynamic value) {
    final amount = (value as num?)?.toDouble() ?? 0;
    return '₹${amount.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Recurring Bills',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openingBillDialog ? null : _addBill,
        icon: const Icon(Icons.add),
        label: const Text('Add bill'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _bills.isEmpty
          ? _emptyState()
          : RefreshIndicator(
              onRefresh: _loadBills,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                itemCount: _bills.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) return const ShiruCoachNote(message: 'I’ll help you stay ahead of rent, subscriptions and regular bills.', mood: ShiruMood.thoughtful);
                  final bill = _bills[index - 1];

                  return _billCard(bill);
                },
              ),
            ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const ShiruCoachNote(message: 'Let’s add your regular bills once, so they are easier to remember.', mood: ShiruMood.helpful),
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: const Color(0xFFE6F4F4),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 38,
                color: Color(0xFF167D7F),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No recurring bills yet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Add rent, subscriptions, utilities or any regular payment.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _addBill,
              icon: const Icon(Icons.add),
              label: const Text('Add your first bill'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _billCard(Map<String, dynamic> bill) {
    final name = bill['name'] as String? ?? 'Bill';
    final category = bill['category'] as String? ?? 'Bills';
    final frequency = bill['frequency'] as String? ?? 'MONTHLY';
    final dueDay = bill['dueDay'] ?? 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFE6F4F4),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.receipt_long_outlined,
            color: Color(0xFF167D7F),
          ),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            '$category • ${frequency == 'YEARLY' ? 'Yearly' : 'Monthly'} • Due $dueDay',
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _formatAmount(bill['amount']),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _editBill(bill);
                } else if (value == 'delete') {
                  _confirmDeleteBill(bill);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 10),
                      Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.red),
                      SizedBox(width: 10),
                      Text('Delete'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// REUSABLE ADD / EDIT DIALOG
// ============================================================================

class _RecurringBillDialog extends StatefulWidget {
  final Map<String, dynamic>? bill;
  final List<String>? categories;

  const _RecurringBillDialog({this.bill, this.categories});

  bool get isEditing => bill != null;

  @override
  State<_RecurringBillDialog> createState() => _RecurringBillDialogState();
}

class _RecurringBillDialogState extends State<_RecurringBillDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  late final TextEditingController _dueDayController;

  late String _category;
  late String _frequency;

  static const List<String> _defaultCategories = [
    'Bills',
    'Food',
    'Transport',
    'Shopping',
    'Entertainment',
    'Other',
  ];

  List<String> get _categories {
    final List<String> values = [
      ..._defaultCategories,
      ...(widget.categories ?? <String>[]),
    ];

    return values.toSet().toList();
  }

  @override
  void initState() {
    super.initState();

    final bill = widget.bill;

    _nameController = TextEditingController(
      text: bill?['name'] as String? ?? '',
    );

    _amountController = TextEditingController(
      text: bill == null
          ? ''
          : ((bill['amount'] as num?)?.toDouble() ?? 0).toStringAsFixed(0),
    );

    _dueDayController = TextEditingController(text: '${bill?['dueDay'] ?? 1}');

    final existingCategory = bill?['category'] as String? ?? 'Bills';

    _category = _defaultCategories.contains(existingCategory)
        ? existingCategory
        : existingCategory;

    final existingFrequency = bill?['frequency'] as String? ?? 'MONTHLY';

    _frequency = existingFrequency == 'YEARLY' ? 'YEARLY' : 'MONTHLY';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _dueDayController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());
    final dueDay = int.tryParse(_dueDayController.text.trim());

    if (name.isEmpty) {
      _showError('Enter a bill name');
      return;
    }

    if (amount == null || amount <= 0) {
      _showError('Enter a valid amount');
      return;
    }

    if (dueDay == null || dueDay < 1 || dueDay > 31) {
      _showError('Due day must be between 1 and 31');
      return;
    }

    Navigator.of(context).pop({
      'name': name,
      'amount': amount,
      'category': _category,
      'dueDay': dueDay,
      'frequency': _frequency,
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.isEditing ? 'Edit recurring bill' : 'Add recurring bill',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Bill name',
                hintText: 'e.g. Internet',
              ),
            ),
            const SizedBox(height: 14),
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
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: _categories
                  .map(
                    (item) => DropdownMenuItem<String>(
                      value: item,
                      child: Text(item),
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
            const SizedBox(height: 14),
            TextField(
              controller: _dueDayController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Due day',
                hintText: '1 - 31',
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _frequency,
              decoration: const InputDecoration(labelText: 'Frequency'),
              items: const [
                DropdownMenuItem(value: 'MONTHLY', child: Text('Monthly')),
                DropdownMenuItem(value: 'YEARLY', child: Text('Yearly')),
              ],
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  _frequency = value;
                });
              },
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
        FilledButton(
          onPressed: _submit,
          child: Text(widget.isEditing ? 'Save changes' : 'Save bill'),
        ),
      ],
    );
  }
}
