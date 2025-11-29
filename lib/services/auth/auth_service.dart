import 'dart:convert';

import 'package:eaglefit_app/model/Auth/login_request.dart';
import 'package:eaglefit_app/model/Auth/register_request.dart';
import 'package:eaglefit_app/model/Auth/token_response.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl = 'http://10.0.2.2:5111/api/auth';
  final storage = const FlutterSecureStorage();

  http.Client _getHttpClient() {
    return http.Client();
  }

  Future<String> register(RegisterRequest request) async {
    try {
      final client = _getHttpClient();
      final response = await client.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.body;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Error to register');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<TokenResponse> login(LoginRequest request) async {
    try {
      final client = _getHttpClient();
      final response = await client.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final tokenResponse = TokenResponse.fromJson(data);
        await _saveTokens(tokenResponse);
        return tokenResponse;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Error to login');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<void> _saveTokens(TokenResponse response) async {
    await storage.write(key: 'access_token', value: response.accessToken);
    await storage.write(key: 'refresh_token', value: response.refreshToken);
  }

  Future<String?> getAccessToken() async {
    return await storage.read(key: 'access_token');
  }

  Future<String?> getRefreshToken() async {
    return await storage.read(key: 'refresh_token');
  }

  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    await storage.deleteAll();
  }
}
