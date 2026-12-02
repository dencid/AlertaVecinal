
import 'package:flutter/material.dart';
import '../services/reporte_service.dart';
import '../services/responsable_service.dart';

class AsignarReporteScreen extends StatefulWidget {
  final Map<String, dynamic> reporte;

  const AsignarReporteScreen({
    super.key,
    required this.reporte,
  });

  @override
  State<AsignarReporteScreen> createState() =>
      _AsignarReporteScreenState();
}

class _AsignarReporteScreenState extends State<AsignarReporteScreen> {
  final ResponsableService _responsableService = ResponsableService();
  final ReporteService _reporteService = ReporteService();

  final TextEditingController _observacionController =
      TextEditingController();

  late Future<List<dynamic>> _responsablesFuture;

  int? _responsableSeleccionado;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _responsablesFuture = _responsableService.obtenerResponsables();
  }

  @override
  void dispose() {
    _observacionController.dispose();
    super.dispose();
  }

  Future<void> _asignarReporte() async {
    if (_responsableSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seleccionar un responsable.'),
        ),
      );
      return;
    }

    setState(() {
      _guardando = true;
    });

    try {
      await _reporteService.asignarReporte(
        reporteId: widget.reporte['id'] as int,
        responsableId: _responsableSeleccionado!,
        observacion: _observacionController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reporte asignado correctamente.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _guardando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final reporte = widget.reporte;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Asignar responsable'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(
            Icons.assignment_ind,
            size: 70,
            color: Color(0xFF1565C0),
          ),

          const SizedBox(height: 20),

          const Text(
            'Reporte seleccionado',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            reporte['titulo']?.toString() ?? 'Sin título',
            style: const TextStyle(fontSize: 17),
          ),

          const SizedBox(height: 10),

          Text(
            'Estado actual: '
            '${reporte['estado'] ?? 'No especificado'}',
          ),

          const Divider(height: 40),

          const Text(
            'Seleccionar responsable',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          FutureBuilder<List<dynamic>>(
            future: _responsablesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return Text(
                  'Error al cargar responsables: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                );
              }

              final responsables = snapshot.data ?? [];

              if (responsables.isEmpty) {
                return const Text(
                  'No hay responsables activos disponibles.',
                );
              }

              return DropdownButtonFormField<int>(
                initialValue: _responsableSeleccionado,
                decoration: const InputDecoration(
                  labelText: 'Responsable',
                  border: OutlineInputBorder(),
                ),
                items: responsables.map((responsable) {
                  return DropdownMenuItem<int>(
                    value: responsable['id'] as int,
                    child: Text(
                      responsable['nombre']?.toString() ??
                          'Sin nombre',
                    ),
                  );
                }).toList(),
                onChanged: _guardando
                    ? null
                    : (valor) {
                        setState(() {
                          _responsableSeleccionado = valor;
                        });
                      },
              );
            },
          ),

          const SizedBox(height: 20),

          TextField(
            controller: _observacionController,
            maxLines: 3,
            enabled: !_guardando,
            decoration: const InputDecoration(
              labelText: 'Observación (opcional)',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
          ),

          const SizedBox(height: 25),

          ElevatedButton.icon(
            onPressed: _guardando ? null : _asignarReporte,
            icon: _guardando
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.assignment_turned_in),
            label: Text(
              _guardando
                  ? 'Asignando...'
                  : 'Asignar reporte',
            ),
          ),
        ],
      ),
    );
  }
}
