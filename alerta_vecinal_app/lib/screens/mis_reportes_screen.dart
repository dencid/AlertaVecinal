
import 'package:flutter/material.dart';
import '../services/reporte_service.dart';
import 'detalle_reporte_screen.dart';

class MisReportesScreen extends StatefulWidget {
  const MisReportesScreen({super.key});

  @override
  State<MisReportesScreen> createState() =>
      _MisReportesScreenState();
}

class _MisReportesScreenState extends State<MisReportesScreen> {
  final ReporteService _reporteService = ReporteService();

  late Future<List<dynamic>> _reportesFuture;

  @override
  void initState() {
    super.initState();
    _reportesFuture = _reporteService.obtenerMisReportes();
  }

  // Actualizar la lista de reportes
  void _recargarReportes() {
    setState(() {
      _reportesFuture = _reporteService.obtenerMisReportes();
    });
  }

  // Abrir detalle del reporte seleccionado
  Future<void> _abrirDetalle(Map<String, dynamic> reporte) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetalleReporteScreen(
          reporte: reporte,
        ),
      ),
    );

    if (!mounted) return;

    _recargarReportes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis reportes'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _recargarReportes,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _reportesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Error al cargar tus reportes:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final reportes = snapshot.data ?? [];

          if (reportes.isEmpty) {
            return const Center(
              child: Text(
                'Todavía no ha registrado ningún reporte.',
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: reportes.length,
            itemBuilder: (context, index) {
              final reporte = Map<String, dynamic>.from(
                reportes[index] as Map,
              );

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  onTap: () => _abrirDetalle(reporte),
                  leading: const Icon(
                    Icons.assignment_outlined,
                    color: Color(0xFF1565C0),
                    size: 32,
                  ),
                  title: Text(
                    reporte['titulo']?.toString() ?? 'Sin título',
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 5),

                      Text(
                        reporte['descripcion']?.toString() ??
                            'Sin descripción',
                      ),

                      const SizedBox(height: 5),

                      Text(
                        'Categoría: '
                        '${reporte['categoria'] ?? 'Sin categoría'}',
                      ),

                      const SizedBox(height: 5),

                      Text(
                        'Dirección: '
                        '${reporte['direccion'] ?? 'No indicada'}',
                      ),

                      const SizedBox(height: 5),

                      Text(
                        'Estado: '
                        '${reporte['estado'] ?? 'Sin estado'}',
                      ),
                    ],
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: Color(0xFF1565C0),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
