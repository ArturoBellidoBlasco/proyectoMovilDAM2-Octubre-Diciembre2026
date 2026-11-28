
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:app_movil_tfg_v1/model/alarma_modelo.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/rendering.dart';

// Datos que utilizaremos para representar la semana
class ResultadoSemana {
  final List<DateTime> dias;
  final List<int> cantidades;

  ResultadoSemana({
    required this.dias,
    required this.cantidades,
  });
}

class GraficoSemanalScreen extends StatefulWidget {
  const GraficoSemanalScreen({super.key});

  @override
  State<GraficoSemanalScreen> createState() =>
      _GraficoSemanalScreenState();
}

class _GraficoSemanalScreenState extends State<GraficoSemanalScreen> {
  final GlobalKey _keyGrafico = GlobalKey();

  late Future<ResultadoSemana> _futureAlarmas;

  DateTime _fechaSeleccionada = DateTime.now();

  @override
  void initState() {
    super.initState();
    _futureAlarmas = obtenerUltimaSemana();
  }

  // Generar el identificador del archivo diario
  String generarNombreArchivo(DateTime fecha) {
    final anio = fecha.year.toString().padLeft(4, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');

    return '$anio$mes${dia}AL';
  }

  // Obtener el lunes de la semana seleccionada
  DateTime obtenerLunes(DateTime fecha) {
    return DateTime(
      fecha.year,
      fecha.month,
      fecha.day,
    ).subtract(Duration(days: fecha.weekday - 1));
  }

  // Obtener la semana más reciente disponible
  Future<ResultadoSemana> obtenerUltimaSemana() async {
    final archivos = await FirebaseFirestore.instance
        .collection('ACTLOG')
        .orderBy(FieldPath.documentId, descending: true)
        .limit(1)
        .get();

    if (archivos.docs.isEmpty) {
      throw Exception('No hay archivos disponibles.');
    }

    final id = archivos.docs.first.id;

    if (id.length != 10 || !id.endsWith('AL')) {
      throw Exception('El nombre del archivo no tiene un formato válido.');
    }

    final anio = int.tryParse(id.substring(0, 4));
    final mes = int.tryParse(id.substring(4, 6));
    final dia = int.tryParse(id.substring(6, 8));

    if (anio == null || mes == null || dia == null) {
      throw Exception('No se puede interpretar la fecha del archivo.');
    }

    final fecha = DateTime(anio, mes, dia);

    if (fecha.year != anio ||
        fecha.month != mes ||
        fecha.day != dia) {
      throw Exception('La fecha del archivo no es válida.');
    }

    _fechaSeleccionada = fecha;

    if (mounted) {
      setState(() {});
    }

    return obtenerAlarmasSemana(fecha);
  }

  // Obtener las alarmas de los siete días
  Future<ResultadoSemana> obtenerAlarmasSemana(
    DateTime fecha,
  ) async {
    final lunes = obtenerLunes(fecha);

    final dias = List.generate(
      7,
      (index) => lunes.add(Duration(days: index)),
    );

    // Consultar los siete archivos en paralelo
    final cantidades = await Future.wait(
      dias.map((dia) async {
        final nombreArchivo = generarNombreArchivo(dia);

        final documento = await FirebaseFirestore.instance
            .collection('ACTLOG')
            .doc(nombreArchivo)
            .get();

        // Si no existe el archivo, ese día tiene cero alarmas
        if (!documento.exists) {
          return 0;
        }

        // Obtener las filas del archivo
        final filas = await FirebaseFirestore.instance
            .collection('ACTLOG')
            .doc(nombreArchivo)
            .collection('Filas')
            .get();

        // Contar alarmas de tipo Entrada
        int cantidad = 0;

        for (final fila in filas.docs) {
          final alarma = AlarmaModelo.fromMap(fila.data());

          if (alarma.tipo == 'Entrada') {
            cantidad++;
          }
        }

        return cantidad;
      }),
    );

    return ResultadoSemana(
      dias: dias,
      cantidades: cantidades,
    );
  }

  // Seleccionar una fecha para consultar su semana
  Future<void> seleccionarFecha() async {
    final DateTime? fecha = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Selecciona un día de la semana',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );

    if (fecha != null) {
      setState(() {
        _fechaSeleccionada = fecha;
        _futureAlarmas = obtenerAlarmasSemana(fecha);
      });
    }
  }

  // Formatear fecha
  String formatearFecha(DateTime fecha) {
    return '${fecha.day.toString().padLeft(2, '0')}/'
        '${fecha.month.toString().padLeft(2, '0')}/'
        '${fecha.year}';
  }

  // Formatear etiqueta del eje horizontal
  String formatearDia(DateTime fecha) {
    return '${fecha.day.toString().padLeft(2, '0')}/'
        '${fecha.month.toString().padLeft(2, '0')}';
  }

  // Compartir gráfico
  Future<void> _compartirGrafico() async {
    try {
      final boundary = _keyGrafico.currentContext
          ?.findRenderObject() as RenderRepaintBoundary?;

      if (boundary == null) return;

      final ui.Image image = await boundary.toImage(
        pixelRatio: 3.0,
      );

      final byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData != null) {
        final Uint8List pngBytes = byteData.buffer.asUint8List();

        final archivoCompartir = XFile.fromData(
          pngBytes,
          mimeType: 'image/png',
          name: 'reporte_semanal.png',
        );

        await SharePlus.instance.share(
          ShareParams(
            files: [archivoCompartir],
            text: 'Gráfico de Alarmas semanales de la prensa',
          ),
        );
      }
    } catch (e) {
      debugPrint('ERROR COMPARTIENDO GRÁFICO: $e');
    }
  }

  // Generar las barras del gráfico
  List<BarChartGroupData> generarBarras(
    List<int> cantidades,
  ) {
    return List.generate(cantidades.length, (index) {
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: cantidades[index].toDouble(),
            width: 25,
            color: Colors.blueAccent,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final lunes = obtenerLunes(_fechaSeleccionada);
    final domingo = lunes.add(const Duration(days: 6));

    return Scaffold(
      body: Column(
        children: [
          // Selector de semana
          Padding(
            padding: const EdgeInsets.all(12),

            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      'Semana seleccionada',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),

                    Text(
                      '${formatearFecha(lunes)} - '
                      '${formatearFecha(domingo)}',

                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                IconButton(
                  onPressed: seleccionarFecha,
                  icon: const Icon(Icons.calendar_month),
                  tooltip: 'Seleccionar semana',
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Gráfico semanal
          Expanded(
            child: FutureBuilder<ResultadoSemana>(
              future: _futureAlarmas,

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
                          ),

                          const SizedBox(height: 16),

                          TextButton.icon(
                            onPressed: seleccionarFecha,
                            icon: const Icon(Icons.calendar_month),
                            label: const Text('Elegir otra semana'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final resultado = snapshot.data!;

                final cantidades = resultado.cantidades;
                final dias = resultado.dias;

                final double valorMaximo = cantidades.isNotEmpty
                    ? cantidades.reduce((a, b) => a > b ? a : b).toDouble()
                    : 0;

                // Evitar que el gráfico tenga un máximo de cero
                final double maxY = valorMaximo == 0
                    ? 10
                    : valorMaximo * 1.15;

                return SingleChildScrollView(
                  child: RepaintBoundary(
                    key: _keyGrafico,

                    child: Container(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      padding: const EdgeInsets.all(16),

                      child: Column(
                        children: [
                          const Text(
                            'ALARMAS DE ENTRADA POR DÍA',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            '${formatearFecha(lunes)} - '
                            '${formatearFecha(domingo)}',
                            style: const TextStyle(
                              fontSize: 13,
                            ),
                          ),

                          const SizedBox(height: 20),

                          SizedBox(
                            height: 350,

                            child: BarChart(
                              BarChartData(
                                borderData: FlBorderData(show: true),

                                maxY: maxY,

                                minY: 0,

                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                ),

                                titlesData: FlTitlesData(
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: false,
                                    ),
                                  ),

                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: false,
                                    ),
                                  ),

                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 35,
                                    ),
                                  ),

                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 40,

                                      getTitlesWidget: (
                                        double value,
                                        TitleMeta meta,
                                      ) {
                                        final index = value.toInt();

                                        if (index >= 0 &&
                                            index < dias.length) {
                                          const nombresDias = [
                                            'Lun',
                                            'Mar',
                                            'Mié',
                                            'Jue',
                                            'Vie',
                                            'Sáb',
                                            'Dom',
                                          ];

                                          return SideTitleWidget(
                                            meta: meta,

                                            child: Text(
                                              nombresDias[index],
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 11,
                                              ),
                                            ),
                                          );
                                        }

                                        return const SizedBox.shrink();
                                      },
                                    ),
                                  ),
                                ),

                                barGroups: generarBarras(cantidades),
                              ),
                            ),
                          ),

                          const SizedBox(height: 15),

                          // Resumen numérico de cada día
                          ...List.generate(7, (index) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 3,
                              ),

                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,

                                children: [
                                  Text(
                                    '${formatearDia(dias[index])} '
                                    '(${[
                                      'Lunes',
                                      'Martes',
                                      'Miércoles',
                                      'Jueves',
                                      'Viernes',
                                      'Sábado',
                                      'Domingo',
                                    ][index]})',
                                  ),

                                  Text(
                                    '${cantidades[index]} alarmas',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(8),

            child: TextButton.icon(
              onPressed: _compartirGrafico,
              label: const Text('Descargar gráfico'),
              icon: const Icon(Icons.download),
            ),
          ),
        ],
      ),
    );
  }
}
