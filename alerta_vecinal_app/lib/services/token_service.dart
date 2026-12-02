
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static const String _tokenKey = 'alertavecinal_jwt';

  Future<void> guardarToken(String token) async {
    await _storage.write(
      key: _tokenKey,
      value: token,
    );
  }

  Future<String?> obtenerToken() async {
    return await _storage.read(
      key: _tokenKey,
    );
  }

  Future<void> eliminarToken() async {
    await _storage.delete(
      key: _tokenKey,
    );
  }
}
