import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/evidencia_service.dart';
import '../services/reporte_service.dart';
import 'detalle_reporte_screen.dart';

class MisReportesAsignadosScreen extends StatefulWidget {
  const MisReportesAsignadosScreen({super.key});

  @override
  State<MisReportesAsignadosScreen> createState() =>
      _MisReportesAsignadosScreenState();
}

class _MisReportesAsignadosScreenState
    extends State<MisReportesAsignadosScreen> {
  final ReporteService _reporteService = ReporteService();
  final EvidenciaService _evidenciaService = EvidenciaService();
  final ImagePicker _imagePicker = ImagePicker();

  late Future<List<dynamic>> _reportesFuture;

  bool _mostrarFinalizados = false;
  int? _reporteProcesando;

  @override
  void initState() {
    super.initState();
    _cargarReportes();
  }

  void _cargarReportes() {
    _reportesFuture = _reporteService.obtenerMisAsignados(
      finalizados: _mostrarFinalizados,
    );
  }

  Future<void> _actualizarReportes() async {
    setState(() {
      _cargarReportes();
    });

    try {
      await _reportesFuture;
    } catch (_) {
      // FutureBuilder mostrará el error.
    }
  }

  void _cambiarPestana(bool finalizados) {
    if (_mostrarFinalizados == finalizados) return;

    setState(() {
      _mostrarFinalizados = finalizados;
      _cargarReportes();
    });
  }

  Future<void> _iniciarAtencion(int reporteId) async {
    setState(() {
      _reporteProcesando = reporteId;
    });

    try {
      await _reporteService.iniciarAtencion(reporteId: reporteId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Atención iniciada correctamente.'),
          backgroundColor: Colors.green,
        ),
      );

      await _actualizarReportes();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $error'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _reporteProcesando = null;
        });
      }
    }
  }

  // Seleccionar y subir fotografía de resolución.
  Future<void> _subirFotoResolucion(int reporteId) async {
    if (_reporteProcesando != null) return;

    try {
      final imagen = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (imagen == null) return;

      if (!mounted) return;

      setState(() {
        _reporteProcesando = reporteId;
      });

      await _evidenciaService.subirEvidencia(
        reporteId: reporteId,
        imagen: imagen,
        tipoEvidencia: 'Despues',
        descripcion: 'Fotografía de resolución del incidente',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fotografía subida correctamente.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al subir fotografía: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _reporteProcesando = null;
        });
      }
    }
  }

  Future<void> _confirmarResolucion(int reporteId) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resolver incidente'),
        content: Text(
          '¿Confirma que el reporte #$reporteId '
          'ya fue atendido y puede marcarse como resuelto?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí, resolver'),
          ),
        ],
      ),
    );

    if (!mounted || confirmar != true) return;

    await _resolverReporte(reporteId);
  }

  Future<void> _resolverReporte(int reporteId) async {
    setState(() {
      _reporteProcesando = reporteId;
    });

    try {
      await _reporteService.resolverReporte(reporteId: reporteId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reporte resuelto correctamente.'),
          backgroundColor: Colors.green,
        ),
      );

      await _actualizarReportes();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $error'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _reporteProcesando = null;
        });
      }
    }
  }

  String _formatearFecha(dynamic valor) {
    if (valor == null) return 'No disponible';

    final fecha = DateTime.tryParse(valor.toString());

    if (fecha == null) return 'No disponible';

    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final anio = fecha.year;
    final hora = fecha.hour.toString().padLeft(2, '0');
    final minuto = fecha.minute.toString().padLeft(2, '0');

    return '$dia/$mes/$anio $hora:$minuto';
  }

  Widget _construirReporte(Map<String, dynamic> reporte) {
    final id =
        reporte['reporteId']?.toString() ?? reporte['id']?.toString() ?? 'N/D';

    final reporteId = int.tryParse(id);
    final titulo = reporte['titulo']?.toString() ?? 'Sin título';
    final descripcion = reporte['descripcion']?.toString() ?? 'Sin descripción';
    final estado = reporte['estado']?.toString() ?? 'Sin estado';

    final puedeIniciar =
        !_mostrarFinalizados && estado == 'Asignado' && reporteId != null;

    final puedeResolver =
        !_mostrarFinalizados && estado == 'En proceso' && reporteId != null;

    final procesando = _reporteProcesando == reporteId;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                _mostrarFinalizados ? Icons.check_circle : Icons.assignment,
                color: _mostrarFinalizados
                    ? Colors.green
                    : const Color(0xFF1565C0),
              ),
              title: Text(
                titulo,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),
                  Text(
                    'Reporte #$id',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1565C0),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    descripcion,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text('Estado: $estado'),
                  if (_mostrarFinalizados) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Finalizado: ${_formatearFecha(reporte['fechaFinalizacion'])}',
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: reporteId == null
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetalleReporteScreen(
                              reporte: {
                                'id': reporteId,
                                'titulo': titulo,
                                'descripcion': descripcion,
                                'direccion': reporte['direccion'],
                                'categoria': reporte['categoria'],
                                'estado': estado,
                              },
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.visibility_outlined),
                label: const Text('Ver detalle del reporte'),
              ),
            ),

            if (puedeIniciar) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _reporteProcesando != null
                      ? null
                      : () => _iniciarAtencion(reporteId),
                  icon: procesando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.play_arrow),
                  label: Text(procesando ? 'Iniciando...' : 'Iniciar atención'),
                ),
              ),
            ],

            if (puedeResolver) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _reporteProcesando != null
                      ? null
                      : () => _subirFotoResolucion(reporteId),
                  icon: procesando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_a_photo_outlined),
                  label: Text(
                    procesando
                        ? 'Procesando...'
                        : 'Subir fotografía de resolución',
                  ),
                ),
              ),
            ],

            if (puedeResolver) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _reporteProcesando != null
                      ? null
                      : () => _confirmarResolucion(reporteId),
                  icon: procesando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: Text(
                    procesando ? 'Resolviendo...' : 'Resolver reporte',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis reportes asignados'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _cambiarPestana(false),
                    icon: const Icon(Icons.pending_actions),
                    label: const Text('Pendientes'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: !_mostrarFinalizados
                          ? const Color(0xFF1565C0)
                          : Colors.grey.shade200,
                      foregroundColor: !_mostrarFinalizados
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _cambiarPestana(true),
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Finalizados'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _mostrarFinalizados
                          ? Colors.green
                          : Colors.grey.shade200,
                      foregroundColor: _mostrarFinalizados
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _reportesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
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
                            'No se pudieron cargar los reportes:\n'
                            '${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 15),
                          ElevatedButton(
                            onPressed: _actualizarReportes,
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final reportes = snapshot.data ?? [];

                if (reportes.isEmpty) {
                  return Center(
                    child: Text(
                      _mostrarFinalizados
                          ? 'Todavía no tienes reportes finalizados.'
                          : 'No tienes reportes pendientes.',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _actualizarReportes,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: reportes.length,
                    itemBuilder: (context, index) {
                      final reporte = reportes[index] as Map<String, dynamic>;

                      return _construirReporte(reporte);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
