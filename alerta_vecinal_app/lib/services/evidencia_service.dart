
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'token_service.dart';

class EvidenciaService {
  static const String baseUrl =
      'http://10.0.2.2:5199/api/Evidencias';

  final TokenService _tokenService = TokenService();

  // Consultar fotografías de un reporte
  Future<List<dynamic>> obtenerEvidencias(int reporteId) async {
    final token = await _tokenService.obtenerToken();

    if (token == null || token.isEmpty) {
      throw Exception('No hay una sesión activa');
    }

    final respuesta = await http.get(
      Uri.parse('$baseUrl/reporte/$reporteId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    ).timeout(const Duration(seconds: 15));

    if (respuesta.statusCode == 200) {
      return jsonDecode(respuesta.body) as List<dynamic>;
    }

    if (respuesta.statusCode == 401) {
      throw Exception('La sesión expiró. Iniciar sesión nuevamente.');
    }

    throw Exception(
      'No se pudieron obtener las evidencias '
      '(${respuesta.statusCode})',
    );
  }

  // Subir fotografía de un reporte
  Future<Map<String, dynamic>> subirEvidencia({
    required int reporteId,
    required XFile imagen,
    String tipoEvidencia = 'Antes',
    String? descripcion,
  }) async {
    final token = await _tokenService.obtenerToken();

    if (token == null || token.isEmpty) {
      throw Exception('No hay una sesión activa');
    }

    final solicitud = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/subir'),
    );

    solicitud.headers['Authorization'] = 'Bearer $token';

    solicitud.fields['ReporteId'] = reporteId.toString();
    solicitud.fields['TipoEvidencia'] = tipoEvidencia;

    if (descripcion != null && descripcion.isNotEmpty) {
      solicitud.fields['Descripcion'] = descripcion;
    }

    solicitud.files.add(
      await http.MultipartFile.fromPath(
        'Archivo',
        imagen.path,
        filename: imagen.name,
      ),
    );

    final respuestaStream = await solicitud.send().timeout(
      const Duration(seconds: 30),
    );

    final respuesta = await http.Response.fromStream(respuestaStream);

    if (respuesta.statusCode == 200 ||
        respuesta.statusCode == 201) {
      return Map<String, dynamic>.from(
        jsonDecode(respuesta.body),
      );
    }

    if (respuesta.statusCode == 401) {
      throw Exception('La sesión expiró. Iniciar sesión nuevamente.');
    }

    if (respuesta.statusCode == 403) {
      throw Exception('No tiene permisos para subir esta evidencia.');
    }

    throw Exception(
      'No se pudo subir la fotografía '
      '(${respuesta.statusCode}): ${respuesta.body}',
    );
  }
}
