import 'package:flutter/material.dart';

import '../../core/services/financial_service.dart';
import '../auth/shiru_mascot.dart';

class IncomeScreen extends StatefulWidget {
  const IncomeScreen({super.key});

  @override
  State<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends State<IncomeScreen> {
  final FinancialService _service = FinancialService();

  bool _isLoading = true;
  String? _errorMessage;

  List<Map<String, dynamic>> _allIncomes = [];

  DateTime _selectedMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadIncomes();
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

  List<Map<String, dynamic>> get _filteredIncomes {
    return _allIncomes.where((income) {
      final createdAt = DateTime.tryParse(
        income['createdAt']?.toString() ?? '',
      );

      if (createdAt == null) return false;

      return createdAt.year == _selectedMonth.year &&
          createdAt.month == _selectedMonth.month;
    }).toList()..sort((a, b) {
      final aDate = DateTime.tryParse(a['createdAt']?.toString() ?? '');

      final bDate = DateTime.tryParse(b['createdAt']?.toString() ?? '');

      if (aDate == null || bDate == null) return 0;

      return bDate.compareTo(aDate);
    });
  }

  double get _totalIncome {
    return _filteredIncomes.fold(
      0,
      (sum, income) => sum + ((income['amount'] as num?)?.toDouble() ?? 0),
    );
  }

  Future<void> _loadIncomes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final incomes = await _service.getIncomes();

      if (!mounted) return;

      setState(() {
        _allIncomes = incomes;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load income';
      });
    }
  }

  void _changeMonth(int amount) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + amount,
        1,
      );
    });
  }

  Future<void> _showAddIncomeDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _IncomeDialog(initialDate: DateTime(_selectedMonth.year, _selectedMonth.month, 1)),
    );

    if (result == null) return;

    try {
      await _service.createIncome(
        amount: result['amount'] as double,
        source: result['source'] as String,
        note: result['note'] as String?,
        createdAt: result['createdAt'] as DateTime,
      );

      if (!mounted) return;

      await _loadIncomes();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Income added successfully')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to add income: $e')));
    }
  }

  Future<void> _deleteIncome(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete income?'),
          content: const Text('This income entry will be permanently deleted.'),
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
        );
      },
    );

    if (confirmed != true) return;

    try {
      await _service.deleteIncome(id);

      if (!mounted) return;

      await _loadIncomes();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Income deleted')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to delete income: $e')));
    }
  }

  String _formatAmount(double amount) {
    return '₹${amount.toStringAsFixed(0)}';
  }

  String _formatDate(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '');

    if (date == null) return '';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Income')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddIncomeDialog,
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_errorMessage!),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _loadIncomes,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadIncomes,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const ShiruCoachNote(message: 'Every bit coming in deserves a place in your money picture.', mood: ShiruMood.celebrating),
                  _buildMonthSelector(theme),
                  const SizedBox(height: 20),
                  _buildTotalCard(theme),
                  const SizedBox(height: 24),
                  Text(
                    'Income history',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_filteredIncomes.isEmpty)
                    _buildEmptyState(theme)
                  else
                    ..._filteredIncomes.map(_buildIncomeTile),
                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }

  Widget _buildMonthSelector(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () => _changeMonth(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          _monthLabel(_selectedMonth),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        IconButton(
          onPressed: () => _changeMonth(1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _buildTotalCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TOTAL INCOME',
              style: theme.textTheme.labelMedium?.copyWith(
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _formatAmount(_totalIncome),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _monthLabel(_selectedMonth),
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIncomeTile(Map<String, dynamic> income) {
    final id = (income['id'] as num?)?.toInt();
    final amount = (income['amount'] as num?)?.toDouble() ?? 0;
    final source = income['source']?.toString() ?? 'Income';
    final note = income['note']?.toString();
    final createdAt = income['createdAt'];

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(child: const Icon(Icons.trending_up)),
        title: Text(
          source,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          [
            _formatDate(createdAt),
            if (note != null && note.isNotEmpty) note,
          ].join(' • '),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _formatAmount(amount),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            if (id != null)
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'delete') {
                    _deleteIncome(id);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 52,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'No income this month',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap + to add your first income.',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _IncomeDialog extends StatefulWidget {
  final DateTime initialDate;
  const _IncomeDialog({required this.initialDate});

  @override
  State<_IncomeDialog> createState() => _IncomeDialogState();
}

class _IncomeDialogState extends State<_IncomeDialog> {
  late DateTime _incomeDate;
  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();
  final _sourceController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _incomeDate = widget.initialDate;
  }

  Future<void> _selectIncomeDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _incomeDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _incomeDate = picked);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _sourceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(context, {
      'amount': double.parse(_amountController.text.trim()),
      'source': _sourceController.text.trim(),
      'note': _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      'createdAt': DateTime(_incomeDate.year, _incomeDate.month, _incomeDate.day, 12),
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Income'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₹ ',
                ),
                validator: (value) {
                  final amount = double.tryParse(value?.trim() ?? '');

                  if (amount == null || amount <= 0) {
                    return 'Enter a valid amount';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_month_outlined),
                title: const Text('Income date'),
                subtitle: Text('${_incomeDate.day}/${_incomeDate.month}/${_incomeDate.year}'),
                trailing: const Icon(Icons.edit_calendar_outlined),
                onTap: _selectIncomeDate,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _sourceController,
                decoration: const InputDecoration(
                  labelText: 'Source',
                  hintText: 'e.g. Salary',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter an income source';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
