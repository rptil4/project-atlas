import 'package:flutter/material.dart';

import '../../core/services/financial_service.dart';
import '../auth/shiru_mascot.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final FinancialService _financialService = FinancialService();

  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  String _category = 'Food';
  DateTime _date = DateTime.now();
  int? _paymentMethodId;

  bool _isSaving = false;
  bool _isLoadingCategories = true;
  bool _isLoadingPaymentMethods = true;

  final List<String> _defaultCategories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Entertainment',
    'Other',
  ];

  List<String> _categories = [];

  List<Map<String, dynamic>> _paymentMethods = [];

  @override
  void initState() {
    super.initState();

    _categories = List.from(_defaultCategories);

    _loadCategories();
    _loadPaymentMethods();
  }

  Future<void> _loadCategories() async {
    try {
      final data = await _financialService.getCategories();

      final custom = data
          .map((item) => item['name'] as String?)
          .whereType<String>()
          .where((name) => name.trim().isNotEmpty)
          .toList();

      if (!mounted) return;

      setState(() {
        _categories = {..._defaultCategories, ...custom}.toList();

        if (!_categories.contains(_category)) {
          _category = _categories.first;
        }

        _isLoadingCategories = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoadingCategories = false;
      });
    }
  }

  Future<void> _loadPaymentMethods() async {
    try {
      final data = await _financialService.getPaymentMethods();

      if (!mounted) return;

      setState(() {
        _paymentMethods = data;

        if (_paymentMethods.isNotEmpty) {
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

  Future<void> _addPaymentMethodInline() async {
    final nameController = TextEditingController();
    const types = ['Cash', 'Bank account', 'UPI', 'Credit card', 'Debit card'];
    String selectedType = 'UPI';
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add payment method'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Name', hintText: 'e.g. PhonePe UPI'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: const InputDecoration(labelText: 'Type'),
                items: types.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                onChanged: (value) { if (value != null) setDialogState(() => selectedType = value); },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty) return;
                Navigator.pop(dialogContext, {'name': nameController.text.trim(), 'type': selectedType});
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    if (result == null) return;
    try {
      final saved = await _financialService.createPaymentMethod(
        name: result['name']!,
        type: result['type']!,
      );
      if (!mounted) return;
      await _loadPaymentMethods();
      final id = (saved['id'] as num?)?.toInt();
      if (id != null && mounted) setState(() => _paymentMethodId = id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment method added')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not add payment method: $e')),
        );
      }
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null && mounted) {
      setState(() {
        _date = picked;
      });
    }
  }

  Future<void> _openCalculator() async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => const _CalculatorDialog(),
    );

    if (result != null && mounted) {
      setState(() {
        _amountController.text = result;
      });
    }
  }

  Future<void> _saveExpense() async {
    final amount = double.tryParse(_amountController.text.trim());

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
      /*
       * Your current backend Expense endpoint needs:
       * amount, category and note.
       *
       * Date/payment method will be added to the backend
       * when we build Accounts properly.
       */
      if (_paymentMethodId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a payment method')),
        );

        setState(() {
          _isSaving = false;
        });

        return;
      }

      final result = await _financialService.createExpense(
        amount: amount,
        category: _category,
        paymentMethodId: _paymentMethodId!,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      );
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Expense added successfully')),
      );

      Navigator.pop(context, result);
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
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Expense',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoadingCategories || _isLoadingPaymentMethods
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF5F2),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Row(
                      children: [
                        ShiruMascot(
                          size: 58,
                          animate: false,
                          mood: ShiruMood.attentive,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'I’m listening. Let’s keep your spending on track.',
                            style: TextStyle(
                              color: Color(0xFF176B68),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Text(
                    'How much did you spend?',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 18),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            prefixText: '₹ ',
                            labelText: 'Amount',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      SizedBox(
                        height: 56,
                        child: OutlinedButton(
                          onPressed: _openCalculator,
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Icon(Icons.calculate_outlined),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Category',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),

                  const SizedBox(height: 8),

                  DropdownButtonFormField<String>(
                    value: _category,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: _categories.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        _category = value;
                      });
                    },
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Date',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),

                  const SizedBox(height: 8),

                  InkWell(
                    onTap: _selectDate,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 17,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined, size: 20),
                          const SizedBox(width: 12),
                          Text(
                            '${_date.day.toString().padLeft(2, '0')}/'
                            '${_date.month.toString().padLeft(2, '0')}/'
                            '${_date.year}',
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Paid from',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),

                  const SizedBox(height: 8),

                  if (_paymentMethods.isEmpty)
                    OutlinedButton.icon(
                      onPressed: _addPaymentMethodInline,
                      icon: const Icon(Icons.add),
                      label: const Text('Add payment method'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        alignment: Alignment.centerLeft,
                      ),
                    )
                  else ...[
                    DropdownButtonFormField<int>(
                      value: _paymentMethodId,
                      decoration: InputDecoration(
                        hintText: 'Select payment method',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: _paymentMethods.map((method) {
                        final id = (method['id'] as num).toInt();
                        final name = method['name'] as String? ?? '';
                        return DropdownMenuItem<int>(value: id, child: Text(name));
                      }).toList(),
                      onChanged: (value) => setState(() => _paymentMethodId = value),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _addPaymentMethodInline,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add another payment method'),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                  const Text(
                    'Note',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),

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

                  const SizedBox(height: 28),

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

class _CalculatorDialog extends StatefulWidget {
  const _CalculatorDialog();

  @override
  State<_CalculatorDialog> createState() => _CalculatorDialogState();
}

class _CalculatorDialogState extends State<_CalculatorDialog> {
  String _expression = '';

  void _add(String value) {
    setState(() {
      _expression += value;
    });
  }

  void _clear() {
    setState(() {
      _expression = '';
    });
  }

  void _calculate() {
    final parts = _expression.split('+');

    if (parts.isEmpty) return;

    double total = 0;

    for (final part in parts) {
      final value = double.tryParse(part.trim());

      if (value == null) {
        return;
      }

      total += value;
    }

    Navigator.pop(context, total.toStringAsFixed(2));
  }

  @override
  Widget build(BuildContext context) {
    final buttons = [
      '1',
      '2',
      '3',
      '+',
      '4',
      '5',
      '6',
      '+',
      '7',
      '8',
      '9',
      '+',
      '0',
      '.',
      'C',
      '=',
    ];

    return AlertDialog(
      title: const Text('Calculator'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _expression.isEmpty ? '0' : _expression,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: 320,
            height: 360,
            child: GridView.builder(
              itemCount: buttons.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.2,
              ),
              itemBuilder: (_, index) {
                final value = buttons[index];

                return FilledButton(
                  onPressed: () {
                    if (value == 'C') {
                      _clear();
                    } else if (value == '=') {
                      _calculate();
                    } else {
                      _add(value);
                    }
                  },
                  child: Text(value),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
