
import 'package:geolocator/geolocator.dart';

class UbicacionService {
  Future<Position> obtenerUbicacionActual() async {
    // Verificar si los servicios de ubicación están activos.
    final gpsActivo =
        await Geolocator.isLocationServiceEnabled();

    if (!gpsActivo) {
      throw Exception(
        'El GPS está desactivado. '
        'Active la ubicación del dispositivo.',
      );
    }

    // Verificar los permisos actuales.
    LocationPermission permiso =
        await Geolocator.checkPermission();

    // Solicitar permiso si todavía no fue concedido.
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();

      if (permiso == LocationPermission.denied) {
        throw Exception(
          'Necesitamos permiso de ubicación '
          'para registrar el incidente.',
        );
      }
    }

    // El permiso fue denegado permanentemente.
    if (permiso == LocationPermission.deniedForever) {
      throw Exception(
        'El permiso de ubicación fue denegado '
        'permanentemente. Habilitar en '
        'la configuración de Android.',
      );
    }

    // Obtener la posición actual del dispositivo.
    final posicion = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );

    return posicion;
  }
}
