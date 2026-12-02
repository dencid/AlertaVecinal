import 'package:flutter/material.dart';
import '../services/token_service.dart';
import 'login_screen.dart';
import 'reportes_comunidad_screen.dart';
import 'estadisticas_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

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
        title: const Text('Panel de administración'),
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
              const Icon(
                Icons.admin_panel_settings,
                size: 80,
                color: Color(0xFF1565C0),
              ),
              const SizedBox(height: 15),
              const Text(
                'Bienvenido, Administrador',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Gestioná los incidentes reportados por la comunidad.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 35),

              // Gestionar reportes
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.assignment,
                    color: Color(0xFF1565C0),
                  ),
                  title: const Text('Gestionar reportes'),
                  subtitle: const Text('Consultar los incidentes registrados'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ReportesComunidadScreen(
                          esAdministrador: true,
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Asignar responsables
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.assignment_ind,
                    color: Color(0xFF1565C0),
                  ),
                  title: const Text('Asignar responsables'),
                  subtitle: const Text('Asignar incidentes para su atención'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ReportesComunidadScreen(
                          esAdministrador: true,
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Estadísticas
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.bar_chart,
                    color: Color(0xFF1565C0),
                  ),
                  title: const Text('Estadísticas'),
                  subtitle: const Text(
                    'Consultar indicadores de los incidentes',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EstadisticasScreen(),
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
