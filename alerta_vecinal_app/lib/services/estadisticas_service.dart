
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'token_service.dart';

class EstadisticasService {
  static const String baseUrl =
      'http://10.0.2.2:5199/api/Reportes';

  final TokenService _tokenService = TokenService();

  Future<Map<String, dynamic>> obtenerEstadisticas() async {
    final token = await _tokenService.obtenerToken();

    if (token == null || token.isEmpty) {
      throw Exception('No hay una sesión activa.');
    }

    final respuesta = await http
        .get(
          Uri.parse('$baseUrl/estadisticas'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (respuesta.statusCode == 200) {
      final datos = jsonDecode(respuesta.body);

      if (datos is Map<String, dynamic>) {
        return datos;
      }

      throw Exception(
        'La API devolvió un formato inesperado.',
      );
    }

    if (respuesta.statusCode == 401) {
      throw Exception(
        'La sesión expiró. Iniciar sesión nuevamente.',
      );
    }

    if (respuesta.statusCode == 403) {
      throw Exception(
        'No tiene permisos para consultar las estadísticas.',
      );
    }

    throw Exception(
      'Error al consultar estadísticas: '
      '${respuesta.statusCode}',
    );
  }
}
