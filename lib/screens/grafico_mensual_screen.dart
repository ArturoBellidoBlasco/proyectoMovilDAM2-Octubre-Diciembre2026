import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:app_movil_tfg_v1/model/alarma_modelo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/rendering.dart';

// Resultado de la consulta mensual
class ResultadoMes {
  final List<DateTime> dias;
  final List<int> cantidades;
  final int archivosEncontrados;

  ResultadoMes({
    required this.dias,
    required this.cantidades,
    required this.archivosEncontrados,
  });
}

class GraficoMensualScreen extends StatefulWidget {
  const GraficoMensualScreen({super.key});

  @override
  State<GraficoMensualScreen> createState() => _GraficoMensualScreenState();
}

class _GraficoMensualScreenState extends State<GraficoMensualScreen> {
  final GlobalKey _keyGrafico = GlobalKey();

  late Future<ResultadoMes> _futureAlarmas;

  DateTime _fechaSeleccionada = DateTime.now();

  bool _modoCaptura = false;
  bool _compartiendo = false;

  @override
  void initState() {
    super.initState();
    _futureAlarmas = obtenerUltimoMes();
  }

  // Generar el identificador del archivo diario
  String generarNombreArchivo(DateTime fecha) {
    final anio = fecha.year.toString().padLeft(4, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');

    return '$anio$mes${dia}AL';
  }

  // Obtener el nombre del mes
  String obtenerNombreMes(int numeroMes) {
    const meses = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];

    return meses[numeroMes - 1];
  }

  // Formatear fecha
  String formatearFecha(DateTime fecha) {
    return '${fecha.day.toString().padLeft(2, '0')}/'
        '${fecha.month.toString().padLeft(2, '0')}/'
        '${fecha.year}';
  }

  // Obtener el último mes con archivos
  Future<ResultadoMes> obtenerUltimoMes() async {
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
        _fechaSeleccionada = fecha;
      });
    }

    return obtenerAlarmasMes(fecha);
  }

  // Obtener las alarmas de todos los días del mes
  Future<ResultadoMes> obtenerAlarmasMes(DateTime fecha) async {
    final anio = fecha.year;
    final mes = fecha.month;

    final numeroDias = DateTime(anio, mes + 1, 0).day;

    final dias = List.generate(
      numeroDias,
      (index) => DateTime(anio, mes, index + 1),
    );

    int archivosEncontrados = 0;

    final resultados = await Future.wait(
      dias.map((dia) async {
        final nombreArchivo = generarNombreArchivo(dia);

        final documento = await FirebaseFirestore.instance
            .collection('ACTLOG')
            .doc(nombreArchivo)
            .get();

        if (!documento.exists) {
          return 0;
        }

        archivosEncontrados++;

        final filas = await FirebaseFirestore.instance
            .collection('ACTLOG')
            .doc(nombreArchivo)
            .collection('Filas')
            .get();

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

    return ResultadoMes(
      dias: dias,
      cantidades: resultados,
      archivosEncontrados: archivosEncontrados,
    );
  }

  // Seleccionar un mes mediante un día del calendario
  Future<void> seleccionarFecha() async {
    final DateTime? fecha = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Selecciona un día del mes',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );

    if (fecha != null) {
      setState(() {
        _fechaSeleccionada = fecha;
        _futureAlarmas = obtenerAlarmasMes(fecha);
      });
    }
  }

  // Generar las barras del gráfico
  List<BarChartGroupData> generarBarras(
    List<int> cantidades,
    double anchoBarraDinamico,
  ) {
    return List.generate(cantidades.length, (index) {
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: cantidades[index].toDouble(),
            width: anchoBarraDinamico,
            color: Colors.blueAccent,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    });
  }

  // Construir el gráfico sin las etiquetas inferiores
  Widget construirGrafico({
    required List<int> cantidades,
    required double maxY,
    required double anchoBarraDinamico,
    required Color colorTexto,
  }) {
    return BarChart(
      BarChartData(
        borderData: FlBorderData(show: true),
        minY: 0,
        maxY: maxY,
        gridData: FlGridData(show: true, drawVerticalLine: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),

          // Eje vertical izquierdo
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: 1,
              getTitlesWidget: (double value, TitleMeta meta) {
                // Solo mostramos números enteros dentro del rango.
                if (value % 1 != 0 || value < 0 || value > maxY) {
                  return const SizedBox.shrink();
                }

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

          // Desactivamos las etiquetas inferiores de fl_chart.
          bottomTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),

        barGroups: generarBarras(cantidades, anchoBarraDinamico),
      ),
    );
  }

  // Construir manualmente las etiquetas de los días
  Widget construirEtiquetasDias({
    required List<DateTime> dias,
    required Color colorTexto,
  }) {
    return SizedBox(
      height: 40,
      child: Padding(
        padding: const EdgeInsets.only(left: 40, right: 4),
        child: Row(
          children: List.generate(dias.length, (index) {
            return Expanded(
              child: Center(
                child: Text(
                  '${dias[index].day}',
                  maxLines: 1,
                  style: TextStyle(
                    color: colorTexto,
                    fontWeight: FontWeight.w500,
                    fontSize: 10,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // Construir gráfico y etiquetas juntos
  Widget construirGraficoCompleto({
    required List<DateTime> dias,
    required List<int> cantidades,
    required double maxY,
    required double anchoBarraDinamico,
    required Color colorTexto,
  }) {
    return SizedBox(
      height: 350,
      child: Column(
        children: [
          SizedBox(
            height: 310,
            child: construirGrafico(
              cantidades: cantidades,
              maxY: maxY,
              anchoBarraDinamico: anchoBarraDinamico,
              colorTexto: colorTexto,
            ),
          ),
          construirEtiquetasDias(dias: dias, colorTexto: colorTexto),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mes = obtenerNombreMes(_fechaSeleccionada.month);
    final anio = _fechaSeleccionada.year;

    final colorTexto = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      body: Column(
        children: [
          // Selector del mes
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Mes seleccionado',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                    Text(
                      '$mes $anio',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: _compartiendo ? null : seleccionarFecha,
                  icon: const Icon(Icons.calendar_month),
                  tooltip: 'Seleccionar mes',
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Gráfico mensual
          Expanded(
            child: FutureBuilder<ResultadoMes>(
              future: _futureAlarmas,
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
                            label: const Text('Elegir otro mes'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final resultado = snapshot.data!;

                final dias = resultado.dias;
                final cantidades = resultado.cantidades;

                if (resultado.archivosEncontrados == 0) {
                  return const Center(
                    child: Text('No existen archivos para este mes.'),
                  );
                }

                // Calcular el valor máximo
                final double valorMaximo = cantidades.isNotEmpty
                    ? cantidades.reduce((a, b) => a > b ? a : b).toDouble()
                    : 0;

                // El máximo del eje siempre será un entero.
                final double maxY = valorMaximo == 0
                    ? 10
                    : (valorMaximo * 1.15).ceilToDouble();

                // Ancho disponible en pantalla
                final double anchoPantalla =
                    MediaQuery.of(context).size.width - 32;

                // Reservar 32 píxeles por cada día
                final double anchoGrafico = anchoPantalla > dias.length * 32.0
                    ? anchoPantalla
                    : dias.length * 32.0;

                // Calcular ancho de las barras
                double anchoBarraDinamico = (anchoGrafico / dias.length) * 0.45;

                if (anchoBarraDinamico > 16) {
                  anchoBarraDinamico = 16;
                }

                if (anchoBarraDinamico < 6) {
                  anchoBarraDinamico = 6;
                }

                // MODO CAPTURA
                if (_modoCaptura) {
                  final double anchoCaptura = anchoGrafico + 32;

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      OverflowBox(
                        alignment: Alignment.topLeft,
                        minWidth: anchoCaptura,
                        maxWidth: anchoCaptura,
                        minHeight: 430,
                        maxHeight: 430,
                        child: RepaintBoundary(
                          key: _keyGrafico,
                          child: Container(
                            width: anchoCaptura,
                            height: 430,
                            color: Theme.of(context).scaffoldBackgroundColor,
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text(
                                  'ALARMAS DE ENTRADA - $mes $anio',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: colorTexto,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                SizedBox(
                                  width: anchoGrafico,
                                  child: construirGraficoCompleto(
                                    dias: dias,
                                    cantidades: cantidades,
                                    maxY: maxY,
                                    anchoBarraDinamico: anchoBarraDinamico,
                                    colorTexto: colorTexto,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }

                // MODO NORMAL
                return SingleChildScrollView(
                  child: Container(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          'ALARMAS DE ENTRADA - $mes $anio',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: colorTexto,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: anchoGrafico,
                            child: construirGraficoCompleto(
                              dias: dias,
                              cantidades: cantidades,
                              maxY: maxY,
                              anchoBarraDinamico: anchoBarraDinamico,
                              colorTexto: colorTexto,
                            ),
                          ),
                        ),
                      ],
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
