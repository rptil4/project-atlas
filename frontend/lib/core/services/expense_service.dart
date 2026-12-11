import 'dart:convert';

import 'package:http/http.dart' as http;

class ExpenseService {
  static const String _baseUrl = 'http://localhost:8080/api/v1';

  Future<Map<String, dynamic>> createExpense({
    required double amount,
    required String category,
    String? note,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/expenses'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'amount': amount, 'category': category, 'note': note}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('Failed to create expense: ${response.statusCode}');
  }

  Future<List<Map<String, dynamic>>> getExpenses() async {
    final response = await http.get(Uri.parse('$_baseUrl/expenses'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List;

      return data.map((item) => item as Map<String, dynamic>).toList();
    }

    throw Exception('Failed to load expenses: ${response.statusCode}');
  }
}
