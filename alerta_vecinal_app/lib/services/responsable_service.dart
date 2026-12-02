
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'token_service.dart';

class ResponsableService {
  static const String baseUrl =
      'http://10.0.2.2:5199/api/Usuarios/responsables';

  final TokenService _tokenService = TokenService();

  Future<List<dynamic>> obtenerResponsables() async {
    final token = await _tokenService.obtenerToken();

    if (token == null || token.isEmpty) {
      throw Exception('No hay una sesión activa');
    }

    final respuesta = await http
        .get(
          Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (respuesta.statusCode == 200) {
      return jsonDecode(respuesta.body) as List<dynamic>;
    }

    if (respuesta.statusCode == 401) {
      throw Exception(
        'La sesión expiró. Iniciar sesión nuevamente.',
      );
    }

    if (respuesta.statusCode == 403) {
      throw Exception(
        'Solo un Administrador puede consultar responsables.',
      );
    }

    throw Exception(
      'No se pudieron obtener los responsables '
      '(${respuesta.statusCode})',
    );
  }
}
