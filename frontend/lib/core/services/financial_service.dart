import 'dart:convert';

import 'api_client.dart';

class FinancialService {
  static const String _baseUrl = ApiClient.baseUrl;

  Future<List<Map<String, dynamic>>> getExpenses() async {
    final response = await ApiClient.get(Uri.parse('$_baseUrl/expenses'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load expenses: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as List;

    return data.map((item) => item as Map<String, dynamic>).toList();
  }

  Future<Map<String, dynamic>> createIncome({
    required double amount,
    required String source,
    String? note,
  }) async {
    final response = await ApiClient.post(
      Uri.parse('$_baseUrl/incomes'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'amount': amount, 'source': source, 'note': note}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('Failed to create income: ${response.statusCode}');
  }

  Future<List<Map<String, dynamic>>> getIncomes() async {
    final response = await ApiClient.get(Uri.parse('$_baseUrl/incomes'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List;

      return data.map((item) => item as Map<String, dynamic>).toList();
    }

    throw Exception('Failed to load incomes: ${response.statusCode}');
  }

  Future<void> deleteIncome(int id) async {
    final response = await ApiClient.delete(Uri.parse('$_baseUrl/incomes/$id'));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete income: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> createBudget({
    required double amount,
    required String month,
  }) async {
    final response = await ApiClient.post(
      Uri.parse('$_baseUrl/budgets'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'amount': amount, 'month': month}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('Failed to create budget: ${response.statusCode}');
  }

  Future<Map<String, dynamic>?> getBudget(String month) async {
    final response = await ApiClient.get(Uri.parse('$_baseUrl/budgets/$month'));

    if (response.statusCode == 200) {
      if (response.body == 'null' || response.body.isEmpty) {
        return null;
      }

      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('Failed to load budget: ${response.statusCode}');
  }

  Future<List<Map<String, dynamic>>> getCategoryBudgets(String month) async {
    final response = await ApiClient.get(
      Uri.parse('$_baseUrl/category-budgets?month=$month'),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load category budgets: ${response.statusCode}',
      );
    }

    final data = jsonDecode(response.body) as List;

    return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    final response = await ApiClient.get(Uri.parse('$_baseUrl/categories'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load categories: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as List;

    return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  Future<Map<String, dynamic>> createCategory({required String name}) async {
    final response = await ApiClient.post(
      Uri.parse('$_baseUrl/categories'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'system': false}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    }

    throw Exception('Failed to create category: ${response.body}');
  }

  Future<Map<String, dynamic>> updateCategory({
    required int id,
    required String name,
  }) async {
    final response = await ApiClient.put(
      Uri.parse('$_baseUrl/categories/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name}),
    );

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    }

    throw Exception('Failed to update category: ${response.body}');
  }

  Future<void> deleteCategory(int id) async {
    final response = await ApiClient.delete(Uri.parse('$_baseUrl/categories/$id'));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete category: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> saveCategoryBudget({
    required String category,
    required double amount,
    required String month,
  }) async {
    final response = await ApiClient.post(
      Uri.parse('$_baseUrl/category-budgets'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'category': category,
        'amount': amount,
        'month': month,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    }

    throw Exception('Failed to save category budget: ${response.statusCode}');
  }

  Future<Map<String, dynamic>> createExpense({
    required double amount,
    required String category,
    required int paymentMethodId,
    String? note,
  }) async {
    final response = await ApiClient.post(
      Uri.parse('$_baseUrl/expenses'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'amount': amount,
        'category': category,
        'paymentMethodId': paymentMethodId,
        'note': note,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    }

    throw Exception('Failed to create expense: ${response.statusCode}');
  }

  Future<Map<String, dynamic>> updateExpense({
    required int id,
    required double amount,
    required String category,
    required int paymentMethodId,
    String? note,
  }) async {
    final response = await ApiClient.put(
      Uri.parse('$_baseUrl/expenses/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'amount': amount,
        'category': category,
        'paymentMethodId': paymentMethodId,
        'note': note,
      }),
    );

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    }

    throw Exception('Failed to update expense: ${response.statusCode}');
  }

  Future<void> deleteExpense(int id) async {
    final response = await ApiClient.delete(Uri.parse('$_baseUrl/expenses/$id'));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete expense: ${response.statusCode}');
    }
  }

  Future<List<Map<String, dynamic>>> getRecurringBills() async {
    final response = await ApiClient.get(Uri.parse('$_baseUrl/recurring-bills'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load recurring bills: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as List;

    return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  Future<Map<String, dynamic>> createRecurringBill({
    required String name,
    required double amount,
    required String category,
    required int dueDay,
    required String frequency,
  }) async {
    final response = await ApiClient.post(
      Uri.parse('$_baseUrl/recurring-bills'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'amount': amount,
        'category': category,
        'dueDay': dueDay,
        'frequency': frequency,
        'active': true,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    }

    throw Exception('Failed to create recurring bill: ${response.statusCode}');
  }

  Future<Map<String, dynamic>> updateRecurringBill({
    required int id,
    required String name,
    required double amount,
    required String category,
    required int dueDay,
    required String frequency,
  }) async {
    final response = await ApiClient.put(
      Uri.parse('$_baseUrl/recurring-bills/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'amount': amount,
        'category': category,
        'dueDay': dueDay,
        'frequency': frequency,
        'active': true,
      }),
    );

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    }

    throw Exception('Failed to update recurring bill: ${response.statusCode}');
  }

  Future<void> deleteRecurringBill(int id) async {
    final response = await ApiClient.delete(
      Uri.parse('$_baseUrl/recurring-bills/$id'),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(
        'Failed to delete recurring bill: ${response.statusCode}',
      );
    }
  }

  Future<List<Map<String, dynamic>>> getPaymentMethods() async {
    final response = await ApiClient.get(Uri.parse('$_baseUrl/payment-methods'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load payment methods: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as List;

    return data.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  Future<Map<String, dynamic>> createPaymentMethod({
    required String name,
    required String type,
  }) async {
    final response = await ApiClient.post(
      Uri.parse('$_baseUrl/payment-methods'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'type': type}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    }

    throw Exception('Failed to create payment method: ${response.statusCode}');
  }

  Future<Map<String, dynamic>> updatePaymentMethod({
    required int id,
    required String name,
    required String type,
  }) async {
    final response = await ApiClient.put(
      Uri.parse('$_baseUrl/payment-methods/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'type': type}),
    );

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    }

    throw Exception('Failed to update payment method: ${response.statusCode}');
  }

  Future<void> deletePaymentMethod(int id) async {
    final response = await ApiClient.delete(
      Uri.parse('$_baseUrl/payment-methods/$id'),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(
        'Failed to delete payment method: ${response.statusCode}',
      );
    }
  }
  String _apiError(String action, int statusCode, String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        for (final key in ['detail', 'message', 'error', 'title']) {
          final value = decoded[key];
          if (value is String && value.trim().isNotEmpty) {
            return 'Could not $action (HTTP $statusCode): ${value.trim()}';
          }
        }
      }
    } catch (_) {
      // Keep a safe status-based message for non-JSON responses.
    }
    return 'Could not $action (HTTP $statusCode). Please try again.';
  }

  // ==================== PEOPLE ====================

  Future<List<dynamic>> getPeople() async {
    final response = await ApiClient.get(Uri.parse('$_baseUrl/people'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load people');
    }

    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> createPerson({
    required String name,
    String? phone,
    String? email,
    String? notes,
  }) async {
    final response = await ApiClient.post(
      Uri.parse('$_baseUrl/people'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'phone': phone,
        'email': email,
        'notes': notes,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(_apiError('create person', response.statusCode, response.body));
    }

    return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
  }

  Future<Map<String, dynamic>> updatePerson({
    required int id,
    required String name,
    String? phone,
    String? email,
    String? notes,
  }) async {
    final response = await ApiClient.put(
      Uri.parse('$_baseUrl/people/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'phone': phone,
        'email': email,
        'notes': notes,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(_apiError('update person', response.statusCode, response.body));
    }

    return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
  }

  Future<void> deletePerson(int id) async {
    final response = await ApiClient.delete(Uri.parse('$_baseUrl/people/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete person');
    }
  }

  // ==================== DEBTS ====================

  Future<List<dynamic>> getDebts() async {
    final response = await ApiClient.get(Uri.parse('$_baseUrl/debts'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load debts');
    }

    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> createDebt({
    required int personId,
    required double amount,
    required String direction,
    required String date,
    String? note,
  }) async {
    final response = await ApiClient.post(
      Uri.parse('$_baseUrl/debts'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'personId': personId,
        'amount': amount,
        'direction': direction,
        'date': date,
        'note': note,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to create debt');
    }

    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> settleDebt(int id) async {
    final response = await ApiClient.put(Uri.parse('$_baseUrl/debts/$id/settle'));

    if (response.statusCode != 200) {
      throw Exception('Failed to settle debt');
    }

    return jsonDecode(response.body);
  }

  Future<void> deleteDebt(int id) async {
    final response = await ApiClient.delete(Uri.parse('$_baseUrl/debts/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete debt');
    }
  }
  // ==================== GROUPS ====================

  Future<List<dynamic>> getGroups() async {
    final response = await ApiClient.get(Uri.parse('$_baseUrl/groups'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load groups');
    }

    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> getGroup(int groupId) async {
    final response = await ApiClient.get(Uri.parse('$_baseUrl/groups/$groupId'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load group');
    }

    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> createGroup({
    required String name,
    List<int> memberIds = const [],
  }) async {
    final response = await ApiClient.post(
      Uri.parse('$_baseUrl/groups'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'memberIds': memberIds}),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to create group');
    }

    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> updateGroup({
    required int groupId,
    required String name,
  }) async {
    final response = await ApiClient.put(
      Uri.parse('$_baseUrl/groups/$groupId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update group');
    }

    return jsonDecode(response.body);
  }

  Future<void> deleteGroup(int groupId) async {
    final response = await ApiClient.delete(Uri.parse('$_baseUrl/groups/$groupId'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete group');
    }
  }

  // ==================== GROUP MEMBERS ====================

  Future<Map<String, dynamic>> addGroupMember({
    required int groupId,
    required int personId,
  }) async {
    final response = await ApiClient.post(
      Uri.parse('$_baseUrl/groups/$groupId/members/$personId'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to add group member');
    }

    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> removeGroupMember({
    required int groupId,
    required int personId,
  }) async {
    final response = await ApiClient.delete(
      Uri.parse('$_baseUrl/groups/$groupId/members/$personId'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to remove group member');
    }

    return jsonDecode(response.body);
  }

  // ==================== GROUP EXPENSES ====================

  Future<List<dynamic>> getGroupExpenses(int groupId) async {
    final response = await ApiClient.get(
      Uri.parse('$_baseUrl/groups/$groupId/expenses'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load group expenses');
    }

    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> createGroupExpense({
    required int groupId,
    required String description,
    required double amount,

    // null = You
    int? paidByPersonId,

    required String splitType,

    // For EQUAL split.
    // null participant = You.
    List<int?> participantIds = const [],

    // For CUSTOM split.
    // null personId = You.
    List<Map<String, dynamic>> shares = const [],
  }) async {
    final response = await ApiClient.post(
      Uri.parse('$_baseUrl/groups/$groupId/expenses'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'description': description,
        'amount': amount,
        'paidByPersonId': paidByPersonId,
        'splitType': splitType,
        'participantIds': participantIds,
        'shares': shares,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to create group expense: ${response.body}');
    }

    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> getGroupBalances(int groupId) async {
    final response = await ApiClient.get(
      Uri.parse('$_baseUrl/groups/$groupId/expenses/balances'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load group balances');
    }

    return jsonDecode(response.body);
  }
}
