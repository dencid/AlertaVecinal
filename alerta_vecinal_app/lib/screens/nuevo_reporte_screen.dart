
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/categoria_service.dart';
import '../services/reporte_service.dart';
import '../services/evidencia_service.dart';
import '../services/ubicacion_service.dart';

class NuevoReporteScreen extends StatefulWidget {
  const NuevoReporteScreen({super.key});

  @override
  State<NuevoReporteScreen> createState() =>
      _NuevoReporteScreenState();
}

class _NuevoReporteScreenState extends State<NuevoReporteScreen> {
  final _tituloController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _direccionController = TextEditingController();

  final CategoriaService _categoriaService = CategoriaService();
  final ReporteService _reporteService = ReporteService();
  final EvidenciaService _evidenciaService = EvidenciaService();
  final UbicacionService _ubicacionService = UbicacionService();
  final ImagePicker _imagePicker = ImagePicker();

  late Future<List<dynamic>> _categoriasFuture;

  int? _categoriaSeleccionada;
  XFile? _imagenSeleccionada;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _categoriasFuture = _categoriaService.obtenerCategorias();
  }

  // Seleccionar fotografía desde la galería.
  Future<void> _seleccionarImagen() async {
    try {
      final XFile? imagen = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (imagen == null) return;

      final extension = imagen.name.split('.').last.toLowerCase();

      if (extension != 'jpg' &&
          extension != 'jpeg' &&
          extension != 'png') {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Seleccionar una imagen JPG o PNG'),
          ),
        );
        return;
      }

      final tamano = await imagen.length();

      if (tamano > 5 * 1024 * 1024) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('La imagen no debe superar los 5 MB'),
          ),
        );
        return;
      }

      if (!mounted) return;

      setState(() {
        _imagenSeleccionada = imagen;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al seleccionar imagen: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Guardar reporte con coordenadas GPS.
  Future<void> _guardarReporte() async {
    final titulo = _tituloController.text.trim();
    final descripcion = _descripcionController.text.trim();
    final direccion = _direccionController.text.trim();

    if (_categoriaSeleccionada == null ||
        titulo.isEmpty ||
        descripcion.isEmpty ||
        direccion.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Favor completar todos los campos del reporte'),
        ),
      );
      return;
    }

    setState(() {
      _guardando = true;
    });

    int? reporteCreadoId;

    try {
      // 1. Obtener ubicación GPS del dispositivo.
      final posicion =
          await _ubicacionService.obtenerUbicacionActual();

      // 2. Crear reporte en SQL Server con latitud y longitud.
      final respuesta = await _reporteService.crearReporte(
        categoriaId: _categoriaSeleccionada!,
        titulo: titulo,
        descripcion: descripcion,
        direccion: direccion,
        latitud: posicion.latitude,
        longitud: posicion.longitude,
      );

      // 3. Obtener el ID generado por la API.
      final reporteId = respuesta['id'] as int;
      reporteCreadoId = reporteId;

      // 4. Subir fotografía si fue seleccionada.
      if (_imagenSeleccionada != null) {
        await _evidenciaService.subirEvidencia(
          reporteId: reporteId,
          imagen: _imagenSeleccionada!,
          tipoEvidencia: 'Antes',
          descripcion: 'Fotografía inicial del incidente',
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Reporte registrado correctamente!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      final mensaje = reporteCreadoId != null
          ? 'El reporte #$reporteCreadoId se guardó, '
              'pero hubo un problema al subir la fotografía: $e'
          : 'No se pudo guardar el reporte: $e';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 6),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    _direccionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo reporte'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Reportar un incidente',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Favor completar todos los campos del reporte.',
                style: TextStyle(color: Colors.black54),
              ),

              const SizedBox(height: 25),

              // Categorías desde la API.
              FutureBuilder<List<dynamic>>(
                future: _categoriasFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Text(
                      'Error al cargar categorías: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    );
                  }

                  final categorias = snapshot.data ?? [];

                  return DropdownButtonFormField<int>(
                    initialValue: _categoriaSeleccionada,
                    decoration: const InputDecoration(
                      labelText: 'Categoría',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: categorias.map<DropdownMenuItem<int>>(
                      (categoria) {
                        return DropdownMenuItem<int>(
                          value: categoria['id'] as int,
                          child: Text(
                            categoria['nombre'].toString(),
                          ),
                        );
                      },
                    ).toList(),
                    onChanged: (value) {
                      setState(() {
                        _categoriaSeleccionada = value;
                      });
                    },
                  );
                },
              ),

              const SizedBox(height: 20),

              // Título.
              TextField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título del reporte',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
              ),

              const SizedBox(height: 20),

              // Descripción.
              TextField(
                controller: _descripcionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Descripción del incidente',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 20),

              // Dirección.
              TextField(
                controller: _direccionController,
                decoration: const InputDecoration(
                  labelText: 'Dirección o ubicación',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),

              const SizedBox(height: 20),

              // Seleccionar fotografía.
              OutlinedButton.icon(
                onPressed: _guardando ? null : _seleccionarImagen,
                icon: const Icon(
                  Icons.add_photo_alternate_outlined,
                ),
                label: const Text('Seleccionar fotografía'),
              ),

              // Vista previa de fotografía.
              if (_imagenSeleccionada != null) ...[
                const SizedBox(height: 12),

                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(_imagenSeleccionada!.path),
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),

                const SizedBox(height: 8),

                TextButton.icon(
                  onPressed: _guardando
                      ? null
                      : () {
                          setState(() {
                            _imagenSeleccionada = null;
                          });
                        },
                  icon: const Icon(Icons.close),
                  label: const Text('Quitar fotografía'),
                ),
              ],

              const SizedBox(height: 30),

              // Guardar reporte.
              ElevatedButton.icon(
                onPressed: _guardando ? null : _guardarReporte,
                icon: _guardando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _guardando
                      ? 'Obteniendo GPS y guardando...'
                      : 'Guardar reporte',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
