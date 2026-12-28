import 'package:flutter/material.dart';

import '../../core/services/financial_service.dart';
import '../../core/services/expense_service.dart';
import '../budget/recurring_bills_screen.dart';
import '../payment_methods/payment_methods_screen.dart';
import '../money/people_splits_screen.dart';
import '../auth/shiru_mascot.dart';

class SmartActionScreen extends StatelessWidget {
  const SmartActionScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Widget _action(BuildContext context, {required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        minVerticalPadding: 12,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(13)),
          child: Icon(icon, color: scheme.primary, size: 22),
        ),
        title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
        trailing: Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
        onTap: onTap,
      ),
    );
  }

  Widget _heading(BuildContext context, String title, String subtitle) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 3),
      Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
    ]),
  );

  Widget _primaryAction(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color tint,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: tint.withValues(alpha: .12), borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, color: tint, size: 24),
              ),
              const SizedBox(height: 14),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 4),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teal = Theme.of(context).colorScheme.primary;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
        children: [
          const ShiruCoachNote(message: 'Tell me what you want to do. We’ll take it one small step at a time.', mood: ShiruMood.friendly),
          Text('Make a money move', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.6)),
          const SizedBox(height: 6),
          Text('What would you like to add today?', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 22),
          LayoutBuilder(builder: (context, constraints) {
            final columns = constraints.maxWidth >= 620 ? 4 : 2;
            final gap = 12.0;
            final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                SizedBox(width: width, child: _primaryAction(context, icon: Icons.shopping_bag_outlined, title: 'Expense', subtitle: 'Record money spent', tint: const Color(0xFFC36C55), onTap: () => _open(context, const ExpenseScreen()))),
                SizedBox(width: width, child: _primaryAction(context, icon: Icons.account_balance_wallet_outlined, title: 'Income', subtitle: 'Record money received', tint: const Color(0xFF368B69), onTap: () => _open(context, const IncomeScreen()))),
                SizedBox(width: width, child: _primaryAction(context, icon: Icons.event_repeat_rounded, title: 'Recurring bill', subtitle: 'Rent and subscriptions', tint: const Color(0xFFB48132), onTap: () => _open(context, const RecurringBillsScreen()))),
                SizedBox(width: width, child: _primaryAction(context, icon: Icons.people_alt_outlined, title: 'Shared expense', subtitle: 'Split with people', tint: const Color(0xFF6E75B7), onTap: () => _open(context, const PeopleSplitsScreen()))),
              ],
            );
          }),
          _heading(context, 'Quick setup', 'Add these while you are already here'),
          _action(context, icon: Icons.credit_card_outlined, title: 'Payment method', subtitle: 'Add cash, UPI, bank account or card', onTap: () => _open(context, const PaymentMethodsScreen())),
          _action(context, icon: Icons.person_add_alt_1_rounded, title: 'Add a person', subtitle: 'Create someone to split expenses with', onTap: () => _open(context, const PeopleSplitsScreen())),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(18)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline_rounded, color: teal),
                const SizedBox(width: 12),
                Expanded(child: Text('Tip: You can add a payment method directly from the expense form too. You won’t lose what you’ve entered.', style: Theme.of(context).textTheme.bodySmall)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// EXPENSE
// -----------------------------------------------------------------------------

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final ExpenseService _expenseService = ExpenseService();
  final FinancialService _financialService = FinancialService();
  List<Map<String, dynamic>> _paymentMethods = [];
  int? _selectedPaymentMethodId;
  bool _loadingPaymentMethods = true;
  bool _loadingCategories = true;

  bool _isSaving = false;
  String _selectedCategory = 'Food';

  static const List<String> _starterCategories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Entertainment',
    'Other',
  ];
  List<String> _categories = List<String>.from(_starterCategories);

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final data = await _financialService.getCategories();
      final names = data
          .map((item) => (item['name'] ?? '').toString().trim())
          .where((name) => name.isNotEmpty);
      final merged = <String>[
        ..._starterCategories,
        ...names.where((name) => !_starterCategories.any(
              (starter) => starter.toLowerCase() == name.toLowerCase(),
            )),
      ];
      if (!mounted) return;
      setState(() {
        _categories = merged;
        if (!_categories.contains(_selectedCategory)) {
          _selectedCategory = _categories.first;
        }
        _loadingCategories = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingCategories = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Using starter categories. Could not load custom categories: $e')),
      );
    }
  }

  Future<void> _loadPaymentMethods() async {
    try {
      final methods = await _financialService.getPaymentMethods();
      if (!mounted) return;
      setState(() {
        _paymentMethods = methods;
        _selectedPaymentMethodId = methods.isEmpty ? null : (methods.first['id'] as num?)?.toInt();
        _loadingPaymentMethods = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingPaymentMethods = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load payment methods: $e')),
      );
    }
  }

  Future<void> _addPaymentMethod() async {
    final nameController = TextEditingController();
    String type = 'UPI';
    final created = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Add payment method'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Name', hintText: 'e.g. HDFC Credit Card'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: type,
                decoration: const InputDecoration(labelText: 'Type'),
                items: const [
                  DropdownMenuItem(value: 'UPI', child: Text('UPI')),
                  DropdownMenuItem(value: 'CASH', child: Text('Cash')),
                  DropdownMenuItem(value: 'CREDIT_CARD', child: Text('Credit card')),
                  DropdownMenuItem(value: 'DEBIT_CARD', child: Text('Debit card')),
                  DropdownMenuItem(value: 'BANK', child: Text('Bank account')),
                  DropdownMenuItem(value: 'OTHER', child: Text('Other')),
                ],
                onChanged: (value) { if (value != null) setDialogState(() => type = value); },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                final name = nameController.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(content: Text('Enter a payment method name')),
                  );
                  return;
                }
                try {
                  final result = await _financialService.createPaymentMethod(name: name, type: type);
                  if (dialogContext.mounted) Navigator.pop(dialogContext, result);
                } catch (e) {
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      SnackBar(content: Text('Could not add payment method: $e')),
                    );
                  }
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 250));
    nameController.dispose();
    if (created != null && mounted) {
      await _loadPaymentMethods();
      final id = (created['id'] as num?)?.toInt();
      if (id != null && mounted) setState(() => _selectedPaymentMethodId = id);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveExpense() async {
    final amount = double.tryParse(_amountController.text);

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await _expenseService.createExpense(
        amount: amount,
        category: _selectedCategory,
        paymentMethodId: _selectedPaymentMethodId,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
        createdAt: DateTime.now(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Expense saved successfully')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not save expense: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Expense')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShiruCoachNote(message: 'Tell me what this expense was for. I’ll help keep the details tidy.', mood: ShiruMood.attentive),
            const Text('Amount', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                prefixText: '₹ ',
                hintText: '0',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Category',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),

            if (_loadingCategories)
              const LinearProgressIndicator()
            else
              Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((category) {
                return ChoiceChip(
                  label: Text(category),
                  selected: _selectedCategory == category,
                  onSelected: (_) {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                const Expanded(
                  child: Text('Paid with', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
                TextButton.icon(
                  onPressed: _addPaymentMethod,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add new'),
                ),
              ],
            ),
            if (_loadingPaymentMethods)
              const LinearProgressIndicator()
            else if (_paymentMethods.isEmpty)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text('No payment method yet. Add one now, or save this expense without one.'),
                    ),
                    IconButton(
                      onPressed: _addPaymentMethod,
                      icon: const Icon(Icons.add_circle_outline),
                      tooltip: 'Add payment method',
                    ),
                  ],
                ),
              )
            else
              DropdownButtonFormField<int>(
                value: _selectedPaymentMethodId,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                  hintText: 'Select payment method',
                ),
                items: _paymentMethods.map((method) {
                  final id = (method['id'] as num).toInt();
                  return DropdownMenuItem<int>(
                    value: id,
                    child: Text((method['name'] ?? 'Payment method').toString()),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedPaymentMethodId = value),
              ),

            const SizedBox(height: 24),

            const Text('Note', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),

            TextField(
              controller: _noteController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Optional note',
                filled: true,
                fillColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                onPressed: _isSaving ? null : _saveExpense,
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Save Expense',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// INCOME
// -----------------------------------------------------------------------------

class IncomeScreen extends StatefulWidget {
  const IncomeScreen({super.key});

  @override
  State<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends State<IncomeScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final FinancialService _financialService = FinancialService();

  bool _isSaving = false;
  String _selectedSource = 'Salary';

  final List<String> _sources = [
    'Salary',
    'Freelance',
    'Business',
    'Investment',
    'Gift',
    'Other',
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveIncome() async {
    final amount = double.tryParse(_amountController.text);

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await _financialService.createIncome(
        amount: amount,
        source: _selectedSource,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
        createdAt: DateTime.now(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Income saved successfully')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not save income: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Income')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Amount', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                prefixText: '₹ ',
                hintText: '0',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Income source',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _sources.map((source) {
                return ChoiceChip(
                  label: Text(source),
                  selected: _selectedSource == source,
                  onSelected: (_) {
                    setState(() {
                      _selectedSource = source;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            const Text('Note', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),

            TextField(
              controller: _noteController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Optional note',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                onPressed: _isSaving ? null : _saveIncome,
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Save Income',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
