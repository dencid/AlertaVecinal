
import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl =
      'http://10.0.2.2:5199/api/Usuarios';

  Future<Map<String, dynamic>> iniciarSesion(
    String correo,
    String password,
  ) async {
    final url = Uri.parse('$baseUrl/login');

    final respuesta = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'correo': correo,
        'password': password,
      }),
    ).timeout(const Duration(seconds: 15));

    final datos = jsonDecode(respuesta.body);

    if (respuesta.statusCode == 200) {
      return Map<String, dynamic>.from(datos);
    }

    throw Exception(
      datos is Map && datos['mensaje'] != null
          ? datos['mensaje'].toString()
          : 'No se pudo iniciar sesión',
    );
  }

  Future<Map<String, dynamic>> registrarVecino({
    required String nombre,
    required String correo,
    required String password,
    String? telefono,
  }) async {
    final url = Uri.parse('$baseUrl/registro');

    final respuesta = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'nombre': nombre.trim(),
        'correo': correo.trim().toLowerCase(),
        'password': password,
        'telefono': telefono?.trim().isEmpty == true
            ? null
            : telefono?.trim(),
      }),
    ).timeout(const Duration(seconds: 15));

    final datos = jsonDecode(respuesta.body);

    if (respuesta.statusCode == 201) {
      return Map<String, dynamic>.from(datos);
    }

    String mensaje = 'No se pudo registrar el usuario';

    if (datos is Map) {
      if (datos['mensaje'] != null) {
        mensaje = datos['mensaje'].toString();
      } else if (datos['errors'] is Map) {
        final errores = datos['errors'] as Map;
        if (errores.isNotEmpty) {
          final primerError = errores.values.first;
          if (primerError is List && primerError.isNotEmpty) {
            mensaje = primerError.first.toString();
          }
        }
      }
    }

    throw Exception(mensaje);
  }
}
