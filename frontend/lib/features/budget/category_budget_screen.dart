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
  final Map<String, TextEditingController> _controllers = {};

  late final String _month;
  List<String> _categories = [];
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    _loadBudgets();
  }

  Future<void> _loadBudgets() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        _financialService.getCategories(),
        _financialService.getCategoryBudgets(_month),
      ]);
      if (!mounted) return;

      final categories = results[0]
          .map((item) => (item['name'] ?? '').toString().trim())
          .where((name) => name.isNotEmpty)
          .toSet()
          .toList()
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

      final budgets = results[1];
      for (final controller in _controllers.values) {
        controller.clear();
      }
      for (final category in categories) {
        _controllers.putIfAbsent(category, TextEditingController.new);
      }
      for (final budget in budgets) {
        final category = budget['category']?.toString();
        final amount = (budget['amount'] as num?)?.toDouble();
        if (category != null && amount != null &&
            _controllers.containsKey(category)) {
          _controllers[category]!.text = amount.toStringAsFixed(
            amount == amount.roundToDouble() ? 0 : 2,
          );
        }
      }
      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load category budgets: $e')),
      );
    }
  }

  Future<void> _saveBudgets() async {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isSaving = true);
    try {
      for (final category in _categories) {
        final text = _controllers[category]!.text.trim();
        if (text.isEmpty) continue;

        final amount = double.tryParse(text);
        if (amount == null || !amount.isFinite || amount <= 0) {
          throw FormatException('Enter a valid amount greater than zero for $category.');
        }

        await _financialService.saveCategoryBudget(
          category: category,
          amount: amount,
          month: _month,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Category budgets saved successfully')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save budgets: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String get _monthLabel {
    final parts = _month.split('-');
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${months[int.parse(parts[1]) - 1]} ${parts[0]}';
  }

  Future<void> _openCategories() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ManageCategoriesScreen()),
    );
    if (mounted) await _loadBudgets();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Category Budgets'),
        actions: [
          TextButton.icon(
            onPressed: _openCategories,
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
                Text(
                  _monthLabel,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Set a spending limit for each of your categories.',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 24),
                if (_categories.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Icon(Icons.category_outlined, size: 40),
                          const SizedBox(height: 12),
                          const Text('No categories yet'),
                          const SizedBox(height: 8),
                          FilledButton.icon(
                            onPressed: _openCategories,
                            icon: const Icon(Icons.add),
                            label: const Text('Create a category'),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  ..._categories.map(
                    (category) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: TextField(
                        controller: _controllers[category],
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: category,
                          prefixText: '₹ ',
                          hintText: 'Monthly limit',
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
                          : const Text('Save Category Budgets'),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
