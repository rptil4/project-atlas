import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/services/auth_service.dart';
import 'core/services/auth_state.dart';
import 'features/auth/auth_screen.dart';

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

final ValueNotifier<ThemeMode> atlasThemeModeNotifier = ValueNotifier(
  ThemeMode.light,
);
void main() {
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
          title: 'Project Atlas',

          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF167D7F),
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: const Color(0xFFF7F9F9),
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
                    'Enter your PIN to unlock Atlas',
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

  final List<Widget> _screens = const [
    HomeScreen(),
    _MoneyScreen(),
    SmartActionScreen(),
    _AiScreen(),
    PeopleSplitsScreen(),
    _ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Money',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Add',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'Ask',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_alt_outlined),
            selectedIcon: Icon(Icons.people_alt),
            label: 'Shared',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Me',
          ),
        ],
      ),
    );
  }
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

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
        children: [
          // ---------------------------------------------------------------
          // HEADER
          // ---------------------------------------------------------------

          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Money',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Your financial command center',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F5F4),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.more_horiz_rounded,
                  color: Color(0xFF167D7F),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // ---------------------------------------------------------------
          // FINANCIAL SNAPSHOT
          // ---------------------------------------------------------------
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF167D7F), Color(0xFF249A98)],
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Available to spend',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                const Text(
                  '₹0',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),

                const SizedBox(height: 3),

                const Text(
                  'This month',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),

                const SizedBox(height: 18),

                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: 0,
                    minHeight: 7,
                    backgroundColor: Colors.white.withOpacity(0.18),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Set your income and budget to track your spending',
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),

          const SizedBox(height: 26),

          // ---------------------------------------------------------------
          // QUICK ACTIONS
          // ---------------------------------------------------------------
          Text(
            'Quick actions',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _MoneyActionCard(
                  icon: Icons.arrow_upward_rounded,
                  title: 'Expense',
                  subtitle: 'Add expense',
                  onTap: () {
                    _open(context, const AddExpenseScreen());
                  },
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _MoneyActionCard(
                  icon: Icons.arrow_downward_rounded,
                  title: 'Income',
                  subtitle: 'Add income',
                  onTap: () {
                    _open(context, const income.IncomeScreen());
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          // ---------------------------------------------------------------
          // MONEY MANAGEMENT
          // ---------------------------------------------------------------
          Row(
            children: [
              Expanded(
                child: Text(
                  'Money management',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),

              Text(
                '4 tools',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // PEOPLE & SPLITS
          _MoneyMenuTile(
            icon: Icons.people_alt_rounded,
            title: 'People & Splits',
            subtitle: 'Track debts, groups and shared expenses',
            onTap: () {
              _open(context, const PeopleSplitsScreen());
            },
          ),

          // BUDGETS
          _MoneyMenuTile(
            icon: Icons.account_balance_wallet_rounded,
            title: 'Budgets',
            subtitle: 'Plan and manage your monthly spending',
            onTap: () {
              _open(
                context,
                budget.BudgetScreen(
                  month:
                      '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}',
                ),
              );
            },
          ),

          // CATEGORIES
          _MoneyMenuTile(
            icon: Icons.category_rounded,
            title: 'Categories',
            subtitle: 'See where your money goes',
            onTap: () {
              _open(context, const CategoryBudgetScreen());
            },
          ),

          // RECURRING BILLS
          _MoneyMenuTile(
            icon: Icons.event_repeat_rounded,
            title: 'Recurring Bills',
            subtitle: 'Track upcoming and repeating payments',
            onTap: () {
              _open(context, const RecurringBillsScreen());
            },
          ),

          const SizedBox(height: 10),

          // ---------------------------------------------------------------
          // BOTTOM INFO CARD
          // ---------------------------------------------------------------
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF7F6),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFD8EEEC)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF167D7F),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.insights_rounded,
                    color: Colors.white,
                    size: 21,
                  ),
                ),

                const SizedBox(width: 14),

                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stay on top of your money',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Track spending, budgets and shared expenses from one place.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.35,
                          color: Color(0xFF5F6F6F),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MoneyActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MoneyActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: 122,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE8F8F6), Color(0xFFF5FBFA)],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFD8EEEC)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(icon, color: const Color(0xFF167D7F), size: 20),
                  ),

                  const Spacer(),

                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 17,
                    color: Color(0xFF557070),
                  ),
                ],
              ),

              const Spacer(),

              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoneyMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MoneyMenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE1ECEA)),
            ),
            child: Row(
              children: [
                // ICON

                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7F5F4),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(icon, color: const Color(0xFF167D7F), size: 22),
                ),

                const SizedBox(width: 14),

                // TEXT
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.3,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // ARROW
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F6F5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: Color(0xFF405050),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
} // -----------------------------------------------------------------------------
// SMART ACTION
// -----------------------------------------------------------------------------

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
      'Hi! I’m Atlas. Ask me about your income, spending or balance.';

  List<Map<String, dynamic>> _expenseData = [];

  @override
  void initState() {
    super.initState();
    _loadFinancialData();
  }

  Future<void> _loadFinancialData() async {
    try {
      final incomes = await _service.getIncomes();
      final expenses = await _service.getExpenses();

      double incomeTotal = 0;
      double expenseTotal = 0;

      for (final income in incomes) {
        incomeTotal += (income['amount'] as num?)?.toDouble() ?? 0;
      }

      for (final expense in expenses) {
        expenseTotal += (expense['amount'] as num?)?.toDouble() ?? 0;
      }

      if (!mounted) return;

      setState(() {
        _income = incomeTotal;
        _expenses = expenseTotal;
        _expenseData = expenses;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _answer = 'I couldn’t load your financial data right now.';
      });
    }
  }

  String _money(double value) {
    return '₹${value.toStringAsFixed(0)}';
  }

  void _ask(String question) {
    final message = question.trim();

    if (message.isEmpty) return;

    final q = message.toLowerCase();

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
        final category = expense['category']?.toString() ?? 'Other';

        final amount = (expense['amount'] as num?)?.toDouble() ?? 0;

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
    } else if (q.contains('hello') || q.contains('hi') || q.contains('hey')) {
      response =
          'Hey! 👋 I’m Atlas. Ask me anything about your spending, '
          'income, balance or categories.';
    } else if (q.contains('thank')) {
      response = 'You’re welcome! 😊';
    } else {
      response =
          'I can help you understand your finances. '
          'Try asking about your spending, income, balance, '
          'or highest spending category.';
    }

    setState(() {
      _answer = response;
    });

    // Clear the input after sending.
    _controller.clear();
  }

  void _sendMessage() {
    final message = _controller.text.trim();

    if (message.isEmpty) return;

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
                child: const Icon(Icons.auto_awesome, color: Color(0xFF167D7F)),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Atlas AI',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Your financial assistant',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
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
                const CircleAvatar(
                  backgroundColor: Color(0xFFE7F5F4),
                  child: Icon(Icons.auto_awesome, color: Color(0xFF167D7F)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    _loading ? 'Analyzing your finances...' : _answer,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Text(
            'Ask Atlas',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: _controller,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) {
              _sendMessage();
            },
            decoration: InputDecoration(
              hintText: 'Ask Atlas anything...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              suffixIcon: IconButton(
                icon: const Icon(Icons.send_rounded, color: Color(0xFF167D7F)),
                onPressed: _sendMessage,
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
  String _profileEmail = 'Manage your Atlas experience';
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _notificationsEnabled = _prefs.getBool('notifications_enabled') ?? true;
      _pinEnabled = _prefs.getBool('pin_enabled') ?? false;
      _currency = _prefs.getString('currency') ?? 'INR';
      _theme = _prefs.getString('theme') ?? 'Light';
      _profileName = _prefs.getString('profile_name') ?? 'My Profile';

      _profileEmail =
          _prefs.getString('profile_email') ?? 'Manage your Atlas experience';
    });
  }

  Future<void> _setNotifications(bool value) async {
    await _prefs.setBool('notifications_enabled', value);

    if (!mounted) return;

    setState(() {
      _notificationsEnabled = value;
    });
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
                  subtitle: const Text('Export your Atlas settings and data'),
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
                  subtitle: const Text('Restore a previous Atlas backup'),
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
                subtitle: const Text('Require a PIN when opening Atlas'),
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
            title: 'About Atlas',
            subtitle: 'Version 1.0.0',
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Project Atlas',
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
              'Project Atlas',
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
