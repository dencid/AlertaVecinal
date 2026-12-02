
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'token_service.dart';

class CategoriaService {
  static const String baseUrl =
      'http://10.0.2.2:5199/api/Categorias';

  final TokenService _tokenService = TokenService();

  Future<List<dynamic>> obtenerCategorias() async {
    final token = await _tokenService.obtenerToken();

    if (token == null || token.isEmpty) {
      throw Exception('No hay una sesión activa');
    }

    final respuesta = await http.get(
      Uri.parse(baseUrl),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    ).timeout(const Duration(seconds: 15));

    if (respuesta.statusCode == 200) {
      return jsonDecode(respuesta.body) as List<dynamic>;
    }

    if (respuesta.statusCode == 401) {
      throw Exception('La sesión expiró. Iniciar sesión nuevamente.');
    }

    throw Exception(
      'No se pudieron obtener las categorías (${respuesta.statusCode})',
    );
  }
}
