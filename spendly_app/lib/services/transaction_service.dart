import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';
import 'api_service.dart';

class TransactionService with ChangeNotifier {
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;

  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;

  double get totalBalance {
    double income = 0;
    double expense = 0;
    for (var t in _transactions) {
      if (t.type == 'income') income += t.amount;
      else expense += t.amount;
    }
    return income - expense;
  }

  double get totalIncome => _transactions
      .where((t) => t.type == 'income')
      .fold(0, (sum, item) => sum + item.amount);

  double get totalExpense => _transactions
      .where((t) => t.type == 'expense')
      .fold(0, (sum, item) => sum + item.amount);

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> fetchTransactions() async {
    _isLoading = true;
    notifyListeners();

    final token = await _getToken();
    final url = Uri.parse('${ApiService.baseUrl}/index.php/transactions');
    
    try {
      final response = await http.get(url, headers: {
        ...ApiService.headers,
        'Authorization': 'Bearer $token',
      });

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _transactions = data.map((json) => TransactionModel.fromJson(json)).toList();
      }
    } catch (e) {
      print(e);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addTransaction(String type, String category, double amount, String note, String date) async {
    final token = await _getToken();
    final url = Uri.parse('${ApiService.baseUrl}/index.php/transactions/add');

    try {
      final response = await http.post(
        url,
        body: jsonEncode({
            'type': type,
            'category': category,
            'amount': amount,
            'note': note,
            'date': date
        }),
        headers: {
          ...ApiService.headers,
          'Authorization': 'Bearer $token',
        },
      );
      if(response.statusCode == 201) {
          await fetchTransactions(); // Refresh data
          return true;
      }
    } catch (e) {
      print(e);
    }
    return false;
  }

  Future<bool> deleteTransaction(int id) async {
    final token = await _getToken();
    final url = Uri.parse('${ApiService.baseUrl}/index.php/transactions/delete');

    try {
        final response = await http.post(
            url,
            body: jsonEncode({'id': id}),
            headers: {
                ...ApiService.headers,
                'Authorization': 'Bearer $token',
            }
        );
        if(response.statusCode == 200) {
            _transactions.removeWhere((t) => t.id == id);
            notifyListeners();
            return true;
        }
    } catch(e) {
        print(e);
    }
    return false;
  }
}
