
import 'package:flutter/material.dart';
import '../services/reporte_service.dart';
import 'detalle_reporte_screen.dart';

class ReportesComunidadScreen extends StatefulWidget {
  final bool esAdministrador;

  const ReportesComunidadScreen({
    super.key,
    this.esAdministrador = false,
  });

  @override
  State<ReportesComunidadScreen> createState() =>
      _ReportesComunidadScreenState();
}

class _ReportesComunidadScreenState
    extends State<ReportesComunidadScreen> {
  final ReporteService _reporteService = ReporteService();

  late Future<List<dynamic>> _reportesFuture;

  String? _categoriaSeleccionada;
  String? _estadoSeleccionado;

  @override
  void initState() {
    super.initState();
    _reportesFuture = _reporteService.obtenerReportes();
  }

  // Actualizar la lista de reportes.
  void _recargarReportes() {
    setState(() {
      _reportesFuture = _reporteService.obtenerReportes();
    });
  }

  // Obtener un texto normalizado para comparar filtros.
  String _normalizar(dynamic valor) {
    return (valor?.toString() ?? '').trim().toLowerCase();
  }

  // Abrir el detalle del reporte seleccionado.
  Future<void> _abrirDetalle(
    Map<String, dynamic> reporte,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetalleReporteScreen(
          reporte: reporte,
          esAdministrador: widget.esAdministrador,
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
        title: Text(
          widget.esAdministrador
              ? 'Gestionar reportes'
              : 'Reportes de la comunidad',
        ),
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
                child: Text(
                  'Error al cargar reportes:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final reportes = snapshot.data ?? [];

          if (reportes.isEmpty) {
            return const Center(
              child: Text(
                'Todavía no hay reportes registrados.',
              ),
            );
          }

          // Obtener categorías disponibles desde los reportes.
          final categorias = reportes
              .map(
                (reporte) =>
                    (reporte as Map)['categoria']
                        ?.toString()
                        .trim() ??
                    '',
              )
              .where((categoria) => categoria.isNotEmpty)
              .toSet()
              .toList()
            ..sort();

          // Obtener estados disponibles desde los reportes.
          final estados = reportes
              .map(
                (reporte) =>
                    (reporte as Map)['estado']
                        ?.toString()
                        .trim() ??
                    '',
              )
              .where((estado) => estado.isNotEmpty)
              .toSet()
              .toList()
            ..sort();

          // Mantener los reportes que cumplen
          // ambos filtros seleccionados.
          final reportesFiltrados = reportes.where((item) {
            final reporte = item as Map;

            final categoria = _normalizar(
              reporte['categoria'],
            );

            final estado = _normalizar(
              reporte['estado'],
            );

            final coincideCategoria =
                _categoriaSeleccionada == null ||
                categoria ==
                    _normalizar(_categoriaSeleccionada);

            final coincideEstado =
                _estadoSeleccionado == null ||
                estado == _normalizar(_estadoSeleccionado);

            return coincideCategoria && coincideEstado;
          }).toList();

          return Column(
            children: [
              // Panel de filtros.
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                color: const Color(0xFFE3F2FD),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.filter_list,
                          color: Color(0xFF1565C0),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Filtrar reportes',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      key: ValueKey(
                        'categoria-${_categoriaSeleccionada ?? "todas"}',
                      ),
                      initialValue: categorias.contains(
                        _categoriaSeleccionada,
                      )
                          ? _categoriaSeleccionada
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Categoría',
                        prefixIcon: Icon(Icons.category_outlined),
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      isExpanded: true,
                      items: [
                        const DropdownMenuItem<String>(
                          value: null,
                          child: Text('Todas las categorías'),
                        ),
                        ...categorias.map(
                          (categoria) =>
                              DropdownMenuItem<String>(
                            value: categoria,
                            child: Text(categoria),
                          ),
                        ),
                      ],
                      onChanged: (valor) {
                        setState(() {
                          _categoriaSeleccionada = valor;
                        });
                      },
                    ),

                    const SizedBox(height: 10),

                    DropdownButtonFormField<String>(
                      key: ValueKey(
                        'estado-${_estadoSeleccionado ?? "todos"}',
                      ),
                      initialValue: estados.contains(
                        _estadoSeleccionado,
                      )
                          ? _estadoSeleccionado
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Estado',
                        prefixIcon: Icon(
                          Icons.assignment_outlined,
                        ),
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      isExpanded: true,
                      items: [
                        const DropdownMenuItem<String>(
                          value: null,
                          child: Text('Todos los estados'),
                        ),
                        ...estados.map(
                          (estado) => DropdownMenuItem<String>(
                            value: estado,
                            child: Text(estado),
                          ),
                        ),
                      ],
                      onChanged: (valor) {
                        setState(() {
                          _estadoSeleccionado = valor;
                        });
                      },
                    ),

                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Resultados: ${reportesFiltrados.length}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _categoriaSeleccionada = null;
                              _estadoSeleccionado = null;
                            });
                          },
                          icon: const Icon(Icons.clear),
                          label: const Text('Limpiar filtros'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Listado de reportes filtrados.
              Expanded(
                child: reportesFiltrados.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text(
                            'No hay reportes que coincidan '
                            'con los filtros seleccionados.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: reportesFiltrados.length,
                        itemBuilder: (context, index) {
                          final reporte =
                              Map<String, dynamic>.from(
                            reportesFiltrados[index] as Map,
                          );

                          return Card(
                            margin: const EdgeInsets.only(
                              bottom: 12,
                            ),
                            child: ListTile(
                              onTap: () =>
                                  _abrirDetalle(reporte),
                              leading: const Icon(
                                Icons.report_problem_outlined,
                                color: Color(0xFF1565C0),
                                size: 32,
                              ),
                              title: Text(
                                'Reporte #${reporte['id']} - '
                                '${reporte['titulo']?.toString() ?? 'Sin título'}',
                              ),
                              subtitle: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 5),
                                  Text(
                                    reporte['descripcion']
                                            ?.toString() ??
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
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
