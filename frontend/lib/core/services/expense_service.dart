import 'dart:convert';

import 'api_client.dart';

class ExpenseService {
  static const String _baseUrl = ApiClient.baseUrl;

  Future<Map<String, dynamic>> createExpense({
    required double amount,
    required String category,
    int? paymentMethodId,
    String? note,
    required DateTime createdAt,
  }) async {
    final response = await ApiClient.post(
      Uri.parse('$_baseUrl/expenses'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'amount': amount, 'category': category, 'paymentMethodId': paymentMethodId, 'note': note, 'createdAt': createdAt.toIso8601String()}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('Failed to create expense: ${response.statusCode}');
  }

  Future<List<Map<String, dynamic>>> getExpenses() async {
    final response = await ApiClient.get(Uri.parse('$_baseUrl/expenses'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List;

      return data.map((item) => item as Map<String, dynamic>).toList();
    }

    throw Exception('Failed to load expenses: ${response.statusCode}');
  }
}
