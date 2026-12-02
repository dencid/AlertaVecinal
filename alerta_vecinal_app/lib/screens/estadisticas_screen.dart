
import 'package:flutter/material.dart';
import '../services/estadisticas_service.dart';

class EstadisticasScreen extends StatefulWidget {
  const EstadisticasScreen({super.key});

  @override
  State<EstadisticasScreen> createState() =>
      _EstadisticasScreenState();
}

class _EstadisticasScreenState extends State<EstadisticasScreen> {
  final EstadisticasService _estadisticasService =
      EstadisticasService();

  late Future<Map<String, dynamic>> _estadisticasFuture;

  @override
  void initState() {
    super.initState();
    _cargarEstadisticas();
  }

  void _cargarEstadisticas() {
    _estadisticasFuture =
        _estadisticasService.obtenerEstadisticas();
  }

  Future<void> _actualizarEstadisticas() async {
    setState(() {
      _cargarEstadisticas();
    });

    try {
      await _estadisticasFuture;
    } catch (_) {
      // FutureBuilder mostrará el error.
    }
  }

  Widget _tarjetaEstadistica({
    required String titulo,
    required int cantidad,
    required IconData icono,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, size: 35, color: color),
            const SizedBox(height: 10),
            Text(
              cantidad.toString(),
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _seccionAgrupada({
    required String titulo,
    required List<dynamic> elementos,
    required String campoNombre,
    required int totalReportes,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            if (elementos.isEmpty)
              const Text('No hay datos disponibles.'),
            ...elementos.map((elemento) {
              final item = elemento as Map<String, dynamic>;

              final nombre =
                  item[campoNombre]?.toString() ?? 'Sin nombre';

              final cantidad =
                  (item['cantidad'] as num?)?.toInt() ?? 0;

              final porcentaje = totalReportes > 0
                  ? cantidad / totalReportes
                  : 0.0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(nombre),
                        ),
                        Text(
                          '$cantidad (${(porcentaje * 100).toStringAsFixed(1)}%)',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: porcentaje.clamp(0.0, 1.0),
                      minHeight: 9,
                      backgroundColor: Colors.grey.shade200,
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Estadísticas'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _estadisticasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 55,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 15),
                    Text(
                      'No se pudieron cargar las estadísticas:\n'
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: _actualizarEstadisticas,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }

          final datos = snapshot.data ?? {};

          final totalReportes =
              (datos['totalReportes'] as num?)?.toInt() ?? 0;

          final totalResueltos =
              (datos['totalResueltos'] as num?)?.toInt() ?? 0;

          final totalEnProceso =
              (datos['totalEnProceso'] as num?)?.toInt() ?? 0;

          final totalPendientes =
              (datos['totalPendientes'] as num?)?.toInt() ?? 0;

          final porEstado =
              datos['reportesPorEstado'] as List<dynamic>? ?? [];

          final porCategoria =
              datos['reportesPorCategoria'] as List<dynamic>? ?? [];

          return RefreshIndicator(
            onRefresh: _actualizarEstadisticas,
            child: ListView(
              padding: const EdgeInsets.all(15),
              children: [
                const Text(
                  'Resumen general',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.0,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  children: [
                    _tarjetaEstadistica(
                      titulo: 'Total de reportes',
                      cantidad: totalReportes,
                      icono: Icons.assignment,
                      color: Colors.blue,
                    ),
                    _tarjetaEstadistica(
                      titulo: 'Resueltos',
                      cantidad: totalResueltos,
                      icono: Icons.check_circle,
                      color: Colors.green,
                    ),
                    _tarjetaEstadistica(
                      titulo: 'En proceso',
                      cantidad: totalEnProceso,
                      icono: Icons.autorenew,
                      color: Colors.orange,
                    ),
                    _tarjetaEstadistica(
                      titulo: 'Abiertos',
                      cantidad: totalPendientes,
                      icono: Icons.pending_actions,
                      color: Colors.red,
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                _seccionAgrupada(
                  titulo: 'Reportes por estado',
                  elementos: porEstado,
                  campoNombre: 'estado',
                  totalReportes: totalReportes,
                  color: Colors.blue,
                ),

                const SizedBox(height: 15),

                _seccionAgrupada(
                  titulo: 'Reportes por categoría',
                  elementos: porCategoria,
                  campoNombre: 'categoria',
                  totalReportes: totalReportes,
                  color: Colors.teal,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
