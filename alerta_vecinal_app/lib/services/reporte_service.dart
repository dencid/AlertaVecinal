import 'dart:convert';
import 'package:http/http.dart' as http;
import 'token_service.dart';

class ReporteService {
  static const String baseUrl = 'http://10.0.2.2:5199/api/Reportes';

  final TokenService _tokenService = TokenService();

  Future<List<dynamic>> obtenerReportes() async {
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
      throw Exception('La sesión expiró. Iniciar sesión nuevamente.');
    }

    throw Exception(
      'No se pudieron obtener los reportes (${respuesta.statusCode})',
    );
  }

  Future<List<dynamic>> obtenerMisReportes() async {
    final token = await _tokenService.obtenerToken();

    if (token == null || token.isEmpty) {
      throw Exception('No hay una sesión activa');
    }

    final respuesta = await http
        .get(
          Uri.parse('$baseUrl/mis-reportes'),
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
      throw Exception('La sesión expiró. Iniciar sesión nuevamente.');
    }

    if (respuesta.statusCode == 403) {
      throw Exception('No tiene permisos para consultar estos reportes.');
    }

    throw Exception(
      'No se pudieron obtener tus reportes (${respuesta.statusCode})',
    );
  }

  Future<Map<String, dynamic>> crearReporte({
    required int categoriaId,
    required String titulo,
    required String descripcion,
    required String direccion,
    required double latitud,
    required double longitud,
  }) async {
    final token = await _tokenService.obtenerToken();

    if (token == null || token.isEmpty) {
      throw Exception('No hay una sesión activa');
    }

    final respuesta = await http
        .post(
          Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'categoriaId': categoriaId,
            'titulo': titulo,
            'descripcion': descripcion,
            'direccion': direccion,
            'latitud': latitud,
            'longitud': longitud,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (respuesta.statusCode == 200 || respuesta.statusCode == 201) {
      return Map<String, dynamic>.from(jsonDecode(respuesta.body));
    }

    if (respuesta.statusCode == 401) {
      throw Exception('La sesión expiró. Iniciar sesión nuevamente.');
    }

    if (respuesta.statusCode == 403) {
      throw Exception('No tiene permisos para crear reportes.');
    }

    throw Exception('No se pudo crear el reporte (${respuesta.statusCode})');
  }

  // Cambiar el estado de un reporte (solo Administrador).
  Future<Map<String, dynamic>> cambiarEstado({
    required int reporteId,
    required int estadoId,
    String? observacion,
  }) async {
    final token = await _tokenService.obtenerToken();

    if (token == null || token.isEmpty) {
      throw Exception('No hay una sesión activa');
    }

    final respuesta = await http
        .put(
          Uri.parse('$baseUrl/$reporteId/estado'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'estadoId': estadoId, 'observacion': observacion}),
        )
        .timeout(const Duration(seconds: 15));

    if (respuesta.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(respuesta.body));
    }

    if (respuesta.statusCode == 401) {
      throw Exception('La sesión expiró. Iniciar sesión nuevamente.');
    }

    if (respuesta.statusCode == 403) {
      throw Exception('Solo un Administrador puede cambiar el estado.');
    }

    if (respuesta.statusCode == 404) {
      throw Exception('El reporte no existe.');
    }

    if (respuesta.statusCode == 400) {
      final datos = jsonDecode(respuesta.body);
      if (datos is Map && datos['mensaje'] != null) {
        throw Exception(datos['mensaje'].toString());
      }
    }

    throw Exception('No se pudo cambiar el estado (${respuesta.statusCode})');
  }

  // Asignar un reporte a un responsable (solo Administrador).
  Future<Map<String, dynamic>> asignarReporte({
    required int reporteId,
    required int responsableId,
    String? observacion,
  }) async {
    final token = await _tokenService.obtenerToken();

    if (token == null || token.isEmpty) {
      throw Exception('No hay una sesión activa');
    }

    final respuesta = await http
        .post(
          Uri.parse('$baseUrl/$reporteId/asignar'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'responsableId': responsableId,
            'observacion': observacion,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (respuesta.statusCode == 201) {
      return Map<String, dynamic>.from(jsonDecode(respuesta.body));
    }

    if (respuesta.statusCode == 401) {
      throw Exception('La sesión expiró. Iniciar sesión nuevamente.');
    }

    if (respuesta.statusCode == 403) {
      throw Exception('Solo un Administrador puede asignar reportes.');
    }

    if (respuesta.statusCode == 404) {
      throw Exception('El reporte no existe.');
    }

    if (respuesta.statusCode == 400 || respuesta.statusCode == 409) {
      final datos = jsonDecode(respuesta.body);

      if (datos is Map && datos['mensaje'] != null) {
        throw Exception(datos['mensaje'].toString());
      }
    }

    throw Exception('No se pudo asignar el reporte (${respuesta.statusCode})');
  }

  // Consultar reportes asignados al Responsable.

  Future<List<dynamic>> obtenerMisAsignados({bool finalizados = false}) async {
    final token = await _tokenService.obtenerToken();

    if (token == null || token.isEmpty) {
      throw Exception('No hay una sesión activa.');
    }

    final uri = Uri.parse('$baseUrl/mis-asignados')
        .replace(queryParameters: {'finalizados': finalizados.toString()});

    final respuesta = await http
        .get(
          uri,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (respuesta.statusCode == 200) {
      final datos = jsonDecode(respuesta.body);

      if (datos is List) {
        return datos;
      }

      throw Exception('La API devolvió un formato inesperado.');
    }

    if (respuesta.statusCode == 401) {
      throw Exception('La sesión expiró. Iniciar sesión nuevamente.');
    }

    if (respuesta.statusCode == 403) {
      throw Exception('No tiene permisos para consultar estos reportes.');
    }

    throw Exception(
      'Error al consultar reportes asignados: '
      '${respuesta.statusCode}',
    );
  }

  // Iniciar la atención de un reporte (solo Responsable).
  Future<Map<String, dynamic>> iniciarAtencion({required int reporteId}) async {
    final token = await _tokenService.obtenerToken();

    if (token == null || token.isEmpty) {
      throw Exception('No hay una sesión activa.');
    }

    final respuesta = await http
        .put(
          Uri.parse('$baseUrl/$reporteId/iniciar-atencion'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (respuesta.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(respuesta.body));
    }

    if (respuesta.statusCode == 401) {
      throw Exception('La sesión expiró. Iniciar sesión nuevamente.');
    }

    if (respuesta.statusCode == 403) {
      throw Exception(
        'No tiene permisos para iniciar la atención de este reporte.',
      );
    }

    if (respuesta.statusCode == 404) {
      throw Exception('El reporte no existe o no está asignado a tu usuario.');
    }

    if (respuesta.statusCode == 400 || respuesta.statusCode == 409) {
      final datos = jsonDecode(respuesta.body);

      if (datos is Map && datos['mensaje'] != null) {
        throw Exception(datos['mensaje'].toString());
      }
    }

    throw Exception(
      'No se pudo iniciar la atención '
      '(${respuesta.statusCode})',
    );
  }

  // Resolver un incidente (solo Responsable).
  Future<Map<String, dynamic>> resolverReporte({required int reporteId}) async {
    final token = await _tokenService.obtenerToken();

    if (token == null || token.isEmpty) {
      throw Exception('No hay una sesión activa.');
    }

    final respuesta = await http
        .put(
          Uri.parse('$baseUrl/$reporteId/resolver'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (respuesta.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(respuesta.body));
    }

    if (respuesta.statusCode == 401) {
      throw Exception('La sesión expiró. Iniciar sesión nuevamente.');
    }

    if (respuesta.statusCode == 403) {
      throw Exception('No tiene permisos para resolver este reporte.');
    }

    if (respuesta.statusCode == 404) {
      throw Exception('El reporte no existe o no está asignado a tu usuario.');
    }

    if (respuesta.statusCode == 400 || respuesta.statusCode == 409) {
      final datos = jsonDecode(respuesta.body);

      if (datos is Map && datos['mensaje'] != null) {
        throw Exception(datos['mensaje'].toString());
      }
    }

    throw Exception(
      'No se pudo resolver el reporte '
      '(${respuesta.statusCode})',
    );
  }

  // Consultar el historial de cambios de un reporte.
  Future<List<dynamic>> obtenerHistorial({
    required int reporteId,
  }) async {
    final token = await _tokenService.obtenerToken();

    if (token == null || token.isEmpty) {
      throw Exception('No hay una sesión activa.');
    }

    final respuesta = await http
        .get(
          Uri.parse('$baseUrl/$reporteId/historial'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (respuesta.statusCode == 200) {
      final datos = jsonDecode(respuesta.body);

      if (datos is List) {
        return datos;
      }

      throw Exception(
        'La API devolvió un formato de historial inesperado.',
      );
    }

    if (respuesta.statusCode == 401) {
      throw Exception(
        'La sesión expiró. Iniciar sesión nuevamente.',
      );
    }

    if (respuesta.statusCode == 403) {
      throw Exception(
        'No tiene permisos para consultar este historial.',
      );
    }

    if (respuesta.statusCode == 404) {
      throw Exception('El reporte no existe.');
    }

    throw Exception(
      'No se pudo obtener el historial '
      '(${respuesta.statusCode})',
    );
  }

}
