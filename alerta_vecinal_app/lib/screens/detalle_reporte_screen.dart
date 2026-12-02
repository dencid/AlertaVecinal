import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/estado_service.dart';
import '../services/evidencia_service.dart';
import '../services/reporte_service.dart';
import 'asignar_reporte_screen.dart';

class DetalleReporteScreen extends StatefulWidget {
  final Map<String, dynamic> reporte;
  final bool esAdministrador;

  const DetalleReporteScreen({
    super.key,
    required this.reporte,
    this.esAdministrador = false,
  });

  @override
  State<DetalleReporteScreen> createState() => _DetalleReporteScreenState();
}

class _DetalleReporteScreenState extends State<DetalleReporteScreen> {
  final EvidenciaService _evidenciaService = EvidenciaService();
  final EstadoService _estadoService = EstadoService();
  final ReporteService _reporteService = ReporteService();

  final TextEditingController _observacionController = TextEditingController();

  late Future<List<dynamic>> _evidenciasFuture;
  late Future<List<dynamic>> _historialFuture;
  late String _estadoActual;

  List<Map<String, dynamic>> _estados = [];
  int? _estadoSeleccionado;
  bool _cargandoEstados = false;
  bool _guardandoEstado = false;
  String? _errorEstados;

  @override
  void initState() {
    super.initState();

    _estadoActual = widget.reporte['estado']?.toString() ?? 'No especificado';

    _cargarEvidencias();
    _cargarHistorial();

    if (widget.esAdministrador) {
      _cargarEstados();
    }
  }

  @override
  void dispose() {
    _observacionController.dispose();
    super.dispose();
  }

  void _cargarEvidencias() {
    _evidenciasFuture = _evidenciaService.obtenerEvidencias(
      widget.reporte['id'] as int,
    );
  }

  void _cargarHistorial() {
    _historialFuture = _reporteService.obtenerHistorial(
      reporteId: widget.reporte['id'] as int,
    );
  }

  void _actualizar() {
    setState(() {
      _cargarEvidencias();
      _cargarHistorial();
    });
  }

  Future<void> _cargarEstados() async {
    setState(() {
      _cargandoEstados = true;
      _errorEstados = null;
    });

    try {
      final resultado = await _estadoService.obtenerEstados();

      if (!mounted) return;

      setState(() {
        _estados = resultado
            .map((estado) => Map<String, dynamic>.from(estado as Map))
            .toList();

        _estadoSeleccionado = null;
        _cargandoEstados = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorEstados = error.toString();
        _cargandoEstados = false;
      });
    }
  }

  Future<void> _guardarEstado() async {
    if (_estadoSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccionar un nuevo estado.')),
      );
      return;
    }

    final estado = _estados.firstWhere((e) => e['id'] == _estadoSeleccionado);

    final nombreEstado = estado['nombre']?.toString() ?? '';

    if (nombreEstado == _estadoActual) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El reporte ya tiene ese estado.')),
      );
      return;
    }

    setState(() {
      _guardandoEstado = true;
    });

    try {
      final respuesta = await _reporteService.cambiarEstado(
        reporteId: widget.reporte['id'] as int,
        estadoId: _estadoSeleccionado!,
        observacion: _observacionController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        _estadoActual = respuesta['estadoNuevo']?.toString() ?? nombreEstado;
        _estadoSeleccionado = null;
        _observacionController.clear();
        _guardandoEstado = false;
        _cargarHistorial();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Estado actualizado correctamente.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _guardandoEstado = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $error'), backgroundColor: Colors.red),
      );
    }
  }

  Widget _campoInformacion(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 5),
          Text(valor, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  // Abrir coordenadas del reporte en Google Maps.
  Future<void> _abrirGoogleMaps(double latitud, double longitud) async {
    final url = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '$latitud,$longitud',
    });

    try {
      final abierto = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!abierto) {
        throw Exception('No se pudo abrir Google Maps');
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al abrir la ubicación: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Mostrar la ubicación GPS si el reporte tiene coordenadas.
  Widget _seccionUbicacionGps() {
    final latitud = double.tryParse(
      widget.reporte['latitud']?.toString() ?? '',
    );

    final longitud = double.tryParse(
      widget.reporte['longitud']?.toString() ?? '',
    );

    if (latitud == null ||
        longitud == null ||
        latitud < -90 ||
        latitud > 90 ||
        longitud < -180 ||
        longitud > 180) {
      return _campoInformacion(
        'Ubicación GPS',
        'No disponible para este reporte',
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ubicación GPS',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Latitud: $latitud\nLongitud: $longitud',
            style: const TextStyle(fontSize: 15),
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: () => _abrirGoogleMaps(latitud, longitud),
            icon: const Icon(Icons.map_outlined),
            label: const Text('Ver ubicación en Google Maps'),
          ),
        ],
      ),
    );
  }

  Widget _seccionAdministracion() {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Administrar estado del reporte',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            Text('Estado actual: $_estadoActual'),

            const SizedBox(height: 15),

            if (_cargandoEstados)
              const Center(child: CircularProgressIndicator())
            else if (_errorEstados != null) ...[
              Text(
                'No se pudieron cargar los estados: $_errorEstados',
                style: const TextStyle(color: Colors.red),
              ),
              TextButton(
                onPressed: _cargarEstados,
                child: const Text('Reintentar'),
              ),
            ] else ...[
              DropdownButtonFormField<int>(
                initialValue: _estadoSeleccionado,
                decoration: const InputDecoration(
                  labelText: 'Nuevo estado',
                  border: OutlineInputBorder(),
                ),
                items: _estados
                    .where(
                      (estado) => estado['nombre']?.toString() != _estadoActual,
                    )
                    .map((estado) {
                      return DropdownMenuItem<int>(
                        value: estado['id'] as int,
                        child: Text(estado['nombre']?.toString() ?? ''),
                      );
                    })
                    .toList(),
                onChanged: _guardandoEstado
                    ? null
                    : (valor) {
                        setState(() {
                          _estadoSeleccionado = valor;
                        });
                      },
              ),

              const SizedBox(height: 15),

              TextField(
                controller: _observacionController,
                maxLines: 3,
                enabled: !_guardandoEstado,
                decoration: const InputDecoration(
                  labelText: 'Observación (opcional)',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: _guardandoEstado ? null : _guardarEstado,
                icon: _guardandoEstado
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(
                  _guardandoEstado ? 'Guardando...' : 'Guardar nuevo estado',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _abrirAsignacion() async {
    final asignado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AsignarReporteScreen(
          reporte: {...widget.reporte, 'estado': _estadoActual},
        ),
      ),
    );

    if (!mounted) return;

    if (asignado == true) {
      setState(() {
        _estadoActual = 'Asignado';
        _estadoSeleccionado = null;
        _cargarHistorial();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El reporte fue asignado correctamente.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final reporte = widget.reporte;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del reporte'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _actualizar,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar evidencias',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _actualizar();
          await _evidenciasFuture;
        },
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Reporte #${reporte['id']}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1565C0),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              reporte['titulo']?.toString() ?? 'Sin título',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            _campoInformacion(
              'Categoría',
              reporte['categoria']?.toString() ?? 'No especificada',
            ),

            _campoInformacion('Estado', _estadoActual),

            _campoInformacion(
              'Descripción',
              reporte['descripcion']?.toString() ?? 'Sin descripción',
            ),

            _campoInformacion(
              'Dirección',
              reporte['direccion']?.toString() ?? 'Sin dirección',
            ),

            // Ubicación GPS del reporte.
            _seccionUbicacionGps(),

            if (widget.esAdministrador) ...[
              const Divider(height: 35),

              _seccionAdministracion(),

              const SizedBox(height: 10),

              ElevatedButton.icon(
                onPressed: _abrirAsignacion,
                icon: const Icon(Icons.assignment_ind),
                label: const Text('Asignar responsable'),
              ),
            ],

            const Divider(height: 35),

            const Text(
              'Evidencias fotográficas',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            FutureBuilder<List<dynamic>>(
              future: _evidenciasFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Text(
                    'Error al cargar evidencias: ${snapshot.error}',
                    style: const TextStyle(color: Colors.red),
                  );
                }

                final evidencias = snapshot.data ?? [];

                if (evidencias.isEmpty) {
                  return const Text(
                    'Este reporte todavía no tiene fotografías.',
                  );
                }

                return Column(
                  children: evidencias.map<Widget>((evidencia) {
                    final ruta = evidencia['rutaImagen']?.toString() ?? '';

                    final urlImagen = ruta.startsWith('http')
                        ? ruta
                        : 'http://10.0.2.2:5199/'
                              '${ruta.replaceFirst(RegExp(r"^/+"), "")}';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 15),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Evidencia: '
                              '${evidencia['tipoEvidencia'] ?? "Sin tipo"}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 10),

                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                urlImagen,
                                height: 220,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Padding(
                                    padding: EdgeInsets.all(15),
                                    child: Text(
                                      'No se pudo cargar la fotografía.',
                                    ),
                                  );
                                },
                              ),
                            ),

                            if (evidencia['descripcion'] != null) ...[
                              const SizedBox(height: 10),
                              Text(evidencia['descripcion'].toString()),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const Divider(height: 35),

            const Text(
              'Historial de seguimiento',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            FutureBuilder<List<dynamic>>(
              future: _historialFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Text(
                    'Error al cargar el historial: ${snapshot.error}',
                    style: const TextStyle(color: Colors.red),
                  );
                }

                final historial = snapshot.data ?? [];

                if (historial.isEmpty) {
                  return const Text(
                    'Este reporte todavía no tiene movimientos registrados.',
                  );
                }

                return Column(
                  children: historial.map<Widget>((movimiento) {
                    final estadoAnterior =
                        movimiento['estadoAnterior']?.toString() ??
                        'Sin estado anterior';

                    final estadoNuevo =
                        movimiento['estadoNuevo']?.toString() ??
                        'No especificado';

                    final usuario =
                        movimiento['usuarioResponsable']?.toString() ??
                        'No especificado';

                    final observacion =
                        movimiento['observacion']?.toString() ?? '';

                    final fechaTexto =
                        movimiento['fechaCambio']?.toString() ?? '';

                    final fecha = DateTime.tryParse(fechaTexto);

                    final fechaFormateada = fecha == null
                        ? fechaTexto
                        : '${fecha.day.toString().padLeft(2, '0')}/'
                              '${fecha.month.toString().padLeft(2, '0')}/'
                              '${fecha.year} '
                              '${fecha.hour.toString().padLeft(2, '0')}:'
                              '${fecha.minute.toString().padLeft(2, '0')}';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const Icon(
                          Icons.history,
                          color: Color(0xFF1565C0),
                        ),
                        title: Text(
                          estadoNuevo,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),
                            Text('Estado anterior: $estadoAnterior'),
                            Text('Realizado por: $usuario'),
                            Text('Fecha: $fechaFormateada'),
                            if (observacion.trim().isNotEmpty)
                              Text('Observación: $observacion'),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
