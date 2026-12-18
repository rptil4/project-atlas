import 'package:flutter/material.dart';
import 'core/services/push_notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/services/auth_service.dart';
import 'core/services/auth_state.dart';
import 'features/auth/auth_screen.dart';
import 'features/auth/shiru_mascot.dart';

import 'features/money/people_splits_screen.dart';
import 'features/profile/personal_details_screen.dart';
import 'core/services/financial_service.dart';
import 'features/expenses/add_expense_screen.dart';
import 'features/smart_action/smart_action_screen.dart';
import 'features/home/home_screen.dart';
import 'features/income/income_screen.dart' as income;
import 'features/expenses/expense_history_screen.dart';
import 'features/budget/category_budget_screen.dart';
import 'features/budget/budget_screen.dart' as budget;
import 'features/budget/recurring_bills_screen.dart';
import 'features/payment_methods/payment_methods_screen.dart';

final ValueNotifier<ThemeMode> atlasThemeModeNotifier = ValueNotifier(
  ThemeMode.light,
);
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PushNotificationService.initialize();
  runApp(const ProjectAtlasApp());
}

class ProjectAtlasApp extends StatefulWidget {
  const ProjectAtlasApp({super.key});

  @override
  State<ProjectAtlasApp> createState() => _ProjectAtlasAppState();
}

class _ProjectAtlasAppState extends State<ProjectAtlasApp> {
  bool _loading = true;
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    _loadSecuritySettings();
  }

  Future<void> _loadSecuritySettings() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSession = await AuthService().hasSession();

    final pinEnabled = prefs.getBool('pin_enabled') ?? false;
    final savedPin = prefs.getString('app_pin');

    final savedTheme = prefs.getString('theme') ?? 'Light';

    switch (savedTheme) {
      case 'Dark':
        atlasThemeModeNotifier.value = ThemeMode.dark;
        break;

      case 'System default':
        atlasThemeModeNotifier.value = ThemeMode.system;
        break;

      default:
        atlasThemeModeNotifier.value = ThemeMode.light;
    }
    setState(() {
      AtlasAuthState.authenticated.value = hasSession;
      _locked = pinEnabled && savedPin != null && savedPin.isNotEmpty;
      _loading = false;
    });
  }

  void _onAuthenticated() {
    AtlasAuthState.authenticated.value = true;
  }

  void _unlockApp() {
    setState(() {
      _locked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: atlasThemeModeNotifier,
      builder: (context, themeMode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: shiruScaffoldMessengerKey,
          title: 'Shiru – The Finance App',

          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF167D7F), brightness: Brightness.light).copyWith(
              primary: const Color(0xFF167D7F), onPrimary: Colors.white,
              secondary: const Color(0xFF426B69), surface: Colors.white,
              surfaceContainerHighest: const Color(0xFFF1F5F4),
              outline: const Color(0xFFDCE5E3),
            ),
            scaffoldBackgroundColor: const Color(0xFFF6F8F7),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFF6F8F7), foregroundColor: Color(0xFF172322),
              elevation: 0, centerTitle: false, surfaceTintColor: Colors.transparent,
              titleTextStyle: TextStyle(color: Color(0xFF172322), fontSize: 21, fontWeight: FontWeight.w700, letterSpacing: -0.3),
            ),
            cardTheme: CardThemeData(
              color: Colors.white, elevation: 0, surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Color(0xFFE5ECEA))),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true, fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              labelStyle: const TextStyle(color: Color(0xFF657572)),
              hintStyle: const TextStyle(color: Color(0xFF9AA7A4)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFDCE5E3))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFDCE5E3))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF167D7F), width: 1.5)),
              errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFB54745))),
              focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFB54745), width: 1.5)),
            ),
            filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            )),
            navigationBarTheme: NavigationBarThemeData(
              height: 70, backgroundColor: Colors.white, indicatorColor: const Color(0xFFE3F0EE),
              surfaceTintColor: Colors.transparent, elevation: 8,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
                fontSize: 11, fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
                color: states.contains(WidgetState.selected) ? const Color(0xFF126D6D) : const Color(0xFF71807D),
              )),
              iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
                size: 22, color: states.contains(WidgetState.selected) ? const Color(0xFF126D6D) : const Color(0xFF71807D),
              )),
            ),
          ),

          darkTheme: ThemeData(
            useMaterial3: true,

            colorScheme:
                ColorScheme.fromSeed(
                  seedColor: const Color(0xFF18A6A6),
                  brightness: Brightness.dark,
                ).copyWith(
                  primary: const Color(0xFF18A6A6),
                  onPrimary: Colors.white,

                  secondary: const Color(0xFF8DE0DD),
                  onSecondary: const Color(0xFF0B1111),

                  surface: const Color(0xFF121A1A),
                  onSurface: const Color(0xFFF2F6F5),

                  surfaceContainerHighest: const Color(0xFF172222),
                  onSurfaceVariant: const Color(0xFFA7B2B1),

                  outline: const Color(0xFF263333),
                ),

            scaffoldBackgroundColor: const Color(0xFF0B1111),

            cardTheme: const CardThemeData(
              color: Color(0xFF121A1A),
              surfaceTintColor: Colors.transparent,
            ),

            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF0B1111),
              foregroundColor: Color(0xFFF2F6F5),
              elevation: 0,
              surfaceTintColor: Colors.transparent,
            ),

            inputDecorationTheme: const InputDecorationTheme(
              filled: true,
              fillColor: Color(0xFF172222),
              hintStyle: TextStyle(color: Color(0xFF71807F)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(18)),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(18)),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(18)),
                borderSide: BorderSide(color: Color(0xFF18A6A6), width: 1.5),
              ),
            ),

            navigationBarTheme: const NavigationBarThemeData(
              backgroundColor: Color(0xFF121A1A),
              indicatorColor: Color(0xFF315757),
              surfaceTintColor: Colors.transparent,
              labelTextStyle: WidgetStatePropertyAll(
                TextStyle(color: Color(0xFFA7B2B1), fontSize: 12),
              ),
            ),
          ),

          themeMode: themeMode,

          home: _loading
              ? const Scaffold(body: Center(child: CircularProgressIndicator()))
              : ValueListenableBuilder<bool>(
                  valueListenable: AtlasAuthState.authenticated,
                  builder: (context, authenticated, child) => !authenticated
                      ? AuthScreen(onAuthenticated: _onAuthenticated)
                      : _locked
                          ? _PinLockScreen(onUnlocked: _unlockApp)
                          : const AtlasShell(),
                ),
        );
      },
    );
  }
}

class _PinLockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;

  const _PinLockScreen({required this.onUnlocked});

  @override
  State<_PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<_PinLockScreen> {
  final TextEditingController _pinController = TextEditingController();

  bool _checking = false;
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _verifyPin() async {
    final enteredPin = _pinController.text.trim();

    if (enteredPin.length < 4) {
      setState(() {
        _error = 'Enter your 4–6 digit PIN';
      });
      return;
    }

    setState(() {
      _checking = true;
      _error = null;
    });

    final prefs = await SharedPreferences.getInstance();
    final savedPin = prefs.getString('app_pin');

    if (!mounted) return;

    if (enteredPin == savedPin) {
      widget.onUnlocked();
    } else {
      setState(() {
        _checking = false;
        _error = 'Incorrect PIN';
      });

      _pinController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F9),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      color: const Color(0xFF167D7F),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.lock_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'Welcome back',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Shiru says: paws off until you unlock!',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
                  ),

                  const SizedBox(height: 32),

                  TextField(
                    controller: _pinController,
                    autofocus: true,
                    obscureText: true,
                    maxLength: 6,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      letterSpacing: 8,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: '••••',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFF167D7F),
                          width: 2,
                        ),
                      ),
                    ),
                    onSubmitted: (_) => _verifyPin(),
                  ),

                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _error!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: _checking ? null : _verifyPin,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF167D7F),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _checking
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Unlock',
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
          ),
        ),
      ),
    );
  }
}

class AtlasShell extends StatefulWidget {
  const AtlasShell({super.key});

  @override
  State<AtlasShell> createState() => _AtlasShellState();
}

class _AtlasShellState extends State<AtlasShell> {
  int _currentIndex = 0;
  int _homeRefreshKey = 0;
  int _sharedRefreshKey = 0;

  void _selectTab(int index) {
    setState(() {
      _currentIndex = index;
      // Recreate data-backed tabs when revisited so they pick up changes made
      // in another tab or in a pushed screen.
      if (index == 0) _homeRefreshKey++;
      if (index == 4) _sharedRefreshKey++;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: _currentIndex,
      children: [
        HomeScreen(key: ValueKey('home-$_homeRefreshKey')),
        const _MoneyScreen(),
        const SmartActionScreen(),
        const _AiScreen(),
        PeopleSplitsScreen(key: ValueKey('shared-$_sharedRefreshKey')),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _currentIndex,
      onDestinationSelected: _selectTab,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet_rounded), label: 'Money'),
        NavigationDestination(icon: Icon(Icons.add_rounded), selectedIcon: Icon(Icons.add_rounded), label: 'Add'),
        NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights_rounded), label: 'Ask'),
        NavigationDestination(icon: Icon(Icons.people_outline_rounded), selectedIcon: Icon(Icons.people_rounded), label: 'Shared'),
      ],
    ),
  );
}

// -----------------------------------------------------------------------------
// HOME
// -----------------------------------------------------------------------------

class _HomeScreen extends StatelessWidget {
  const _HomeScreen();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Good morning 👋',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Your financial overview',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            _BalanceCard(),
            const SizedBox(height: 20),
            Text(
              'Quick overview',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    title: 'Spent',
                    value: '₹0',
                    icon: Icons.arrow_upward,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _SummaryCard(
                    title: 'Saved',
                    value: '₹0',
                    icon: Icons.savings_outlined,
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

class _BalanceCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: const Color(0xFF167D7F),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Available balance',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          SizedBox(height: 8),
          Text(
            '₹0',
            style: TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Set up your finances to get started',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF167D7F)),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// MONEY
// -----------------------------------------------------------------------------

class _MoneyScreen extends StatelessWidget {
  const _MoneyScreen();
  void _open(BuildContext context, Widget screen) => Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  Widget _sectionHeading(BuildContext context, String title, String helper) => Padding(
    padding: const EdgeInsets.only(top: 25, bottom: 10),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 3),
      Text(helper, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
    ]),
  );

  Widget _menuItem(BuildContext context, {required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        leading: Container(width: 42, height: 42, decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: scheme.primary, size: 21)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(subtitle, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
        trailing: Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(padding: const EdgeInsets.fromLTRB(20, 22, 20, 30), children: [
      Text('Money', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.6)),
      const SizedBox(height: 5),
      Text('Everything you need to manage your finances.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      _sectionHeading(context, 'Activity', 'Review and record money coming in and going out'),
      _menuItem(context, icon: Icons.receipt_long_outlined, title: 'Transactions', subtitle: 'View expense history and records', onTap: () => _open(context, const ExpenseHistoryScreen())),
      _menuItem(context, icon: Icons.payments_outlined, title: 'Income', subtitle: 'Manage salary and other income sources', onTap: () => _open(context, const income.IncomeScreen())),
      _menuItem(context, icon: Icons.credit_card_outlined, title: 'Payment methods', subtitle: 'Cash, UPI, bank accounts and cards', onTap: () => _open(context, const PaymentMethodsScreen())),
      _sectionHeading(context, 'Planning', 'Set limits and stay ahead of upcoming payments'),
      _menuItem(context, icon: Icons.account_balance_wallet_outlined, title: 'Budgets', subtitle: 'Set monthly limits and track progress', onTap: () => _open(context, budget.BudgetScreen(month: '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}'))),
      _menuItem(context, icon: Icons.category_outlined, title: 'Categories', subtitle: 'Organise spending and category limits', onTap: () => _open(context, const CategoryBudgetScreen())),
      _menuItem(context, icon: Icons.event_repeat_outlined, title: 'Recurring bills', subtitle: 'Manage subscriptions and regular payments', onTap: () => _open(context, const RecurringBillsScreen())),
      _sectionHeading(context, 'Shared finances', 'Keep track of expenses with other people'),
      _menuItem(context, icon: Icons.people_outline_rounded, title: 'People & splits', subtitle: 'Balances, shared expenses and groups', onTap: () => _open(context, const PeopleSplitsScreen())),
    ]),
  );
}

class _SmartActionScreen extends StatelessWidget {
  const _SmartActionScreen();

  @override
  Widget build(BuildContext context) {
    return const _PlaceholderScreen(
      title: 'Smart Action',
      subtitle: 'Add an expense, income, bill or other financial action',
      icon: Icons.add_circle_outline,
    );
  }
}

// -----------------------------------------------------------------------------
// AI
// -----------------------------------------------------------------------------

class _AiScreen extends StatefulWidget {
  const _AiScreen();

  @override
  State<_AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<_AiScreen> {
  final FinancialService _service = FinancialService();
  final TextEditingController _controller = TextEditingController();

  bool _loading = true;
  double _income = 0;
  double _expenses = 0;
  String _answer =
      'Hi, I’m Shiru. Ask me about your income, spending or balance.';
  List<Map<String, dynamic>> _expenseData = [];

  @override
  void initState() {
    super.initState();
    _loadFinancialData();
  }

  // Read the latest server data on entry and before every finance answer.
  Future<bool> _loadFinancialData() async {
    if (mounted) setState(() => _loading = true);

    try {
      final results = await Future.wait<List<Map<String, dynamic>>>([
        _service.getIncomes(),
        _service.getExpenses(),
      ]);
      final incomes = results[0];
      final expenses = results[1];

      double incomeTotal = 0;
      double expenseTotal = 0;
      for (final income in incomes) {
        final amount = income['amount'];
        incomeTotal += amount is num
            ? amount.toDouble()
            : double.tryParse(amount?.toString() ?? '') ?? 0;
      }
      for (final expense in expenses) {
        final amount = expense['amount'];
        expenseTotal += amount is num
            ? amount.toDouble()
            : double.tryParse(amount?.toString() ?? '') ?? 0;
      }

      if (!mounted) return false;
      setState(() {
        _income = incomeTotal;
        _expenses = expenseTotal;
        _expenseData = expenses;
        _loading = false;
      });
      return true;
    } catch (_) {
      if (!mounted) return false;
      setState(() {
        _loading = false;
        _answer =
            'I couldn’t refresh your latest financial data. Check your connection and try again.';
      });
      return false;
    }
  }

  String _money(double value) => '₹${value.toStringAsFixed(0)}';

  Future<void> _ask(String question) async {
    final message = question.trim();
    if (message.isEmpty || _loading) return;
    final q = message.toLowerCase();

    // Greetings do not need a network round-trip.
    if (q.contains('hello') || q == 'hi' || q.startsWith('hey')) {
      setState(() {
        _answer =
            'Hey! 🐾 I’m Shiru. Ask me about your spending, income, balance or categories.';
      });
      _controller.clear();
      return;
    }
    if (q.contains('thank')) {
      setState(() => _answer = 'You’re welcome! 😊');
      _controller.clear();
      return;
    }

    // Never answer a finance question from a stale in-memory snapshot.
    final refreshed = await _loadFinancialData();
    if (!refreshed || !mounted) return;

    String response;
    if (q.contains('spent') ||
        q.contains('expense') ||
        q.contains('spending')) {
      response = 'You have recorded ${_money(_expenses)} in expenses.';
    } else if (q.contains('income') ||
        q.contains('earned') ||
        q.contains('salary')) {
      response = 'You have recorded ${_money(_income)} in income.';
    } else if (q.contains('balance') ||
        q.contains('left') ||
        q.contains('available')) {
      final balance = _income - _expenses;
      response =
          'Your recorded balance is ${_money(balance)} '
          '(income minus expenses).';
    } else if (q.contains('where') ||
        q.contains('category') ||
        q.contains('most')) {
      final Map<String, double> categoryTotals = {};
      for (final expense in _expenseData) {
        final rawCategory = expense['category']?.toString().trim() ?? '';
        final category = rawCategory.isEmpty ? 'Other' : rawCategory;
        final rawAmount = expense['amount'];
        final amount = rawAmount is num
            ? rawAmount.toDouble()
            : double.tryParse(rawAmount?.toString() ?? '') ?? 0;
        categoryTotals[category] = (categoryTotals[category] ?? 0) + amount;
      }

      if (categoryTotals.isEmpty) {
        response = 'I don’t have enough expense data yet.';
      } else {
        final sorted = categoryTotals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final top = sorted.first;
        response =
            'Your highest spending category is '
            '${top.key} at ${_money(top.value)}.';
      }
    } else {
      response =
          'I can help you understand your finances. '
          'Try asking about your spending, income, balance, '
          'or highest spending category.';
    }

    if (!mounted) return;
    setState(() => _answer = response);
    _controller.clear();
  }

  void _sendMessage() {
    final message = _controller.text.trim();
    if (message.isEmpty || _loading) return;
    _ask(message);
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F5F4),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: ShiruMascot(
                    size: 54,
                    animate: false,
                    mood: ShiruMood.helpful,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ask Shiru',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Your financial assistant',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Refresh financial data',
                onPressed: _loading ? null : _loadFinancialData,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  width: 42,
                  height: 42,
                  child: ShiruMascot(
                    size: 42,
                    animate: false,
                    mood: ShiruMood.thoughtful,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    _loading ? 'Checking your latest numbers...' : _answer,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Ask Shiru',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            enabled: !_loading,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _sendMessage(),
            decoration: InputDecoration(
              hintText: 'Ask Shiru anything...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              suffixIcon: IconButton(
                icon: const Icon(
                  Icons.send_rounded,
                  color: Color(0xFF167D7F),
                ),
                onPressed: _loading ? null : _sendMessage,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Try asking',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _AiQuestion(
            text: 'How much have I spent?',
            onTap: () => _ask('How much have I spent?'),
          ),
          _AiQuestion(
            text: 'What is my balance?',
            onTap: () => _ask('What is my balance?'),
          ),
          _AiQuestion(
            text: 'How much income do I have?',
            onTap: () => _ask('How much income do I have?'),
          ),
          _AiQuestion(
            text: 'Where am I spending the most?',
            onTap: () => _ask('Where am I spending the most?'),
          ),
        ],
      ),
    );
  }
}

class _AiQuestion extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _AiQuestion({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.chat_bubble_outline,
                size: 20,
                color: Color(0xFF167D7F),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(text)),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
// -----------------------------------------------------------------------------
// PROFILE
// -----------------------------------------------------------------------------

class _ProfileScreen extends StatefulWidget {
  const _ProfileScreen();

  @override
  State<_ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<_ProfileScreen> {
  late SharedPreferences _prefs;

  bool _notificationsEnabled = true;
  bool _pinEnabled = false;
  String _currency = 'INR';
  String _theme = 'Light';

  String _profileName = 'My Profile';
  String _profileEmail = 'Manage your Shiru experience';
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _notificationsEnabled = _prefs.getBool('notifications_enabled') ?? false;
      _pinEnabled = _prefs.getBool('pin_enabled') ?? false;
      _currency = _prefs.getString('currency') ?? 'INR';
      _theme = _prefs.getString('theme') ?? 'Light';
      _profileName = _prefs.getString('profile_name') ?? 'My Profile';

      _profileEmail =
          _prefs.getString('profile_email') ?? 'Manage your Shiru experience';
    });
  }

  Future<void> _setNotifications(bool value) async {
    try {
      if (value) {
        final enabled = await PushNotificationService.enable();
        if (!enabled) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Shiru could not enable push notifications. Check your notification permission and try again.',
              ),
            ),
          );
          return;
        }
      } else {
        await PushNotificationService.disable();
      }

      await _prefs.setBool('notifications_enabled', value);
      if (!mounted) return;
      setState(() {
        _notificationsEnabled = value;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update notifications: $error')),
      );
    }
  }

  Future<void> _setPin(bool value) async {
    if (value) {
      final pin = await _showPinDialog();

      if (pin == null) return;

      await _prefs.setString('app_pin', pin);
      await _prefs.setBool('pin_enabled', true);

      if (!mounted) return;

      setState(() {
        _pinEnabled = true;
      });
    } else {
      await _prefs.remove('app_pin');
      await _prefs.setBool('pin_enabled', false);

      if (!mounted) return;

      setState(() {
        _pinEnabled = false;
      });
    }
  }

  Future<String?> _showPinDialog() async {
    final controller = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Set PIN'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: '4–6 digit PIN',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final pin = controller.text.trim();

                if (pin.length < 4 || pin.length > 6) {
                  return;
                }

                Navigator.pop(context, pin);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();
    return result;
  }

  Future<void> _selectCurrency() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Select Currency',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              _currencyOption(context, '₹', 'Indian Rupee', 'INR'),
              _currencyOption(context, '\$', 'US Dollar', 'USD'),
              _currencyOption(context, '€', 'Euro', 'EUR'),
            ],
          ),
        );
      },
    );

    if (selected == null) return;

    await _prefs.setString('currency', selected);

    if (!mounted) return;

    setState(() {
      _currency = selected;
    });
  }

  Widget _currencyOption(
    BuildContext context,
    String symbol,
    String name,
    String code,
  ) {
    return ListTile(
      leading: Text(
        symbol,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
      title: Text(name),
      subtitle: Text(code),
      trailing: _currency == code
          ? const Icon(Icons.check_circle, color: Color(0xFF167D7F))
          : null,
      onTap: () {
        Navigator.pop(context, code);
      },
    );
  }

  Future<void> _selectTheme() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Appearance',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              _themeOption(context, Icons.light_mode_outlined, 'Light'),
              _themeOption(context, Icons.dark_mode_outlined, 'Dark'),
              _themeOption(
                context,
                Icons.brightness_auto_outlined,
                'System default',
              ),
            ],
          ),
        );
      },
    );

    if (selected == null) return;

    await _prefs.setString('theme', selected);
    switch (selected) {
      case 'Dark':
        atlasThemeModeNotifier.value = ThemeMode.dark;
        break;

      case 'System default':
        atlasThemeModeNotifier.value = ThemeMode.system;
        break;

      default:
        atlasThemeModeNotifier.value = ThemeMode.light;
    }

    if (!mounted) return;

    setState(() {
      _theme = selected;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$selected theme selected. Full app theme will be applied next.',
          ),
        ),
      );
    }
  }

  Widget _themeOption(BuildContext context, IconData icon, String title) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: _theme == title
          ? const Icon(Icons.check, color: Color(0xFF167D7F))
          : null,
      onTap: () {
        Navigator.pop(context, title);
      },
    );
  }

  Future<void> _showDataBackup() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                const Text(
                  'Data & Backup',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(Icons.download_outlined),
                  title: const Text('Export data'),
                  subtitle: const Text('Export your Shiru settings and data'),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Data export will be connected to your financial database next.',
                        ),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.upload_outlined),
                  title: const Text('Restore data'),
                  subtitle: const Text('Restore a previous Shiru backup'),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Restore will be connected when backup storage is implemented.',
                        ),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: const Text('Clear app settings'),
                  subtitle: const Text(
                    'Remove saved preferences from this device',
                  ),
                  onTap: () async {
                    Navigator.pop(context);

                    final confirmed = await showDialog<bool>(
                      context: this.context,
                      builder: (context) {
                        return AlertDialog(
                          title: const Text('Clear settings?'),
                          content: const Text(
                            'This will remove your saved Profile settings. '
                            'Your financial records will not be deleted.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Clear'),
                            ),
                          ],
                        );
                      },
                    );

                    if (confirmed == true) {
                      await _prefs.clear();

                      if (!mounted) return;

                      setState(() {
                        _notificationsEnabled = true;
                        _pinEnabled = false;
                        _currency = 'INR';
                        _theme = 'Light';
                      });

                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('Profile settings cleared.'),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSecurityInfo() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Privacy & Security',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.lock_outline_rounded),
                title: const Text('PIN Lock'),
                subtitle: const Text('Require a PIN when opening Shiru'),
                value: _pinEnabled,
                onChanged: (value) {
                  Navigator.pop(context);
                  _setPin(value);
                },
              ),
              ListTile(
                leading: const Icon(Icons.password_outlined),
                title: const Text('Change PIN'),
                subtitle: const Text('Set a new app PIN'),
                enabled: _pinEnabled,
                onTap: _pinEnabled
                    ? () async {
                        Navigator.pop(context);
                        final pin = await _showPinDialog();

                        if (pin != null) {
                          await _prefs.setString('app_pin', pin);

                          if (!mounted) return;

                          ScaffoldMessenger.of(this.context).showSnackBar(
                            const SnackBar(
                              content: Text('PIN updated successfully.'),
                            ),
                          );
                        }
                      }
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyName =
        {
          'INR': 'Indian Rupee (₹)',
          'USD': 'US Dollar (\$)',
          'EUR': 'Euro (€)',
        }[_currency] ??
        'Indian Rupee (₹)';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F9),
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: const Color(0xFFF7F9F9),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PersonalDetailsScreen(),
                ),
              );

              if (mounted) {
                await _loadSettings();
              }
            },
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF167D7F), Color(0xFF249A98)],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 31,
                    backgroundColor: Colors.white.withOpacity(0.18),
                    child: Text(
                      _profileName != 'My Profile' && _profileName.isNotEmpty
                          ? _profileName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _profileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          _profileEmail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Icon(Icons.edit_outlined, color: Colors.white),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'Preferences',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),

          _ProfileTile(
            icon: Icons.person_outline_rounded,
            title: 'Personal Details',
            subtitle: 'Name, email, phone and more',
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PersonalDetailsScreen(),
                ),
              );

              if (mounted) {
                await _loadSettings();
              }
            },
          ),

          _ProfileTile(
            icon: Icons.currency_rupee_rounded,
            title: 'Currency',
            subtitle: currencyName,
            onTap: _selectCurrency,
          ),

          _ProfileTile(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            subtitle: _notificationsEnabled
                ? 'Reminders and alerts enabled'
                : 'Notifications disabled',
            trailing: Switch(
              value: _notificationsEnabled,
              onChanged: _setNotifications,
            ),
            onTap: () {
              _setNotifications(!_notificationsEnabled);
            },
          ),

          _ProfileTile(
            icon: Icons.lock_outline_rounded,
            title: 'Privacy & Security',
            subtitle: _pinEnabled ? 'PIN lock enabled' : 'PIN lock disabled',
            onTap: _showSecurityInfo,
          ),

          const SizedBox(height: 22),

          const Text(
            'App',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),

          _ProfileTile(
            icon: Icons.palette_outlined,
            title: 'Appearance',
            subtitle: _theme,
            onTap: _selectTheme,
          ),

          _ProfileTile(
            icon: Icons.cloud_outlined,
            title: 'Data & Backup',
            subtitle: 'Export, restore and manage data',
            onTap: _showDataBackup,
          ),

          _ProfileTile(
            icon: Icons.info_outline_rounded,
            title: 'About Shiru',
            subtitle: 'Version 1.0.0',
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Shiru',
                applicationVersion: '1.0.0',
                applicationIcon: const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 40,
                  color: Color(0xFF167D7F),
                ),
                children: const [
                  Text('A simple and intelligent personal finance companion.'),
                ],
              );
            },
          ),

          const SizedBox(height: 24),

          Center(
            child: Text(
              'Shiru',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.outline.withOpacity(0.08)),
        boxShadow: theme.brightness == Brightness.light
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : [],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 5,
          ),

          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colorScheme.primary.withOpacity(0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: colorScheme.primary),
          ),

          title: Text(
            title,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),

          subtitle: Text(
            subtitle,
            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12),
          ),

          trailing:
              trailing ??
              Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.onSurfaceVariant,
              ),

          onTap: onTap,
        ),
      ),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _PlaceholderScreen({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 56, color: const Color(0xFF167D7F)),
              const SizedBox(height: 20),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
