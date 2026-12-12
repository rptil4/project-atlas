import 'package:flutter/material.dart';

import 'manage_categories_screen.dart';
import '../../core/services/financial_service.dart';

class CategoryBudgetScreen extends StatefulWidget {
  const CategoryBudgetScreen({super.key});

  @override
  State<CategoryBudgetScreen> createState() => _CategoryBudgetScreenState();
}

class _CategoryBudgetScreenState extends State<CategoryBudgetScreen> {
  final FinancialService _financialService = FinancialService();

  final List<String> _categories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Entertainment',
    'Other',
  ];

  final Map<String, TextEditingController> _controllers = {};

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    for (final category in _categories) {
      _controllers[category] = TextEditingController();
    }

    _loadBudgets();
  }

  Future<void> _loadBudgets() async {
    try {
      final budgets = await _financialService.getCategoryBudgets('2026-08');

      for (final budget in budgets) {
        final category = budget['category'] as String?;
        final amount = (budget['amount'] as num?)?.toDouble();

        if (category != null &&
            amount != null &&
            _controllers.containsKey(category)) {
          _controllers[category]!.text = amount.toStringAsFixed(0);
        }
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load category budgets: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveBudgets() async {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _isSaving = true;
    });

    try {
      for (final category in _categories) {
        final text = _controllers[category]!.text.trim();

        if (text.isEmpty) {
          continue;
        }

        final amount = double.tryParse(text);

        if (amount == null || amount < 0) {
          throw Exception('Invalid amount for $category');
        }

        await _financialService.saveCategoryBudget(
          category: category,
          amount: amount,
          month: '2026-08',
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Category budgets saved successfully')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not save budgets: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    // Detach the active text field before disposing its controller. This avoids
    // a late IME/focus notification reaching a disposed controller on back.
    FocusManager.instance.primaryFocus?.unfocus();
    for (final controller in _controllers.values) {
      controller.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Category Budgets',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ManageCategoriesScreen(),
                ),
              );

              if (mounted) {
                _loadBudgets();
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('Add category'),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Set spending limits',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Set a monthly limit for each category.',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 24),

                ..._categories.map(
                  (category) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: TextField(
                      controller: _controllers[category],
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: category,
                        prefixText: '₹ ',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                SizedBox(
                  height: 54,
                  child: FilledButton(
                    onPressed: _isSaving ? null : _saveBudgets,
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
                            'Save Category Budgets',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}
