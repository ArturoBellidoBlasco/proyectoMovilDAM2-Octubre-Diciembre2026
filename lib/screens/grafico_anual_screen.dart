import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:app_movil_tfg_v1/model/alarma_modelo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/rendering.dart';

// Resultado de la consulta anual
class ResultadoAnual {
  final List<int> cantidades;
  final int archivosEncontrados;

  ResultadoAnual({required this.cantidades, required this.archivosEncontrados});
}

class GraficoAnualScreen extends StatefulWidget {
  const GraficoAnualScreen({super.key});

  @override
  State<GraficoAnualScreen> createState() => _GraficoAnualScreenState();
}

class _GraficoAnualScreenState extends State<GraficoAnualScreen> {
  final GlobalKey _keyGrafico = GlobalKey();

  late Future<ResultadoAnual> _futureAlarmas;

  int _anioSeleccionado = DateTime.now().year;

  bool _compartiendo = false;

  // Nombres de los meses
  final List<String> mesesDelAnio = [
    'Ene',
    'Feb',
    'Mar',
    'Abr',
    'May',
    'Jun',
    'Jul',
    'Ago',
    'Sep',
    'Oct',
    'Nov',
    'Dic',
  ];

  @override
  void initState() {
    super.initState();
    _futureAlarmas = obtenerUltimoAnio();
  }

  // Obtener el último año que contiene archivos
  Future<ResultadoAnual> obtenerUltimoAnio() async {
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

    if (fecha.year != anio || fecha.month != mes || fecha.day != dia) {
      throw Exception('La fecha del archivo no es válida.');
    }

    if (mounted) {
      setState(() {
        _anioSeleccionado = anio;
      });
    }

    return obtenerAlarmasAnuales(anio);
  }

  // Consultar todos los archivos de un año
  Future<ResultadoAnual> obtenerAlarmasAnuales(int anio) async {
    final nombreInicio = '${anio}0101AL';
    final nombreFin = '${anio}1231AL';

    // Obtener todos los documentos diarios del año.
    // Los identificadores están ordenados como yyyyMMddAL.
    final archivos = await FirebaseFirestore.instance
        .collection('ACTLOG')
        .where(FieldPath.documentId, isGreaterThanOrEqualTo: nombreInicio)
        .where(FieldPath.documentId, isLessThanOrEqualTo: nombreFin)
        .get();

    // Una posición por cada mes.
    final List<int> conteoPorMes = List.filled(12, 0);

    if (archivos.docs.isEmpty) {
      return ResultadoAnual(cantidades: conteoPorMes, archivosEncontrados: 0);
    }

    // Consultar las filas de todos los archivos encontrados.
    final resultados = await Future.wait(
      archivos.docs.map((documento) async {
        final id = documento.id;

        // Comprobar el formato del identificador.
        if (id.length != 10 || !id.endsWith('AL')) {
          return null;
        }

        final mes = int.tryParse(id.substring(4, 6));

        if (mes == null || mes < 1 || mes > 12) {
          return null;
        }

        // Consultar las alarmas del día.
        final filas = await FirebaseFirestore.instance
            .collection('ACTLOG')
            .doc(id)
            .collection('Filas')
            .get();

        int cantidadEntradas = 0;

        for (final fila in filas.docs) {
          final alarma = AlarmaModelo.fromMap(fila.data());

          if (alarma.tipo == 'Entrada') {
            cantidadEntradas++;
          }
        }

        // Devolver el mes y la cantidad de entradas.
        return MapEntry(mes - 1, cantidadEntradas);
      }),
    );

    // Sumar las cantidades de cada día en su correspondiente mes.
    for (final resultado in resultados) {
      if (resultado != null) {
        conteoPorMes[resultado.key] += resultado.value;
      }
    }

    return ResultadoAnual(
      cantidades: conteoPorMes,
      archivosEncontrados: archivos.docs.length,
    );
  }

  // Seleccionar un año mediante el calendario
  Future<void> seleccionarAnio() async {
    final DateTime? fecha = await showDatePicker(
      context: context,
      initialDate: DateTime(_anioSeleccionado, 1, 1),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Selecciona cualquier día del año',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );

    if (fecha != null) {
      setState(() {
        _anioSeleccionado = fecha.year;
        _futureAlarmas = obtenerAlarmasAnuales(fecha.year);
      });
    }
  }

  // Generar las barras del gráfico
  List<BarChartGroupData> generarBarras(
    List<int> conteoPorMes,
    double anchoBarra,
  ) {
    return List.generate(conteoPorMes.length, (index) {
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: conteoPorMes[index].toDouble(),
            width: anchoBarra,
            color: Colors.blueAccent,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    });
  }

  // Construir el gráfico anual
  Widget construirGrafico({
    required List<int> cantidades,
    required double maxY,
    required Color colorTexto,
    required double alturaGrafico,
  }) {
    return BarChart(
      BarChartData(
        borderData: FlBorderData(show: true),
        minY: 0,
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,

        gridData: FlGridData(show: true, drawVerticalLine: false),

        titlesData: FlTitlesData(
          // Ocultar títulos superiores
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),

          // Ocultar títulos derechos
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),

          // Eje vertical
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 45,
              getTitlesWidget: (double value, TitleMeta meta) {
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    value.toInt().toString(),
                    style: TextStyle(color: colorTexto, fontSize: 10),
                  ),
                );
              },
            ),
          ),

          // Eje horizontal: meses
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: 1,
              getTitlesWidget: (double value, TitleMeta meta) {
                final int index = value.toInt();

                if (index < 0 || index >= mesesDelAnio.length) {
                  return const SizedBox.shrink();
                }

                return SideTitleWidget(
                  meta: meta,
                  space: 8,
                  child: Text(
                    mesesDelAnio[index],
                    style: TextStyle(
                      color: colorTexto,
                      fontWeight: FontWeight.w500,
                      fontSize: 11,
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        barGroups: generarBarras(cantidades, 16),
      ),
      duration: const Duration(milliseconds: 250),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorTexto = Theme.of(context).colorScheme.onSurface;

    final double alturaPantalla = MediaQuery.of(context).size.height;

    final double alturaGrafico = (alturaPantalla * 0.55).clamp(280.0, 450.0);

    return Scaffold(
      body: Column(
        children: [
          // Selector del año
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Año seleccionado',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                    Text(
                      '$_anioSeleccionado',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                IconButton(
                  onPressed: _compartiendo ? null : seleccionarAnio,
                  icon: const Icon(Icons.calendar_month),
                  tooltip: 'Seleccionar año',
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Gráfico anual
          Expanded(
            child: FutureBuilder<ResultadoAnual>(
              future: _futureAlarmas,
              builder: (context, snapshot) {
                // Cargando
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Error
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
                            onPressed: seleccionarAnio,
                            icon: const Icon(Icons.calendar_month),
                            label: const Text('Elegir otro año'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final resultado = snapshot.data!;

                final cantidades = resultado.cantidades;

                // Comprobar si existen archivos
                if (resultado.archivosEncontrados == 0) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.insert_chart_outlined,
                          size: 45,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        const Text('No existen archivos para este año.'),
                        const SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: seleccionarAnio,
                          icon: const Icon(Icons.calendar_month),
                          label: const Text('Elegir otro año'),
                        ),
                      ],
                    ),
                  );
                }

                // Calcular el valor máximo
                final double valorMaximo = cantidades
                    .reduce((a, b) => a > b ? a : b)
                    .toDouble();

                final double maxY = valorMaximo == 0 ? 10 : valorMaximo * 1.15;

                return SingleChildScrollView(
                  child: RepaintBoundary(
                    key: _keyGrafico,
                    child: Container(
                      width: double.infinity,
                      color: Theme.of(context).scaffoldBackgroundColor,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // Título del gráfico
                          Text(
                            'ALARMAS DE ENTRADA - $_anioSeleccionado',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: colorTexto,
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Gráfico de barras
                          SizedBox(
                            height: alturaGrafico,
                            child: construirGrafico(
                              cantidades: cantidades,
                              maxY: maxY,
                              colorTexto: colorTexto,
                              alturaGrafico: alturaGrafico,
                            ),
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
