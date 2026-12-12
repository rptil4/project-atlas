import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:project_atlas/features/income/income_screen.dart';

import '../money/people_splits_screen.dart';
import '../payment_methods/payment_methods_screen.dart';
import '../expenses/add_expense_screen.dart';
import '../budget/category_budget_screen.dart';
import '../../core/services/financial_service.dart';
import '../budget/budget_screen.dart';
import '../budget/recurring_bills_screen.dart';
import '../expenses/expense_history_screen.dart';
import '../profile/personal_details_screen.dart';

//import '../smart_action/smart_action_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final FinancialService _service = FinancialService();

  // ---------------------------------------------------------------------------
  // DESIGN SYSTEM
  // ---------------------------------------------------------------------------

  static const Color teal = Color(0xFF167D7F);
  static const Color tealDark = Color(0xFF075C5E);
  static const Color tealLight = Color(0xFFE7F5F4);

  static const Color background = Color(0xFFF5F8F8);
  static const Color textDark = Color(0xFF172121);
  static const Color textMuted = Color(0xFF778181);

  static const Color incomeColor = Color(0xFF4C9B78);
  static const Color expenseColor = Color(0xFFD66C6C);
  static const Color billColor = Color(0xFFC58A27);

  // ---------------------------------------------------------------------------
  // STATE
  // ---------------------------------------------------------------------------

  bool _loading = true;
  String? _error;

  List<Map<String, dynamic>> _allExpenses = [];
  List<Map<String, dynamic>> _allIncomes = [];

  Map<String, dynamic>? _budget;

  List<Map<String, dynamic>> _categoryBudgets = [];
  List<Map<String, dynamic>> _recurringBills = [];

  DateTime _selectedMonth = DateTime.now();
  String _profileEmoji = '🙂';

  // ---------------------------------------------------------------------------
  // MONTH
  // ---------------------------------------------------------------------------

  String get _monthKey =>
      '${_selectedMonth.year}-${_selectedMonth.month.toString().padLeft(2, '0')}';

  String get _monthName {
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

    return '${months[_selectedMonth.month - 1]} ${_selectedMonth.year}';
  }

  // ---------------------------------------------------------------------------
  // GREETING
  // ---------------------------------------------------------------------------

  String get _greeting {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return 'Good morning';
    }

    if (hour < 17) {
      return 'Good afternoon';
    }

    return 'Good evening';
  }

  // ---------------------------------------------------------------------------
  // MONTH FILTERING
  // ---------------------------------------------------------------------------

  List<Map<String, dynamic>> get _expenses {
    return _allExpenses.where(_belongsToSelectedMonth).toList();
  }

  List<Map<String, dynamic>> get _incomes {
    return _allIncomes.where(_belongsToSelectedMonth).toList();
  }

  bool _belongsToSelectedMonth(Map<String, dynamic> item) {
    final rawDate = item['createdAt'];

    if (rawDate == null) {
      return true;
    }

    final date = DateTime.tryParse(rawDate.toString());

    if (date == null) {
      return true;
    }

    return date.year == _selectedMonth.year &&
        date.month == _selectedMonth.month;
  }

  // ---------------------------------------------------------------------------
  // FINANCIAL TOTALS
  // ---------------------------------------------------------------------------

  double get _income {
    return _incomes.fold<double>(
      0,
      (total, item) => total + ((item['amount'] as num?)?.toDouble() ?? 0),
    );
  }

  double get _spent {
    return _expenses.fold<double>(
      0,
      (total, item) => total + ((item['amount'] as num?)?.toDouble() ?? 0),
    );
  }

  double get _available => _income - _spent;

  double get _budgetAmount {
    return (_budget?['amount'] as num?)?.toDouble() ?? 0;
  }

  double get _budgetRemaining => _budgetAmount - _spent;

  double get _budgetProgress {
    if (_budgetAmount <= 0) {
      return 0;
    }

    return (_spent / _budgetAmount).clamp(0.0, 1.0);
  }

  // ---------------------------------------------------------------------------
  // RECURRING BILLS
  // ---------------------------------------------------------------------------

  double get _monthlyRecurringTotal {
    return _recurringBills.fold<double>(0, (total, bill) {
      final amount = (bill['amount'] as num?)?.toDouble() ?? 0;

      final frequency = (bill['frequency'] as String? ?? 'MONTHLY')
          .toUpperCase();

      switch (frequency) {
        case 'YEARLY':
          return total + amount / 12;

        case 'MONTHLY':
          return total + amount;

        default:
          return total;
      }
    });
  }

  // ---------------------------------------------------------------------------
  // LOAD DATA
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _loadProfileEmoji();
    _load();
  }

  Future<void> _loadProfileEmoji() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _profileEmoji = prefs.getString('profile_emoji') ?? '🙂');
  }

  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PersonalDetailsScreen()),
    );
    if (mounted) _loadProfileEmoji();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final results = await Future.wait([
        _service.getExpenses(),
        _service.getIncomes(),
        _service.getBudget(_monthKey),
        _service.getCategoryBudgets(_monthKey),
        _service.getRecurringBills(),
      ]);

      if (!mounted) {
        return;
      }

      setState(() {
        _allExpenses = List<Map<String, dynamic>>.from(results[0] as List);

        _allIncomes = List<Map<String, dynamic>>.from(results[1] as List);

        _budget = results[2] as Map<String, dynamic>?;

        _categoryBudgets = List<Map<String, dynamic>>.from(results[3] as List);

        _recurringBills = List<Map<String, dynamic>>.from(results[4] as List)
            .where((bill) => bill['active'] == true)
            .toList();

        _loading = false;
      });
    } catch (e) {
      debugPrint('HOME LOAD ERROR: $e');

      if (!mounted) {
        return;
      }

      setState(() {
        _loading = false;
        _error = 'Could not load your financial data.';
      });
    }
  }

  // ---------------------------------------------------------------------------
  // MONTH NAVIGATION
  // ---------------------------------------------------------------------------

  void _changeMonth(int value) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + value,
      );
    });

    _load();
  }

  // ---------------------------------------------------------------------------
  // FORMATTING
  // ---------------------------------------------------------------------------

  String _money(double value) {
    final negative = value < 0;
    final amount = value.abs();

    String result;

    if (amount >= 10000000) {
      result = '₹${(amount / 10000000).toStringAsFixed(1)}Cr';
    } else if (amount >= 100000) {
      result = '₹${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      result = '₹${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      result = '₹${amount.toStringAsFixed(0)}';
    }

    return negative ? '-$result' : result;
  }

  // ---------------------------------------------------------------------------
  // CATEGORY HELPERS
  // ---------------------------------------------------------------------------

  double _categoryBudget(String category) {
    for (final item in _categoryBudgets) {
      if ((item['category'] as String? ?? '') == category) {
        return (item['amount'] as num?)?.toDouble() ?? 0;
      }
    }

    return 0;
  }

  double _categorySpent(String category) {
    return _expenses.fold<double>(0, (total, expense) {
      if ((expense['category'] as String? ?? 'Other') != category) {
        return total;
      }

      return total + ((expense['amount'] as num?)?.toDouble() ?? 0);
    });
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant_rounded;

      case 'shopping':
        return Icons.shopping_bag_rounded;

      case 'transport':
        return Icons.directions_car_rounded;

      case 'bills':
        return Icons.receipt_long_rounded;

      case 'entertainment':
        return Icons.movie_rounded;

      case 'health':
        return Icons.favorite_rounded;

      case 'home':
        return Icons.home_rounded;

      default:
        return Icons.category_rounded;
    }
  }

  Color _categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return const Color(0xFFE7835B);

      case 'shopping':
        return const Color(0xFFB06CC9);

      case 'transport':
        return const Color(0xFF6386E9);

      case 'bills':
        return const Color(0xFFD39A31);

      case 'health':
        return const Color(0xFFD66B7E);

      case 'home':
        return const Color(0xFF5C9B82);

      default:
        return teal;
    }
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: background,

      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const DrawerHeader(
                child: Text(
                  'Atlas',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.account_balance_wallet_rounded),
                title: const Text('Income'),
                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const IncomeScreen()),
                  ).then((_) => _load());
                },
              ),
              ListTile(
                leading: const Icon(Icons.account_balance_wallet_outlined),
                title: const Text('Payment methods'),
                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PaymentMethodsScreen(),
                    ),
                  );
                },
              ),

              ListTile(
                leading: const Icon(Icons.category_outlined),
                title: const Text('Manage categories'),
                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CategoryBudgetScreen(),
                    ),
                  ).then((_) => _load());
                },
              ),

              ListTile(
                leading: const Icon(Icons.repeat_rounded),
                title: const Text('Recurring bills'),
                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RecurringBillsScreen(),
                    ),
                  ).then((_) => _load());
                },
              ),
            ],
          ),
        ),
      ),

      body: SafeArea(
        child: RefreshIndicator(
          color: teal,
          onRefresh: _load,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final horizontalPadding = constraints.maxWidth >= 600
                  ? 28.0
                  : 16.0;

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  14,
                  horizontalPadding,
                  32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(),
                    const SizedBox(height: 18),
                    _monthSelector(),
                    const SizedBox(height: 16),
                    _hero(),
                    const SizedBox(height: 14),
                    _moneySnapshot(),
                    const SizedBox(height: 24),
                    _budgetSection(),
                    const SizedBox(height: 26),
                    _peopleSplitsCard(),
                    const SizedBox(height: 26),
                    _sectionTitle(
                      'Your money',
                      action: 'View all',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CategoryBudgetScreen(),
                          ),
                        ).then((_) => _load());
                      },
                    ),
                    const SizedBox(height: 12),
                    _categories(),
                    const SizedBox(height: 26),
                    _upcoming(),
                    const SizedBox(height: 24),
                    _insight(),
                    const SizedBox(height: 26),
                    _recent(),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HEADER
  // ---------------------------------------------------------------------------
  Widget _peopleSplitsCard() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(23),
      child: InkWell(
        borderRadius: BorderRadius.circular(23),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PeopleSplitsScreen()),
          );

          if (mounted) {
            await _load();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: tealLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.people_alt_rounded,
                  color: tealDark,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'People & Splits',
                      style: TextStyle(
                        color: textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Track debts, people and shared expenses',
                      style: TextStyle(
                        color: textMuted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: textMuted,
                size: 21,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Material(
          color: tealLight,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _openProfile,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Text(_profileEmoji, style: const TextStyle(fontSize: 25)),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$_greeting 👋',
                style: const TextStyle(
                  color: textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Your money, at a glance.',
                style: TextStyle(
                  color: textDark,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.7,
                ),
              ),
            ],
          ),
        ),
        _iconButton(Icons.menu_rounded, () {
          _scaffoldKey.currentState?.openDrawer();
        }),
      ],
    );
  }

  Widget _iconButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.black.withOpacity(.035)),
          ),
          child: Icon(icon, color: textDark, size: 20),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // MONTH SELECTOR
  // ---------------------------------------------------------------------------

  Widget _monthSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => _changeMonth(-1),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: teal,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    _monthName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: textDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: () => _changeMonth(1),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HERO
  // ---------------------------------------------------------------------------

  Widget _hero() {
    final progress = _budgetAmount <= 0
        ? 0.0
        : (_spent / _budgetAmount).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      height: 175,
      padding: const EdgeInsets.fromLTRB(20, 18, 18, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B9294), Color(0xFF075E60)],
        ),
        boxShadow: [
          BoxShadow(
            color: teal.withOpacity(.16),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          // LEFT SIDE
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.12),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white.withOpacity(.10)),
                  ),
                  child: const Text(
                    'AVAILABLE TO SPEND',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .8,
                    ),
                  ),
                ),

                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _loading ? '...' : _money(_available),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.2,
                    ),
                  ),
                ),

                Row(
                  children: [
                    const Icon(
                      Icons.trending_up_rounded,
                      color: Colors.white70,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        _loading
                            ? 'Loading...'
                            : '${_money(_spent)} spent this month',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          // RIGHT SIDE — MONKEY + MINI PROGRESS
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.12),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text('🐒', style: TextStyle(fontSize: 43)),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                _budgetAmount > 0
                    ? '${(progress * 100).toStringAsFixed(0)}% used'
                    : 'Set budget',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroCircle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // INCOME / EXPENSES
  // ---------------------------------------------------------------------------

  Widget _moneySnapshot() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _snapshotCard(
            icon: Icons.south_west_rounded,
            label: 'Income',
            value: _loading ? '...' : _money(_income),
            color: incomeColor,
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const IncomeScreen()),
              );

              if (mounted) {
                await _load();
              }
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _snapshotCard(
            icon: Icons.north_east_rounded,
            label: 'Expenses',
            value: _loading ? '...' : _money(_spent),
            color: expenseColor,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ExpenseHistoryScreen()),
              ).then((_) => _load());
            },
          ),
        ),
      ],
    );
  }

  Widget _snapshotCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(21),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(21),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 31,
                height: 31,
                decoration: BoxDecoration(
                  color: color.withOpacity(.11),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: const TextStyle(
                  color: textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BUDGET
  // ---------------------------------------------------------------------------

  Widget _budgetSection() {
    final progress = _budgetProgress;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          'Monthly budget',
          action: 'Manage',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => BudgetScreen(month: _monthKey)),
            ).then((_) => _load());
          },
        ),
        const SizedBox(height: 10),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BudgetScreen(month: _monthKey),
                ),
              ).then((_) => _load());
            },
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _budgetAmount > 0
                                  ? '${_money(_spent)} spent'
                                  : 'No budget set',
                              style: const TextStyle(
                                color: textDark,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _budgetAmount > 0
                                  ? 'of ${_money(_budgetAmount)}'
                                  : 'Set your limit for $_monthName',
                              style: const TextStyle(
                                color: textMuted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_budgetAmount > 0)
                        Text(
                          '${(progress * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: tealDark,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFE9EEEE),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        progress >= .9 ? expenseColor : teal,
                      ),
                    ),
                  ),
                  const SizedBox(height: 11),
                  Row(
                    children: [
                      Icon(
                        _budgetRemaining < 0
                            ? Icons.warning_amber_rounded
                            : Icons.check_circle_outline_rounded,
                        size: 15,
                        color: _budgetRemaining < 0 ? expenseColor : teal,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _budgetAmount <= 0
                              ? 'Tap to create your budget'
                              : _budgetRemaining < 0
                              ? '${_money(_budgetRemaining.abs())} over budget'
                              : '${_money(_budgetRemaining)} remaining',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _budgetRemaining < 0
                                ? expenseColor
                                : textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // SECTION TITLE
  // ---------------------------------------------------------------------------

  Widget _sectionTitle(String title, {String? action, VoidCallback? onTap}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: textDark,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -.3,
            ),
          ),
        ),
        if (action != null)
          GestureDetector(
            onTap: onTap,
            child: Text(
              action,
              style: const TextStyle(
                color: tealDark,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // CATEGORIES
  // ---------------------------------------------------------------------------

  Widget _categories() {
    if (_categoryBudgets.isEmpty) {
      return _emptyCard(
        icon: Icons.pie_chart_outline_rounded,
        title: 'No category budgets yet',
        subtitle: 'Create category limits and Atlas will track them for you.',
        action: 'Set budgets',
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CategoryBudgetScreen()),
          ).then((_) => _load());
        },
      );
    }

    final categories = _categoryBudgets.take(4).toList();

    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = categories[index];

          final category = item['category'] as String? ?? 'Other';

          final budget = _categoryBudget(category);
          final spent = _categorySpent(category);

          final progress = budget <= 0 ? 0.0 : (spent / budget).clamp(0.0, 1.0);

          final color = _categoryColor(category);
          final over = spent > budget && budget > 0;

          return SizedBox(
            width: 145,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(21),
              child: InkWell(
                borderRadius: BorderRadius.circular(21),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CategoryBudgetScreen(),
                    ),
                  );

                  if (mounted) {
                    _load();
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.all(13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: color.withOpacity(.11),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              _categoryIcon(category),
                              size: 17,
                              color: color,
                            ),
                          ),
                          const Spacer(),
                          if (over)
                            const Icon(
                              Icons.warning_amber_rounded,
                              size: 15,
                              color: expenseColor,
                            ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      Text(
                        category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: textDark,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        budget > 0
                            ? '${_money(spent)} / ${_money(budget)}'
                            : _money(spent),
                        style: TextStyle(
                          color: over ? expenseColor : textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const Spacer(),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 5,
                          backgroundColor: const Color(0xFFECEFEF),
                          valueColor: AlwaysStoppedAnimation<Color>(color),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
  // ---------------------------------------------------------------------------
  // UPCOMING
  // ---------------------------------------------------------------------------

  Widget _upcoming() {
    final bills = [..._recurringBills];

    bills.sort((a, b) {
      final dayA = (a['dueDay'] as num?)?.toInt() ?? 99;
      final dayB = (b['dueDay'] as num?)?.toInt() ?? 99;

      return dayA.compareTo(dayB);
    });

    final visible = bills.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          'Upcoming',
          action: 'View all',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RecurringBillsScreen()),
            ).then((_) => _load());
          },
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(23),
          ),
          child: visible.isEmpty
              ? _upcomingEmpty()
              : Column(
                  children: [
                    for (final bill in visible) _billRow(bill),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: tealLight,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.repeat_rounded,
                            size: 15,
                            color: tealDark,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              '${_recurringBills.length} active • '
                              '${_money(_monthlyRecurringTotal)} / month',
                              style: const TextStyle(
                                color: tealDark,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _upcomingEmpty() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 15),
      child: Column(
        children: [
          Icon(Icons.event_available_rounded, size: 30, color: teal),
          SizedBox(height: 7),
          Text(
            'No upcoming bills',
            style: TextStyle(
              color: textDark,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 3),
          Text(
            'You are all clear for now.',
            style: TextStyle(color: textMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _billRow(Map<String, dynamic> bill) {
    final name = bill['name'] as String? ?? 'Bill';
    final amount = (bill['amount'] as num?)?.toDouble() ?? 0;
    final dueDay = (bill['dueDay'] as num?)?.toInt() ?? 0;

    final now = DateTime.now();

    int daysUntil = dueDay - now.day;

    if (daysUntil < 0) {
      daysUntil += DateTime(now.year, now.month + 1, 0).day;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RecurringBillsScreen()),
          );

          if (mounted) {
            await _load();
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4DF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  size: 18,
                  color: billColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      daysUntil == 0
                          ? 'Due today'
                          : daysUntil == 1
                          ? 'Due tomorrow'
                          : 'Due in $daysUntil days',
                      style: const TextStyle(color: textMuted, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _money(amount),
                style: const TextStyle(
                  color: textDark,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // ATLAS INSIGHT
  // ---------------------------------------------------------------------------

  Widget _insight() {
    String title;
    String message;
    IconData icon;

    if (_budgetAmount <= 0) {
      title = 'Give your money a target';
      message = 'Set a monthly budget and Atlas will start showing you how much room you have.';
      icon = Icons.lightbulb_outline_rounded;
    } else if (_budgetProgress >= 1) {
      title = 'Your budget needs attention';
      message = 'You have crossed your monthly spending limit. A quick look at your categories may help.';
      icon = Icons.warning_amber_rounded;
    } else if (_budgetProgress >= .75) {
      title = 'You are getting close';
      message =
          'You have used ${(_budgetProgress * 100).toStringAsFixed(0)}% of your monthly budget.';
      icon = Icons.visibility_outlined;
    } else {
      title = 'You are on track';
      message =
          'Only ${(_budgetProgress * 100).toStringAsFixed(0)}% of your monthly budget is used. Nice pace.';
      icon = Icons.auto_awesome_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEAF7F5), Color(0xFFF9FCFC)],
        ),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: teal.withOpacity(.07)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, size: 19, color: tealDark),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ATLAS INSIGHT',
                  style: TextStyle(
                    color: tealDark,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: const TextStyle(
                    color: textMuted,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // RECENT ACTIVITY
  // ---------------------------------------------------------------------------

  Widget _recent() {
    final recent = [..._expenses];

    recent.sort((a, b) {
      final aDate = DateTime.tryParse(a['createdAt']?.toString() ?? '');

      final bDate = DateTime.tryParse(b['createdAt']?.toString() ?? '');

      if (aDate == null || bDate == null) {
        return 0;
      }

      return bDate.compareTo(aDate);
    });

    final visible = recent.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          'Recent activity',
          action: 'View all',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ExpenseHistoryScreen()),
            ).then((_) => _load());
          },
        ),
        const SizedBox(height: 10),
        if (_error != null)
          _errorCard()
        else if (_loading)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator(color: teal)),
          )
        else if (visible.isEmpty)
          _emptyCard(
            icon: Icons.receipt_long_outlined,
            title: 'Nothing here yet',
            subtitle: 'Your recent expenses will appear here.',
            action: 'Add expense',
            onTap: () async {
              debugPrint('>>> OPENING AddExpenseScreen from HomeScreen');
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
              );

              if (mounted) {
                _load();
              }
            },
          )
        else
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(23),
            ),
            child: Column(
              children: [
                for (final expense in visible) _transactionRow(expense),
              ],
            ),
          ),
      ],
    );
  }

  Widget _transactionRow(Map<String, dynamic> expense) {
    final category = expense['category'] as String? ?? 'Other';
    final note = expense['note'] as String?;
    final amount = (expense['amount'] as num?)?.toDouble() ?? 0;

    final color = _categoryColor(category);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),

      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: color.withOpacity(.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(_categoryIcon(category), color: color, size: 18),
      ),

      title: Text(
        category,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      ),

      subtitle: note == null || note.isEmpty
          ? null
          : Text(note, maxLines: 1, overflow: TextOverflow.ellipsis),

      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '-${_money(amount)}',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          ),

          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, size: 20),

            onSelected: (value) async {
              if (value == 'edit') {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ExpenseHistoryScreen(),
                  ),
                );

                if (mounted) _load();
              }

              if (value == 'delete') {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Delete expense?'),
                    content: Text('Delete ${_money(amount)} from $category?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  await _service.deleteExpense(expense['id']);
                  if (mounted) _load();
                }
              }
            },

            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18),
                    SizedBox(width: 8),
                    Text('Edit'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, color: Colors.red, size: 18),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  // ---------------------------------------------------------------------------
  // EMPTY / ERROR
  // ---------------------------------------------------------------------------

  Widget _emptyCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String action,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
      ),
      child: Column(
        children: [
          Icon(icon, color: teal, size: 29),
          const SizedBox(height: 7),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: textDark,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: textMuted, fontSize: 11, height: 1.4),
          ),
          const SizedBox(height: 7),
          TextButton(
            onPressed: onTap,
            child: Text(
              action,
              style: const TextStyle(
                color: tealDark,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_outlined, color: textMuted, size: 30),
          const SizedBox(height: 7),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: textMuted, fontSize: 12),
          ),
          TextButton(onPressed: _load, child: const Text('Try again')),
        ],
      ),
    );
  }
}
