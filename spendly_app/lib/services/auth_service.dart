import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'api_service.dart';

  Future<bool> register(String name, String email, String password) async {
    final url = Uri.parse('${ApiService.baseUrl}/index.php/auth/register');
    try {
      final response = await http.post(
        url,
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
        headers: ApiService.headers,
      ).timeout(const Duration(seconds: 10)); // <--- Tambahkan Timeout 10 detik

      return response.statusCode == 201;
    } catch (e) {
      print("Error Register: $e"); // Cek error di terminal (Run tab)
      return false;
    }
  }

class AuthService with ChangeNotifier {
  User? _user;
  bool _isAuthenticated = false;

  User? get user => _user;
  bool get isAuthenticated => _isAuthenticated;

  Future<bool> login(String email, String password) async {
    final url = Uri.parse('${ApiService.baseUrl}/index.php/auth/login');
    try {
      final response = await http.post(
        url,
        body: jsonEncode({'email': email, 'password': password}),
        headers: ApiService.headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _user = User.fromJson(data['user']);
        String token = data['token'];
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await prefs.setString('user_name', _user!.name);
        await prefs.setString('user_email', _user!.email);

        _isAuthenticated = true;
        notifyListeners();
        return true;
      }
    } catch (e) {
      print(e);
    }
    return false;
  }

  Future<bool> register(String name, String email, String password) async {
    final url = Uri.parse('${ApiService.baseUrl}/index.php/auth/register');
    try {
      final response = await http.post(
        url,
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
        headers: ApiService.headers,
      );
      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    
    if(token != null) {
        final url = Uri.parse('${ApiService.baseUrl}/index.php/auth/logout');
        await http.post(url, headers: {
            ...ApiService.headers,
            'Authorization': 'Bearer $token'
        });
    }

    await prefs.clear();
    _isAuthenticated = false;
    _user = null;
    notifyListeners();
  }

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('token')) return;

    final token = prefs.getString('token');
    final name = prefs.getString('user_name') ?? '';
    final email = prefs.getString('user_email') ?? '';

    _user = User(id: 0, name: name, email: email, token: token);
    _isAuthenticated = true;
    notifyListeners();
  }
}
