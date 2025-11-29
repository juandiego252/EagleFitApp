import 'dart:convert';

import 'package:eaglefit_app/model/activities/activities_request.dart';
import 'package:eaglefit_app/model/activities/activities_response.dart';
import 'package:eaglefit_app/services/auth/auth_service.dart';
import 'package:http/http.dart' as http;

class ActivitiesService {
  static String baseUrl = 'http://10.0.2.2:5111/api/activities/summary';
  final AuthService _authService;

  ActivitiesService({AuthService? authService})
    : _authService = authService ?? AuthService();

  http.Client _getHttpClient() {
    return http.Client();
  }

  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await _authService.getAccessToken();
    if (token == null || token.isEmpty) {
      throw Exception('No hay token de autenticacióñ');
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  String _getUserIdFromToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        throw Exception('Token Invalido');
      }

      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decode = utf8.decode(base64Url.decode(normalized));
      final payloadMap = json.decode(decode);

      print('Claims del token: $payloadMap');

      final userId =
          payloadMap['nameid'] ??
          payloadMap['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier'] ??
          payloadMap['sub'] ??
          '';
      print('UserId extraido: $userId');

      return userId;
    } catch (e) {
      throw Exception('Error al decodificar token: $e');
    }
  }

  // Convertir string de período a número
  int _getPeriodValue(String period) {
    switch (period.toLowerCase()) {
      case 'day':
        return 1;
      case 'week':
        return 0;
      case 'month':
        return 2;
      default:
        return 0; // week por defecto
    }
  }

  Future<ActivitiesResponse> getActivities({String period = 'week'}) async {
    final client = _getHttpClient();
    try {
      final headers = await _getAuthHeaders();
      final token = await _authService.getAccessToken();
      final userId = _getUserIdFromToken(token!);
      final periodValue = _getPeriodValue(period);

      if (userId.isEmpty) {
        throw Exception('No se pudo obtener el ID del usuario del token');
      }

      final url = Uri.parse('$baseUrl?period=$periodValue');

      final response = await client.get(url, headers: headers);

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return ActivitiesResponse.fromJson(jsonResponse);
      } else if (response.statusCode == 401) {
        throw Exception('Token expirado o invalido');
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Error al obtener actividades');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    } finally {
      client.close();
    }
  }

  Future<void> createActivity(ActivitiesRequest request) async {
    final client = _getHttpClient();
    try {
      final headers = await _getAuthHeaders();
      final url = Uri.parse('http://10.0.2.2:5111/api/activities');

      final response = await client.post(
        url,
        headers: headers,
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      } else if (response.statusCode == 401) {
        throw Exception('Token expirado o invalido');
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Error al crear actividad');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    } finally {
      client.close();
    }
  }
}
