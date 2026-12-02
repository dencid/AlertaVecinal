
import 'dart:convert';
import 'package:http/http.dart' as http;

class EstadoService {
  static const String baseUrl = 'http://10.0.2.2:5199/api/Estados';

  Future<List<dynamic>> obtenerEstados() async {
    final respuesta = await http
        .get(
          Uri.parse(baseUrl),
          headers: {
            'Content-Type': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (respuesta.statusCode == 200) {
      return jsonDecode(respuesta.body) as List<dynamic>;
    }

    throw Exception(
      'No se pudieron obtener los estados (${respuesta.statusCode})',
    );
  }
}
