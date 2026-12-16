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

  // Keep the starter categories available even on accounts whose database
  // has not yet been seeded with system categories.
  static const List<String> _defaultCategories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Entertainment',
    'Other',
  ];

  static const Color _teal = Color(0xFF167D7F);
  static const Color _ink = Color(0xFF183333);
  static const Color _muted = Color(0xFF718080);

  late final String _month;
  List<String> _categories = _defaultCategories;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    // Render the starter category cards immediately instead of waiting for
    // both network requests to complete.
    for (final category in _defaultCategories) {
      _controllers[category] = TextEditingController();
    }
    _loadBudgets();
  }

  Future<void> _loadBudgets() async {
    if (mounted) setState(() => _isLoading = true);

    // Load the two resources independently. A failure in the budgets endpoint
    // must not hide the category form, and a categories endpoint hiccup should
    // still leave the starter categories available to the user.
    List<Map<String, dynamic>> serverCategories = [];
    List<Map<String, dynamic>> savedBudgets = [];
    String? loadMessage;

    try {
      serverCategories = await _financialService
          .getCategories()
          .timeout(const Duration(seconds: 12));
    } catch (e) {
      loadMessage = 'Could not refresh your categories. Showing starter categories.';
      debugPrint('CATEGORY LIST LOAD ERROR: $e');
    }

    try {
      savedBudgets = await _financialService
          .getCategoryBudgets(_month)
          .timeout(const Duration(seconds: 12));
    } catch (e) {
      loadMessage ??= 'Could not load saved limits. You can still enter new amounts.';
      debugPrint('CATEGORY BUDGET LOAD ERROR: $e');
    }

    if (!mounted) return;

    final serverNames = serverCategories
        .map((item) => (item['name'] ?? '').toString().trim())
        .where((name) => name.isNotEmpty)
        .toSet();

    final categories = <String>[
      ..._defaultCategories,
      ...serverNames.where((name) => !_defaultCategories.any(
            (value) => value.toLowerCase() == name.toLowerCase(),
          )),
    ];

    final active = categories.toSet();
    for (final key in _controllers.keys.toList()) {
      if (!active.contains(key)) {
        _controllers.remove(key)?.dispose();
      }
    }
    for (final category in categories) {
      _controllers.putIfAbsent(category, TextEditingController.new);
    }

    // Match category names case-insensitively and ignore stray whitespace.
    // Older saved rows may use a different case or contain padded names.
    final controllerByNormalizedName = <String, TextEditingController>{
      for (final entry in _controllers.entries)
        entry.key.trim().toLowerCase(): entry.value,
    };
    for (final budget in savedBudgets) {
      final category = budget['category']?.toString().trim().toLowerCase();
      final rawAmount = budget['amount'];
      final amount = rawAmount is num
          ? rawAmount.toDouble()
          : double.tryParse(rawAmount?.toString() ?? '');
      final controller = category == null
          ? null
          : controllerByNormalizedName[category];
      if (controller != null && amount != null && amount.isFinite) {
        controller.text = amount.toStringAsFixed(
          amount == amount.roundToDouble() ? 0 : 2,
        );
      }
    }

    setState(() {
      _categories = categories;
      _isLoading = false;
    });

    if (loadMessage != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loadMessage)),
      );
    }
  }

  Future<void> _saveBudgets() async {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isSaving = true);
    try {
      var savedCount = 0;
      for (final category in _categories) {
        final text = _controllers[category]!.text.trim();
        if (text.isEmpty) continue;

        final amount = double.tryParse(text);
        if (amount == null || !amount.isFinite || amount <= 0) {
          throw FormatException(
            'Enter a valid amount greater than zero for $category.',
          );
        }

        await _financialService.saveCategoryBudget(
          category: category,
          amount: amount,
          month: _month,
        );
        savedCount++;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(savedCount == 0
              ? 'No limits entered yet. Add an amount to save a budget.'
              : '$savedCount category ${savedCount == 1 ? 'budget' : 'budgets'} saved'),
        ),
      );
      if (savedCount > 0) Navigator.pop(context, true);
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

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
      case 'groceries':
        return Icons.restaurant_rounded;
      case 'transport':
        return Icons.directions_car_rounded;
      case 'shopping':
        return Icons.shopping_bag_rounded;
      case 'bills':
        return Icons.receipt_long_rounded;
      case 'entertainment':
        return Icons.movie_rounded;
      case 'health':
        return Icons.favorite_rounded;
      case 'home':
        return Icons.home_rounded;
      case 'other':
      case 'misc':
        return Icons.category_rounded;
      default:
        return Icons.sell_outlined;
    }
  }

  Widget _budgetCard(String category, double width) {
    final controller = _controllers[category]!;
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE5ECEB)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF183333).withValues(alpha: .035),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5F3),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(_categoryIcon(category), color: _teal, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  SizedBox(
                    height: 52,
                    child: TextField(
                      controller: controller,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        prefixText: '₹ ',
                        hintText: 'Monthly limit',
                        hintStyle: const TextStyle(fontSize: 12, color: _muted),
                        filled: true,
                        fillColor: const Color(0xFFF6F9F8),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(11),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F8F7),
        title: const Text('Category budgets'),
        actions: [
          TextButton.icon(
            onPressed: _openCategories,
            icon: const Icon(Icons.tune_rounded, size: 18),
            label: const Text('Manage'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: LayoutBuilder(
              builder: (context, constraints) {
                final maxWidth = constraints.maxWidth > 980 ? 900.0 : constraints.maxWidth;
                final contentWidth = maxWidth - 40;
                // Keep category cards in a predictable single-column layout.
                // This avoids Wrap measuring fixed-width editable cards in a
                // scrollable viewport, which can leave the form unpainted on
                // some device constraints.
                final cardWidth = contentWidth;

                return Center(
                  child: SizedBox(
                    width: maxWidth,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      children: [
                        if (_isLoading)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: LinearProgressIndicator(minHeight: 2),
                          ),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFE2F3F0), Color(0xFFF0F8F6)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _monthLabel,
                                style: const TextStyle(
                                  color: _ink,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 7),
                              const Text(
                                'Give your spending a plan. Add a monthly limit only to the categories you want to track.',
                                style: TextStyle(color: _muted, height: 1.4),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const Icon(Icons.lightbulb_outline_rounded, size: 17, color: _teal),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      'Leave a category blank if you don’t need a limit.',
                                      style: TextStyle(
                                        color: _teal.withValues(alpha: .95),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Your spending categories',
                                style: TextStyle(
                                  color: _ink,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              '${_categories.length} categories',
                              style: const TextStyle(color: _muted, fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (_categories.isEmpty)
                          const Text('No categories available yet.')
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: _categories
                                .map(
                                  (category) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _budgetCard(category, cardWidth),
                                  ),
                                )
                                .toList(),
                          ),
                        const SizedBox(height: 18),
                        OutlinedButton.icon(
                          onPressed: _openCategories,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add or edit categories'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _teal,
                            side: const BorderSide(color: Color(0xFFB9D9D5)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 10, 20, 14),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      onPressed: _isSaving ? null : _saveBudgets,
                      style: FilledButton.styleFrom(
                        backgroundColor: _teal,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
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
                              'Save monthly limits',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
