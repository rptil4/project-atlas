import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/services/financial_service.dart';
import 'groups_screen.dart';

class PeopleSplitsScreen extends StatefulWidget {
  const PeopleSplitsScreen({super.key});

  @override
  State<PeopleSplitsScreen> createState() => _PeopleSplitsScreenState();
}

class _PeopleSplitsScreenState extends State<PeopleSplitsScreen> {
  final FinancialService _service = FinancialService();

  List<dynamic> _people = [];
  List<dynamic> _debts = [];
  List<dynamic> _groups = [];

  /// Net group balance for each person.
  /// Positive = they owe You.
  /// Negative = You owe them.
  final Map<int, double> _groupPersonBalances = {};

  /// Your combined net balance from all groups.
  double _groupOwedToMe = 0;
  double _groupIOwe = 0;

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        _service.getPeople(),
        _service.getDebts(),
        _service.getGroups(),
      ]);

      final people = results[0] as List;
      final debts = results[1] as List;
      final groups = results[2] as List;

      final Map<int, double> groupPersonBalances = {};
      double groupOwedToMe = 0;
      double groupIOwe = 0;

      // Load balances for every group.
      for (final group in groups) {
        final groupMap = Map<String, dynamic>.from(group as Map);
        final groupId = (groupMap['id'] as num).toInt();

        try {
          final balanceData = await _service.getGroupBalances(groupId);

          final balances = (balanceData['balances'] as List?) ?? [];

          for (final item in balances) {
            final balance = (item['balance'] as num?)?.toDouble() ?? 0;

            final personId = item['personId'];

            // null personId represents You.
            if (personId == null) {
              if (balance > 0) {
                groupOwedToMe += balance;
              } else if (balance < 0) {
                groupIOwe += balance.abs();
              }
              continue;
            }

            final id = (personId as num).toInt();

            groupPersonBalances[id] = (groupPersonBalances[id] ?? 0) - balance;
          }
        } catch (_) {
          // Ignore one failed group and continue loading the others.
        }
      }

      if (!mounted) return;

      setState(() {
        _people = people;
        _debts = debts;
        _groups = groups;

        _groupPersonBalances
          ..clear()
          ..addAll(groupPersonBalances);

        _groupOwedToMe = groupOwedToMe;
        _groupIOwe = groupIOwe;

        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to load people: $e')));
    }
  }

  double _amountForPerson(int personId) {
    double balance = 0;

    // Individual debts.
    for (final debt in _debts) {
      if (debt['person']?['id'] != personId) continue;
      if (debt['settled'] == true) continue;

      final amount = (debt['amount'] ?? 0).toDouble();

      if (debt['direction'] == 'THEY_OWE_ME') {
        balance += amount;
      } else {
        balance -= amount;
      }
    }

    // Group split balances.
    balance += _groupPersonBalances[personId] ?? 0;

    return balance;
  }

  double get _totalOwedToMe {
    double total = _groupOwedToMe;

    for (final debt in _debts) {
      if (debt['settled'] == true) continue;

      if (debt['direction'] == 'THEY_OWE_ME') {
        total += (debt['amount'] ?? 0).toDouble();
      }
    }

    return total;
  }

  double get _totalIOwe {
    double total = _groupIOwe;

    for (final debt in _debts) {
      if (debt['settled'] == true) continue;

      if (debt['direction'] == 'I_OWE_THEM') {
        total += (debt['amount'] ?? 0).toDouble();
      }
    }

    return total;
  }

  String _formatAmount(double amount) {
    return '₹${amount.toStringAsFixed(0)}';
  }

  Future<void> _showPersonDialog({Map<String, dynamic>? person}) async {
    final nameController = TextEditingController(text: person?['name'] ?? '');

    final phoneController = TextEditingController(text: person?['phone'] ?? '');

    final emailController = TextEditingController(text: person?['email'] ?? '');

    final notesController = TextEditingController(text: person?['notes'] ?? '');

    final isEditing = person != null;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        bool saving = false;
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(isEditing ? 'Edit Person' : 'Add Person'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Name *',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  maxLength: 16,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+()\s-]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Mobile number',
                    hintText: '10 digits or +91 98765 43210',
                    prefixIcon: Icon(Icons.phone_outlined),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Email (optional)',
                    hintText: 'name@example.com',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving ? null : () async {
                final name = nameController.text.trim();

                if (name.isEmpty) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(content: Text('Please enter a name')),
                  );
                  return;
                }

                final phoneInput = phoneController.text.trim();
                final phoneDigits = phoneInput.replaceAll(RegExp(r'\D'), '');
                if (phoneInput.isNotEmpty &&
                    !RegExp(r'^(?:[6-9]\d{9}|91[6-9]\d{9})$').hasMatch(phoneDigits)) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(content: Text('Enter a valid 10-digit mobile number (or +91 followed by 10 digits).')),
                  );
                  return;
                }

                final prefs = await SharedPreferences.getInstance();
                final normalizedPhone = phoneDigits.length == 12 &&
                        phoneDigits.startsWith('91')
                    ? phoneDigits.substring(2)
                    : phoneDigits;
                final normalizedEmail = emailController.text.trim().toLowerCase();
                final rawOwnerPhone = (prefs.getString('profile_phone') ?? '')
                    .replaceAll(RegExp(r'\D'), '');
                final ownerPhone = rawOwnerPhone.length == 12 &&
                        rawOwnerPhone.startsWith('91')
                    ? rawOwnerPhone.substring(2)
                    : rawOwnerPhone;
                final ownerEmail = (prefs.getString('account_email') ??
                        prefs.getString('profile_email') ??
                        '')
                    .trim()
                    .toLowerCase();

                // The account owner can also be entered as a participant in a
                // split. Their own contact details are valid and must not be
                // rejected as a duplicate of the signed-in account.
                final isOwnerPhone = normalizedPhone.isNotEmpty &&
                    ownerPhone.isNotEmpty &&
                    normalizedPhone == ownerPhone;
                final isOwnerEmail = normalizedEmail.isNotEmpty &&
                    ownerEmail.isNotEmpty &&
                    normalizedEmail == ownerEmail;

                final duplicate = _people.cast<Map>().any((existing) {
                  final sameRecord = isEditing &&
                      (existing['id'] as num?)?.toInt() ==
                          (person['id'] as num?)?.toInt();
                  if (sameRecord) return false;

                  final existingPhone = (existing['phone'] ?? '')
                      .toString().replaceAll(RegExp(r'\D'), '');
                  final existingEmail = (existing['email'] ?? '')
                      .toString().trim().toLowerCase();

                  final samePhone = !isOwnerPhone &&
                      normalizedPhone.isNotEmpty &&
                      existingPhone.isNotEmpty &&
                      existingPhone == normalizedPhone;
                  final sameEmail = !isOwnerEmail &&
                      normalizedEmail.isNotEmpty &&
                      existingEmail.isNotEmpty &&
                      existingEmail == normalizedEmail;
                  return samePhone || sameEmail;
                });

                if (duplicate) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('This person already exists in your list.'),
                    ),
                  );
                  return;
                }

                setDialogState(() => saving = true);
                try {
                  if (isEditing) {
                    await _service.updatePerson(
                      id: person['id'],
                      name: name,
                      phone: phoneController.text.trim().isEmpty
                          ? null
                          : phoneController.text.trim(),
                      email: emailController.text.trim().isEmpty
                          ? null
                          : emailController.text.trim(),
                      notes: notesController.text.trim().isEmpty
                          ? null
                          : notesController.text.trim(),
                    );
                  } else {
                    await _service.createPerson(
                      name: name,
                      phone: phoneController.text.trim().isEmpty
                          ? null
                          : phoneController.text.trim(),
                      email: emailController.text.trim().isEmpty
                          ? null
                          : emailController.text.trim(),
                      notes: notesController.text.trim().isEmpty
                          ? null
                          : notesController.text.trim(),
                    );
                  }

                  if (!dialogContext.mounted) return;

                  Navigator.pop(dialogContext, true);
                } catch (e) {
                  if (!dialogContext.mounted) return;
                  setDialogState(() => saving = false);

                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(content: Text('Failed to save person: $e')),
                  );
                }
              },
              child: saving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(isEditing ? 'Save' : 'Add'),
            ),
          ],
          ),
        );
      },
    );

    // Wait until the dialog route has completed its closing frame before
    // disposing controllers still referenced by its TextFields.
    await WidgetsBinding.instance.endOfFrame;
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    notesController.dispose();

    if (result == true && mounted) {
      await _loadData();
    }
  }

  Future<void> _deletePerson(Map<String, dynamic> person) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete person?'),
          content: Text('Delete ${person['name']} from your people list?'),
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
      await _service.deletePerson(person['id']);

      if (!mounted) return;

      await _loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${person['name']} deleted')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to delete person: $e')));
    }
  }

  Future<void> _openGroups() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const GroupsScreen()),
    );

    if (mounted) {
      await _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('People & Splits'),
        actions: [
          IconButton(onPressed: _loadData, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPersonDialog(),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Person'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: _people.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(24),
                      children: [
                        const SizedBox(height: 80),
                        Icon(
                          Icons.people_outline,
                          size: 72,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'No people added yet',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add friends, family or anyone you regularly split expenses with.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: () => _showPersonDialog(),
                          icon: const Icon(Icons.person_add),
                          label: const Text('Add Your First Person'),
                        ),
                      ],
                    )
                  : ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _SummaryCard(
                                title: 'You\'re owed',
                                amount: _totalOwedToMe,
                                icon: Icons.arrow_downward_rounded,
                                color: Colors.green,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _SummaryCard(
                                title: 'You owe',
                                amount: _totalIOwe,
                                icon: Icons.arrow_upward_rounded,
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'People',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ..._people.map((person) {
                          final balance = _amountForPerson(person['id']);

                          return _PersonCard(
                            name: person['name'] ?? 'Unknown',
                            phone: person['phone'],
                            balance: balance,
                            onEdit: () => _showPersonDialog(person: person),
                            onDelete: () => _deletePerson(person),
                          );
                        }),
                        const SizedBox(height: 26),

                        Text(
                          'Groups & Splits',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: _openGroups,
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Row(
                                children: [
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Icon(
                                      Icons.groups_rounded,
                                      color: theme.colorScheme.primary,
                                      size: 27,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Groups',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Split expenses and see who owes whom',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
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

class _SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(
              '₹${amount.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  final String name;
  final String? phone;
  final double balance;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PersonCard({
    required this.name,
    required this.phone,
    required this.balance,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final bool positive = balance > 0.01;
    final bool negative = balance < -0.01;

    String balanceText;

    if (!positive && !negative) {
      balanceText = 'Settled up';
    } else if (positive) {
      balanceText = 'They owe you ₹${balance.abs().toStringAsFixed(0)}';
    } else {
      balanceText = 'You owe them ₹${balance.abs().toStringAsFixed(0)}';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?'),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (phone != null && phone!.isNotEmpty) Text(phone!),
            const SizedBox(height: 3),
            Text(
              balanceText,
              style: TextStyle(
                color: positive
                    ? Colors.green
                    : negative
                    ? Colors.orange
                    : theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              onEdit();
            } else if (value == 'delete') {
              onDelete();
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }
}
).hasMatch(phoneDigits)) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(content: Text('Enter a valid 10-digit mobile number (or +91 followed by 10 digits).')),
                  );
                  return;
                }

                final normalizedName = name.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
                final normalizedPhone = phoneController.text.replaceAll(RegExp(r'\D'), '');
                final normalizedEmail = emailController.text.trim().toLowerCase();
                final duplicate = _people.cast<Map>().any((existing) {
                  final sameRecord = isEditing &&
                      (existing['id'] as num?)?.toInt() ==
                          (person['id'] as num?)?.toInt();
                  if (sameRecord) return false;

                  final existingName = (existing['name'] ?? '')
                      .toString().trim().toLowerCase()
                      .replaceAll(RegExp(r'\s+'), ' ');
                  final existingPhone = (existing['phone'] ?? '')
                      .toString().replaceAll(RegExp(r'\D'), '');
                  final existingEmail = (existing['email'] ?? '')
                      .toString().trim().toLowerCase();

                  final sameName = normalizedName.isNotEmpty &&
                      existingName == normalizedName;
                  final samePhone = normalizedPhone.isNotEmpty &&
                      existingPhone.isNotEmpty &&
                      existingPhone == normalizedPhone;
                  final sameEmail = normalizedEmail.isNotEmpty &&
                      existingEmail.isNotEmpty &&
                      existingEmail == normalizedEmail;
                  return sameName || samePhone || sameEmail;
                });

                if (duplicate) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('This person already exists in your list.'),
                    ),
                  );
                  return;
                }

                setDialogState(() => saving = true);
                try {
                  if (isEditing) {
                    await _service.updatePerson(
                      id: person['id'],
                      name: name,
                      phone: phoneController.text.trim().isEmpty
                          ? null
                          : phoneController.text.trim(),
                      email: emailController.text.trim().isEmpty
                          ? null
                          : emailController.text.trim(),
                      notes: notesController.text.trim().isEmpty
                          ? null
                          : notesController.text.trim(),
                    );
                  } else {
                    await _service.createPerson(
                      name: name,
                      phone: phoneController.text.trim().isEmpty
                          ? null
                          : phoneController.text.trim(),
                      email: emailController.text.trim().isEmpty
                          ? null
                          : emailController.text.trim(),
                      notes: notesController.text.trim().isEmpty
                          ? null
                          : notesController.text.trim(),
                    );
                  }

                  if (!dialogContext.mounted) return;

                  Navigator.pop(dialogContext, true);
                } catch (e) {
                  if (!dialogContext.mounted) return;
                  setDialogState(() => saving = false);

                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(content: Text('Failed to save person: $e')),
                  );
                }
              },
              child: saving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(isEditing ? 'Save' : 'Add'),
            ),
          ],
          ),
        );
      },
    );

    // Wait until the dialog route has completed its closing frame before
    // disposing controllers still referenced by its TextFields.
    await WidgetsBinding.instance.endOfFrame;
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    notesController.dispose();

    if (result == true) {
      _loadData();
    }
  }

  Future<void> _deletePerson(Map<String, dynamic> person) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete person?'),
          content: Text('Delete ${person['name']} from your people list?'),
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
      await _service.deletePerson(person['id']);

      if (!mounted) return;

      await _loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${person['name']} deleted')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to delete person: $e')));
    }
  }

  Future<void> _openGroups() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const GroupsScreen()),
    );

    if (mounted) {
      await _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('People & Splits'),
        actions: [
          IconButton(onPressed: _loadData, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPersonDialog(),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Person'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: _people.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(24),
                      children: [
                        const SizedBox(height: 80),
                        Icon(
                          Icons.people_outline,
                          size: 72,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'No people added yet',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add friends, family or anyone you regularly split expenses with.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: () => _showPersonDialog(),
                          icon: const Icon(Icons.person_add),
                          label: const Text('Add Your First Person'),
                        ),
                      ],
                    )
                  : ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _SummaryCard(
                                title: 'You\'re owed',
                                amount: _totalOwedToMe,
                                icon: Icons.arrow_downward_rounded,
                                color: Colors.green,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _SummaryCard(
                                title: 'You owe',
                                amount: _totalIOwe,
                                icon: Icons.arrow_upward_rounded,
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'People',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ..._people.map((person) {
                          final balance = _amountForPerson(person['id']);

                          return _PersonCard(
                            name: person['name'] ?? 'Unknown',
                            phone: person['phone'],
                            balance: balance,
                            onEdit: () => _showPersonDialog(person: person),
                            onDelete: () => _deletePerson(person),
                          );
                        }),
                        const SizedBox(height: 26),

                        Text(
                          'Groups & Splits',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: _openGroups,
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Row(
                                children: [
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Icon(
                                      Icons.groups_rounded,
                                      color: theme.colorScheme.primary,
                                      size: 27,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Groups',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Split expenses and see who owes whom',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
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

class _SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(
              '₹${amount.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  final String name;
  final String? phone;
  final double balance;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PersonCard({
    required this.name,
    required this.phone,
    required this.balance,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final bool positive = balance > 0.01;
    final bool negative = balance < -0.01;

    String balanceText;

    if (!positive && !negative) {
      balanceText = 'Settled up';
    } else if (positive) {
      balanceText = 'They owe you ₹${balance.abs().toStringAsFixed(0)}';
    } else {
      balanceText = 'You owe them ₹${balance.abs().toStringAsFixed(0)}';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?'),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (phone != null && phone!.isNotEmpty) Text(phone!),
            const SizedBox(height: 3),
            Text(
              balanceText,
              style: TextStyle(
                color: positive
                    ? Colors.green
                    : negative
                    ? Colors.orange
                    : theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              onEdit();
            } else if (value == 'delete') {
              onDelete();
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }
}
