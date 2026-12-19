import 'package:flutter/material.dart';

import '../../core/services/financial_service.dart';
import '../auth/shiru_mascot.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final FinancialService _financialService = FinancialService();

  List<Map<String, dynamic>> _methods = [];
  bool _isLoading = true;

  static const List<String> _types = [
    'Cash',
    'Bank account',
    'UPI',
    'Credit card',
    'Debit card',
  ];

  @override
  void initState() {
    super.initState();
    _loadMethods();
  }

  Future<void> _loadMethods() async {
    try {
      final methods = await _financialService.getPaymentMethods();

      if (!mounted) return;

      setState(() {
        _methods = methods;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load payment methods: $e')),
      );
    }
  }

  Future<void> _addMethod() async {
    await _showMethodDialog();
  }

  Future<void> _editMethod(Map<String, dynamic> method) async {
    await _showMethodDialog(method: method);
  }

  Future<void> _showMethodDialog({Map<String, dynamic>? method}) async {
    final nameController = TextEditingController(
      text: method?['name'] as String? ?? '',
    );

    String selectedType = method?['type'] as String? ?? _types.first;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        bool saving = false;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                method == null ? 'Add payment method' : 'Edit payment method',
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      hintText: 'e.g. SBI Savings',
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: _types.map((type) {
                      return DropdownMenuItem(value: type, child: Text(type));
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) return;

                      setDialogState(() {
                        selectedType = value;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: saving ? null : () async {
                    final name = nameController.text.trim();

                    if (name.isEmpty) return;

                    final duplicate = _methods.any((existing) {
                      final sameRecord = method != null &&
                          (existing['id'] as num?)?.toInt() ==
                              (method['id'] as num?)?.toInt();
                      if (sameRecord) return false;
                      return (existing['name'] ?? '')
                                  .toString()
                                  .trim()
                                  .toLowerCase() ==
                              name.toLowerCase() &&
                          (existing['type'] ?? '').toString() == selectedType;
                    });
                    if (duplicate) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(
                          content: Text('This payment method already exists.'),
                        ),
                      );
                      return;
                    }

                    setDialogState(() => saving = true);
                    try {
                      if (method == null) {
                        await _financialService.createPaymentMethod(
                          name: name,
                          type: selectedType,
                        );
                      } else {
                        await _financialService.updatePaymentMethod(
                          id: (method['id'] as num).toInt(),
                          name: name,
                          type: selectedType,
                        );
                      }

                      if (!dialogContext.mounted) return;

                      Navigator.pop(dialogContext, true);
                    } catch (e) {
                      if (!dialogContext.mounted) return;
                      setDialogState(() => saving = false);

                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        SnackBar(
                          content: Text('Could not save payment method: $e'),
                        ),
                      );
                    }
                  },
                  child: saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();

    if (result == true) {
      await _loadMethods();
    }
  }

  Future<void> _deleteMethod(Map<String, dynamic> method) async {
    final name = method['name'] as String? ?? 'payment method';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete payment method?'),
          content: Text(
            'Delete "$name"? Existing expenses will not be deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await _financialService.deletePaymentMethod(
        (method['id'] as num).toInt(),
      );

      await _loadMethods();

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Payment method deleted')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete payment method: $e')),
      );
    }
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'Cash':
        return Icons.payments_outlined;
      case 'Bank account':
        return Icons.account_balance_outlined;
      case 'UPI':
        return Icons.phone_android_outlined;
      case 'Credit card':
        return Icons.credit_card_outlined;
      case 'Debit card':
        return Icons.credit_card_outlined;
      default:
        return Icons.account_balance_wallet_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Payment Methods',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addMethod,
        icon: const Icon(Icons.add),
        label: const Text('Add payment method'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadMethods,
              child: _methods.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        const ShiruCoachNote(message: 'Choose how you pay so every expense has a clear trail.', mood: ShiruMood.attentive),
                        const SizedBox(height: 36),
                        Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 56,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No payment methods yet',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add cash, bank accounts, UPI or cards '
                          'to track where your expenses are paid from.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                      itemCount: _methods.length + 1,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        if (index == 0) return const ShiruCoachNote(message: 'Cash, UPI, bank or card — let’s keep your payment methods organised.', mood: ShiruMood.helpful);
                        final method = _methods[index - 1];

                        final name = method['name'] as String? ?? '';
                        final type = method['type'] as String? ?? '';

                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            leading: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F6F5),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(
                                _iconForType(type),
                                color: const Color(0xFF167D7F),
                              ),
                            ),
                            title: Text(
                              name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(type),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Edit',
                                  onPressed: () => _editMethod(method),
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                                IconButton(
                                  tooltip: 'Delete',
                                  onPressed: () => _deleteMethod(method),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
