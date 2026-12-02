import 'package:flutter/material.dart';
import '../services/token_service.dart';
import 'login_screen.dart';
import 'mis_reportes_asignados_screen.dart';

class ResponsableHomeScreen extends StatelessWidget {
  const ResponsableHomeScreen({super.key});

  Future<void> _cerrarSesion(BuildContext context) async {
    final tokenService = TokenService();

    await tokenService.eliminarToken();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel del Responsable'),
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.engineering, size: 85, color: Color(0xFF1565C0)),

              const SizedBox(height: 20),

              const Text(
                'Bienvenido, Responsable',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              const Text(
                'Consultar y atender los incidentes asignados.',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 35),

              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.assignment,
                    color: Color(0xFF1565C0),
                  ),
                  title: const Text('Mis reportes asignados'),
                  subtitle: const Text(
                    'Consultar incidentes pendientes de atención',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const MisReportesAsignadosScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
