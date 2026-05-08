// lib/services/auth_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _baseUrl = 'https://library-api-lime.vercel.app/api';

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('accessToken');
  }

  static Future<void> _saveSession(
    String token,
    Map<String, dynamic> userData,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('accessToken', token);
    await prefs.setString('user', jsonEncode(userData));
  }

  // Helper: Hapus session saat logout
  static Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('accessToken');
    await prefs.remove('user');
  }

  // 1. Fungsi Register (Create)
  static Future<Map<String, dynamic>> register(
    Map<String, dynamic> userData,
  ) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(userData),
    );

    if (response.statusCode == 201) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      // Asumsikan response: { "data": { "accessToken": "...", "user": {...} } }
      final String? token = data['data']?['accessToken'];
      final user = data['data']?['user'];

      if (token != null && user != null) {
        await _saveSession(token, user);
      }
      return data;
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Register failed');
    }
  }

  // 2. Fungsi Login
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final String? token = data['data']?['accessToken'];
      final user = data['data']?['user'];

      if (token != null && user != null) {
        await _saveSession(token, user);
        // Simpan role dan userId juga untuk kemudahan akses
        await _saveUserMetadata(user);
      }
      return data;
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Login failed');
    }
  }

  // Helper untuk menyimpan metadata user
  static Future<void> _saveUserMetadata(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    if (user['role'] != null) {
      await prefs.setString('userRole', user['role']);
    }
    if (user['_id'] != null) {
      await prefs.setString('userId', user['_id']);
    }
  }

  // 3. Ambil Profil User (Read)
  static Future<Map<String, dynamic>> getCurrentUser() async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('$_baseUrl/auth/me'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data'];
    } else {
      throw Exception('Failed to load user profile');
    }
  }

  // 4. Update Profil User
  static Future<Map<String, dynamic>> updateUserProfile(
    Map<String, dynamic> updatedData,
  ) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.put(
      Uri.parse('$_baseUrl/members/profile'), // ← endpoint baru
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(updatedData),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      // Update data di SharedPreferences setelah sukses (asumsikan data['data'] berisi user terbaru)
      final updatedUser = data['data'];
      if (updatedUser != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user', jsonEncode(updatedUser));
      }
      return data;
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Update profile failed');
    }
  }

  // 5. Logout
  static Future<void> logout() async {
    final token = await getToken();
    if (token != null) {
      try {
        await http.post(
          Uri.parse('$_baseUrl/auth/logout'),
          headers: {'Authorization': 'Bearer $token'},
        );
      } catch (e) {
        // Ignore error from logout endpoint, tetap hapus session lokal
      }
    }
    await _clearSession();
  }

  // Di dalam AuthService
  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userRole');
  }
}
