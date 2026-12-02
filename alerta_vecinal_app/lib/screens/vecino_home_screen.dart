import 'package:flutter/material.dart';
import '../services/token_service.dart';
import '../main.dart';
import 'reportes_comunidad_screen.dart';
import 'mis_reportes_screen.dart';
import 'nuevo_reporte_screen.dart';

class VecinoHomeScreen extends StatelessWidget {
  const VecinoHomeScreen({super.key});

  Future<void> _cerrarSesion(BuildContext context) async {
    try {
      final tokenService = TokenService();
      await tokenService.eliminarToken();

      if (!context.mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const PantallaBienvenida()),
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo cerrar la sesión. Intentar nuevamente.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AlertaVecinal'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => _cerrarSesion(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 15),
            const Text(
              '¡Bienvenido a tu comunidad!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Reporta incidentes y ayuda a mejorar tu colonia.',
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 35),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.add_circle_outline,
                  color: Color(0xFF1565C0),
                  size: 35,
                ),
                title: const Text('Nuevo reporte'),
                subtitle: const Text('Registrar un incidente'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NuevoReporteScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 15),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.list_alt,
                  color: Color(0xFF1565C0),
                  size: 35,
                ),
                title: const Text('Mis reportes'),
                subtitle: const Text('Consultar mis incidentes'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MisReportesScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 15),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.location_city,
                  color: Color(0xFF1565C0),
                  size: 35,
                ),
                title: const Text('Reportes de la comunidad'),
                subtitle: const Text('Ver incidentes registrados'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ReportesComunidadScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
