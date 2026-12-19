import 'package:flutter/material.dart';

import '../../core/services/financial_service.dart';
import '../../core/utils/money_utils.dart';
import '../auth/shiru_mascot.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final FinancialService _service = FinancialService();

  bool _loading = true;

  List<dynamic> _groups = [];
  List<dynamic> _people = [];

  @override
  void initState() {
    super.initState();
    _loadGroups();
  }

  Future<void> _loadGroups() async {
    try {
      final results = await Future.wait([
        _service.getGroups(),
        _service.getPeople(),
      ]);

      if (!mounted) return;

      setState(() {
        _groups = results[0] as List<dynamic>;
        _people = results[1] as List<dynamic>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to load groups: $e')));
    }
  }

  Future<void> _createGroup() async {
    final nameController = TextEditingController();
    final selectedPeople = <int>{};

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        bool saving = false;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Create Group'),

              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: nameController,
                        autofocus: true,
                        decoration: const InputDecoration(
                          labelText: 'Group name',
                          hintText: 'e.g. Goa Trip',
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 24),

                      const Text(
                        'Select members',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      if (_people.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'No people found. Add people first from People & Splits.',
                          ),
                        )
                      else
                        ..._people.map((person) {
                          final id = (person['id'] as num).toInt();
                          final name = person['name']?.toString() ?? 'Person';

                          return CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(name),
                            value: selectedPeople.contains(id),
                            onChanged: (checked) {
                              setDialogState(() {
                                if (checked == true) {
                                  selectedPeople.add(id);
                                } else {
                                  selectedPeople.remove(id);
                                }
                              });
                            },
                          );
                        }),
                    ],
                  ),
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    FocusScope.of(dialogContext).unfocus();
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancel'),
                ),

                FilledButton(
                  onPressed: saving ? null : () async {
                    final name = nameController.text.trim();

                    if (name.isEmpty) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(content: Text('Enter a group name')),
                      );
                      return;
                    }

                    final normalizedName = name.toLowerCase().replaceAll(
                      RegExp(r'\\s+'),
                      ' ',
                    );
                    final duplicate = _groups.any((group) =>
                        (group['name'] ?? '')
                            .toString()
                            .trim()
                            .toLowerCase()
                            .replaceAll(RegExp(r'\\s+'), ' ') ==
                        normalizedName);
                    if (duplicate) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(
                          content: Text('A group with this name already exists.'),
                        ),
                      );
                      return;
                    }

                    setDialogState(() => saving = true);
                    try {
                      await _service.createGroup(
                        name: name,
                        memberIds: selectedPeople.toList(),
                      );

                      if (!dialogContext.mounted) return;

                      // Release the TextField focus before its route is removed.
                      FocusScope.of(dialogContext).unfocus();
                      Navigator.pop(dialogContext, true);
                    } catch (e) {
                      if (!dialogContext.mounted) return;
                      setDialogState(() => saving = false);

                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        SnackBar(content: Text('Could not create group: $e')),
                      );
                    }
                  },
                  child: saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );

    // EditableText may still receive a final focus/composing callback
    // during the dialog's reverse transition. Dispose only after that frame.
    FocusManager.instance.primaryFocus?.unfocus();
    await WidgetsBinding.instance.endOfFrame;
    nameController.dispose();

    if (result == true && mounted) {
      await _loadGroups();
    }
  }

  Future<void> _deleteGroup(Map<String, dynamic> group) async {
    final id = (group['id'] as num).toInt();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete group?'),
          content: Text(
            'Delete "${group['name'] ?? 'this group'}" and its group expenses?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await _service.deleteGroup(id);

      if (!mounted) return;

      await _loadGroups();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not delete group: $e')));
    }
  }

  Future<void> _openGroup(Map<String, dynamic> group) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GroupDetailsScreen(group: group)),
    );

    if (mounted) {
      await _loadGroups();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Groups',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createGroup,
        icon: const Icon(Icons.group_add_rounded),
        label: const Text('Create Group'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadGroups,
              child: _groups.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(24),
                      children: [
                        const ShiruCoachNote(message: 'Trips, dinners and shared plans are easier when we keep the split clear.', mood: ShiruMood.friendly),
                        const SizedBox(height: 40),
                        Icon(
                          Icons.groups_rounded,
                          size: 64,
                          color: Theme.of(context).colorScheme.primary
                              .withValues(alpha: 0.7),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'No groups yet',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Create a group for trips, dinners, roommates or shared expenses.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      itemCount: _groups.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) return const ShiruCoachNote(message: 'Let’s keep everyone’s share fair and easy to follow.', mood: ShiruMood.helpful);
                        final group = _groups[index - 1];

                        final members = (group['members'] as List?) ?? [];

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            leading: CircleAvatar(
                              child: Text(
                                (group['name'] as String? ?? 'G')
                                    .substring(0, 1)
                                    .toUpperCase(),
                              ),
                            ),
                            title: Text(
                              group['name'] as String? ?? 'Unnamed group',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              '${members.length + 1} member${members.length == 0 ? '' : 's'}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _deleteGroup(group),
                                ),
                                const Icon(Icons.chevron_right_rounded),
                              ],
                            ),
                            onTap: () => _openGroup(group),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}

// ============================================================================
// GROUP DETAILS
// ============================================================================

class GroupDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> group;

  const GroupDetailsScreen({super.key, required this.group});

  @override
  State<GroupDetailsScreen> createState() => _GroupDetailsScreenState();
}

class _GroupDetailsScreenState extends State<GroupDetailsScreen> {
  final FinancialService _service = FinancialService();

  bool _loading = true;

  Map<String, dynamic>? _group;
  List<Map<String, dynamic>> _expenses = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  int get _groupId => (widget.group['id'] as num).toInt();

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        _service.getGroup(_groupId),
        _service.getGroupExpenses(_groupId),
      ]);

      if (!mounted) return;

      setState(() {
        _group = Map<String, dynamic>.from(results[0] as Map);
        _expenses = List<Map<String, dynamic>>.from(results[1] as List);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not load group: $e')));
    }
  }

  Future<void> _addExpense() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddGroupExpenseScreen(group: _group ?? widget.group),
      ),
    );

    if (result == true && mounted) {
      await _load();
    }
  }

  Future<void> _showBalances() async {
    try {
      final data = await _service.getGroupBalances(_groupId);

      if (!mounted) return;

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _BalancesSheet(data: data),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not load balances: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final groupName =
        _group?['name'] as String? ??
        widget.group['name'] as String? ??
        'Group';

    final members =
        (_group?['members'] as List?) ??
        (widget.group['members'] as List?) ??
        [];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          groupName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Balances',
            icon: const Icon(Icons.account_balance_wallet_outlined),
            onPressed: _showBalances,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addExpense,
        icon: const Icon(Icons.receipt_long_rounded),
        label: const Text('Add Expense'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                children: [
                  _SectionCard(
                    title: 'Members',
                    icon: Icons.people_alt_rounded,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        const Chip(
                          avatar: Icon(Icons.person, size: 18),
                          label: Text('You'),
                        ),
                        ...members.map(
                          (member) => Chip(
                            avatar: const Icon(Icons.person_outline, size: 18),
                            label: Text(member['name'] as String? ?? 'Person'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: 'Expenses',
                    icon: Icons.receipt_long_rounded,
                    child: _expenses.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Center(child: Text('No group expenses yet')),
                          )
                        : Column(
                            children: _expenses.map((expense) {
                              final amount =
                                  (expense['amount'] as num?)?.toDouble() ?? 0;

                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  child: const Icon(Icons.receipt_outlined),
                                ),
                                title: Text(
                                  expense['description'] as String? ??
                                      'Expense',
                                ),
                                subtitle: Text(
                                  'Paid by ${expense['paidBy'] ?? 'You'}',
                                ),
                                trailing: Text(
                                  '?${amount.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}

// ============================================================================
// ADD GROUP EXPENSE
// ============================================================================

class AddGroupExpenseScreen extends StatefulWidget {
  final Map<String, dynamic> group;

  const AddGroupExpenseScreen({super.key, required this.group});

  @override
  State<AddGroupExpenseScreen> createState() => _AddGroupExpenseScreenState();
}

class _AddGroupExpenseScreenState extends State<AddGroupExpenseScreen> {
  final FinancialService _service = FinancialService();

  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();

  bool _saving = false;

  String _splitType = 'EQUAL';

  int? _paidBy;

  final Set<int?> _participants = <int?>{};

  final Map<int?, TextEditingController> _customControllers = {};

  int get _groupId => (widget.group['id'] as num).toInt();

  List<Map<String, dynamic>> get _members {
    final raw = (widget.group['members'] as List?) ?? [];

    return raw.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  @override
  void initState() {
    super.initState();

    // Select You + all group members by default.
    _participants.add(null);

    for (final person in _members) {
      final id = (person['id'] as num).toInt();
      _participants.add(id);
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();

    for (final controller in _customControllers.values) {
      controller.dispose();
    }

    super.dispose();
  }

  TextEditingController _customController(int? personId) {
    return _customControllers.putIfAbsent(
      personId,
      () => TextEditingController(),
    );
  }

  Future<void> _save() async {
    final description = _descriptionController.text.trim();
    final amountPaise = MoneyUtils.parsePaise(_amountController.text);
    final amount = amountPaise == null ? null : amountPaise / 100.0;

    if (description.isEmpty) {
      _showError('Enter what the expense was for.');
      return;
    }
    if (amountPaise == null || amountPaise <= 0) {
      _showError('Enter a valid amount (up to two decimal places).');
      return;
    }
    if (_participants.isEmpty) {
      _showError('Select at least one participant.');
      return;
    }

    final List<Map<String, dynamic>> shares = [];
    if (_splitType == 'CUSTOM') {
      var totalPaise = 0;
      for (final personId in _participants) {
        final sharePaise = MoneyUtils.parsePaise(_customController(personId).text);
        if (sharePaise == null) {
          _showError('Enter a valid share (zero or more, up to two decimals) for everyone.');
          return;
        }
        totalPaise += sharePaise;
        shares.add({'personId': personId, 'amount': sharePaise / 100.0});
      }
      if (totalPaise != amountPaise) {
        _showError('Custom shares must add up to ' + MoneyUtils.formatRupees(amount!) + '.');
        return;
      }
    }

    setState(() { _saving = true; });
    try {
      await _service.createGroupExpense(
        groupId: _groupId,
        description: description,
        amount: amount!,
        paidByPersonId: _paidBy,
        splitType: _splitType,
        participantIds: _participants.toList(),
        shares: shares,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() { _saving = false; });
      _showError(e.toString());
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Group Expense')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const CircularProgressIndicator()
                : const Text('Save Expense'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _descriptionController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'What was it for?',
              hintText: 'Dinner, hotel, cab...',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Total amount',
              prefixText: '? ',
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Paid by',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int?>(
            initialValue: _paidBy,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: [
              const DropdownMenuItem<int?>(value: null, child: Text('You')),
              ..._members.map(
                (person) => DropdownMenuItem<int?>(
                  value: (person['id'] as num).toInt(),
                  child: Text(person['name'] as String? ?? 'Person'),
                ),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _paidBy = value;
              });
            },
          ),
          const SizedBox(height: 24),
          const Text(
            'Split type',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'EQUAL',
                label: Text('Equal'),
                icon: Icon(Icons.balance),
              ),
              ButtonSegment(
                value: 'CUSTOM',
                label: Text('Custom'),
                icon: Icon(Icons.tune),
              ),
            ],
            selected: {_splitType},
            onSelectionChanged: (value) {
              setState(() {
                _splitType = value.first;
              });
            },
          ),
          const SizedBox(height: 24),
          const Text(
            'Participants',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            value: _participants.contains(null),
            title: const Text('You'),
            contentPadding: EdgeInsets.zero,
            onChanged: (value) {
              setState(() {
                if (value == true) {
                  _participants.add(null);
                } else {
                  _participants.remove(null);
                }
              });
            },
          ),
          ..._members.map((person) {
            final id = (person['id'] as num).toInt();

            return CheckboxListTile(
              value: _participants.contains(id),
              title: Text(person['name'] as String? ?? 'Person'),
              contentPadding: EdgeInsets.zero,
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    _participants.add(id);
                  } else {
                    _participants.remove(id);
                  }
                });
              },
            );
          }),
          if (_splitType == 'CUSTOM') ...[
            const SizedBox(height: 16),
            const Text(
              'Custom shares',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ..._participants.map((personId) {
              final name = personId == null
                  ? 'You'
                  : _members.firstWhere(
                          (person) => (person['id'] as num).toInt() == personId,
                          orElse: () => {'name': 'Person'},
                        )['name']
                        as String;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: _customController(personId),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: name,
                    prefixText: '? ',
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

// ============================================================================
// BALANCES
// ============================================================================

class _BalancesSheet extends StatelessWidget {
  final Map<String, dynamic> data;

  const _BalancesSheet({required this.data});

  String _amount(dynamic value) {
    final amount = (value as num?)?.toDouble() ?? 0;
    return '?${amount.abs().toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final balances = (data['balances'] as List?) ?? [];

    final settlements = (data['settlements'] as List?) ?? [];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Balances',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...balances.map((item) {
              final balance = (item['balance'] as num?)?.toDouble() ?? 0;

              final name = item['person'] as String? ?? 'You';

              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  child: Text(name.substring(0, 1).toUpperCase()),
                ),
                title: Text(name),
                trailing: Text(
                  balance.abs() < 0.01
                      ? 'Settled'
                      : balance > 0
                      ? '+${_amount(balance)}'
                      : '-${_amount(balance)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: balance > 0
                        ? Colors.green
                        : balance < 0
                        ? Colors.orange
                        : null,
                  ),
                ),
              );
            }),
            if (settlements.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Suggested settlements',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...settlements.map((item) {
                final from = item['from'] as String? ?? 'Someone';

                final to = item['to'] as String? ?? 'Someone';

                final amount = (item['amount'] as num?)?.toDouble() ?? 0;

                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.swap_horiz_rounded),
                    title: Text('$from ? $to'),
                    trailing: Text(
                      '?${amount.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}
