import 'dart:ui' as ui;

import 'package:app_movil_tfg_v1/model/alarma_modelo.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

class GraficoDiarioScreen extends StatefulWidget {
  const GraficoDiarioScreen({super.key});

  @override
  State<GraficoDiarioScreen> createState() => _GraficoDiarioScreenState();
}

class _GraficoDiarioScreenState extends State<GraficoDiarioScreen> {
  final GlobalKey _keyGrafico = GlobalKey();

  late Future<List<AlarmaModelo>> _futureAlarmas;

  String? _nombreArchivo;

  DateTime _fechaSeleccionada = DateTime.now();

  @override
  void initState() {
    super.initState();

    _futureAlarmas = obtenerUltimasAlarmas();
  }

  // Generar el nombre del archivo a partir de una fecha
  String generarNombreArchivo(DateTime fecha) {
    final anio = fecha.year.toString().padLeft(4, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');

    return '${anio}${mes}${dia}AL';
  }

  // Obtener las alarmas del archivo más reciente
  Future<List<AlarmaModelo>> obtenerUltimasAlarmas() async {
    final archivos = await FirebaseFirestore.instance
        .collection('ACTLOG')
        .orderBy(FieldPath.documentId, descending: true)
        .limit(1)
        .get();

    if (archivos.docs.isEmpty) {
      _nombreArchivo = null;
      throw Exception('No hay archivos disponibles.');
    }

    _nombreArchivo = archivos.docs.first.id;

    // Comprobar el formato del nombre
    final id = _nombreArchivo!;

    if (id.length != 10 || !id.endsWith('AL')) {
      throw Exception('El nombre del archivo no tiene un formato válido.');
    }

    // Recuperar la fecha del nombre del documento
    final anio = int.parse(id.substring(0, 4));
    final mes = int.parse(id.substring(4, 6));
    final dia = int.parse(id.substring(6, 8));

    final fecha = DateTime(anio, mes, dia);

    // Validar que la fecha sea real
    if (fecha.year != anio || fecha.month != mes || fecha.day != dia) {
      throw Exception('La fecha del archivo no es válida.');
    }

    _fechaSeleccionada = fecha;

    return obtenerFilas(id);
  }

  // Obtener las filas de un archivo concreto
  Future<List<AlarmaModelo>> obtenerFilas(String nombreArchivo) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('ACTLOG')
        .doc(nombreArchivo)
        .collection('Filas')
        .get();

    return snapshot.docs.map((doc) {
      return AlarmaModelo.fromMap(doc.data());
    }).toList();
  }

  // Buscar alarmas por fecha
  Future<List<AlarmaModelo>> obtenerAlarmasPorFecha(DateTime fecha) async {
    final nombreArchivo = generarNombreArchivo(fecha);

    // Comprobar si existe el documento
    final documento = await FirebaseFirestore.instance
        .collection('ACTLOG')
        .doc(nombreArchivo)
        .get();

    if (!documento.exists) {
      throw Exception(
        'No existe ningún archivo para el día '
        '${fecha.day.toString().padLeft(2, '0')}/'
        '${fecha.month.toString().padLeft(2, '0')}/'
        '${fecha.year}.',
      );
    }

    _nombreArchivo = nombreArchivo;

    return obtenerFilas(nombreArchivo);
  }

  // Mostrar DatePicker
  Future<void> seleccionarFecha() async {
    final DateTime? fecha = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Selecciona la fecha del archivo',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );

    if (fecha != null) {
      setState(() {
        _fechaSeleccionada = fecha;
        _nombreArchivo = generarNombreArchivo(fecha);

        _futureAlarmas = obtenerAlarmasPorFecha(fecha);
      });
    }
  }

  // Compartir gráfico
  Future<void> _compartirGrafico() async {
    try {
      RenderRepaintBoundary? boundary =
          _keyGrafico.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;

      if (boundary == null) return;

      ui.Image image = await boundary.toImage(pixelRatio: 3.0);

      ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData != null) {
        Uint8List pngBytes = byteData.buffer.asUint8List();

        final archivoCompartir = XFile.fromData(
          pngBytes,
          mimeType: 'image/png',
          name: 'reporte_alarmas.png',
        );

        await SharePlus.instance.share(
          ShareParams(
            files: [archivoCompartir],
            text: 'Gráfico de Alarmas de la prensa.',
          ),
        );
      }
    } catch (e) {
      debugPrint('ERROR COMPARTIENDO GRÁFICO: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.small(
        onPressed: _compartirGrafico,
        child: const Icon(Icons.download),
      ),

      body: Column(
        children: [
          // Selector de fecha
          Padding(
            padding: const EdgeInsets.all(16),

            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Fecha seleccionada',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),

                    Text(
                      '${_fechaSeleccionada.day.toString().padLeft(2, '0')}/'
                      '${_fechaSeleccionada.month.toString().padLeft(2, '0')}/'
                      '${_fechaSeleccionada.year}',

                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                IconButton(
                  onPressed: seleccionarFecha,
                  icon: const Icon(Icons.calendar_month),
                  tooltip: 'Seleccionar fecha',
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Gráfico
          Expanded(
            child: FutureBuilder<List<AlarmaModelo>>(
              future: _futureAlarmas,

              builder: (context, snapshot) {
                // Estado de carga
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Estado de error
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),

                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 45,
                          ),

                          const SizedBox(height: 12),

                          Text(
                            snapshot.error.toString().replaceFirst(
                              'Exception: ',
                              '',
                            ),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16),
                          ),

                          const SizedBox(height: 16),

                          TextButton.icon(
                            onPressed: seleccionarFecha,
                            icon: const Icon(Icons.calendar_month),
                            label: const Text('Elegir otra fecha'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Obtener lista de alarmas
                final List<AlarmaModelo> alarmasDiarias = snapshot.data ?? [];

                // Comprobar si existen alarmas
                if (alarmasDiarias.isEmpty) {
                  return const Center(
                    child: Text('El archivo no contiene alarmas.'),
                  );
                }

                // Contabilizar alarmas de tipo Entrada
                Map<String, int> conteoDescripciones = {};

                for (var alarma in alarmasDiarias) {
                  if (alarma.tipo == "Entrada") {
                    conteoDescripciones[alarma.descripcion] =
                        (conteoDescripciones[alarma.descripcion] ?? 0) + 1;
                  }
                }

                // Ordenar de mayor a menor
                var listaOrdenada = conteoDescripciones.entries.toList()
                  ..sort((a, b) => b.value.compareTo(a.value));

                int valorMaximo = listaOrdenada.isNotEmpty
                    ? listaOrdenada.first.value
                    : 1;

                return SingleChildScrollView(
                  child: RepaintBoundary(
                    key: _keyGrafico,

                    child: Container(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      padding: const EdgeInsets.all(16.0),

                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8),

                            child: Text(
                              "Archivo: $_nombreArchivo",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          if (listaOrdenada.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('No hay alarmas de tipo Entrada'),
                            ),

                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: listaOrdenada.length,

                            itemBuilder: (context, index) {
                              final entry = listaOrdenada[index];

                              final String descripcion = entry.key;
                              final int cantidad = entry.value;

                              double porcentaje = cantidad / valorMaximo;

                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8.0,
                                ),

                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,

                                      children: [
                                        Expanded(
                                          child: Text(
                                            descripcion,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),

                                        Text(
                                          '$cantidad veces',
                                          style: TextStyle(
                                            color: Colors.blue.shade700,
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 6),

                                    LinearProgressIndicator(
                                      value: porcentaje,
                                      backgroundColor: Colors.grey.shade200,
                                      color: Colors.blueAccent,
                                      minHeight: 8,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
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
