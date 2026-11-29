import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/rendering.dart';

// Resultado de la consulta de todos los años
class ResultadoTotal {
  final List<int> anios;
  final List<int> cantidades;
  final int archivosEncontrados;

  ResultadoTotal({
    required this.anios,
    required this.cantidades,
    required this.archivosEncontrados,
  });
}

class GraficoTotalScreen extends StatefulWidget {
  const GraficoTotalScreen({super.key});

  @override
  State<GraficoTotalScreen> createState() => _GraficoTotalScreenState();
}

class _GraficoTotalScreenState extends State<GraficoTotalScreen> {
  final GlobalKey _keyGrafico = GlobalKey();

  late Future<ResultadoTotal> _futureAlarmas;

  bool _modoCaptura = false;
  bool _compartiendo = false;

  @override
  void initState() {
    super.initState();
    _futureAlarmas = obtenerAlarmasTotales();
  }

  // Obtener todos los años y contar las alarmas de tipo Entrada.
  Future<ResultadoTotal> obtenerAlarmasTotales() async {
    final archivos = await FirebaseFirestore.instance
        .collection('ACTLOG')
        .get();

    if (archivos.docs.isEmpty) {
      return ResultadoTotal(anios: [], cantidades: [], archivosEncontrados: 0);
    }

    // Agrupar los documentos por año.
    final Map<int, int> conteoPorAnio = {};

    // Filtrar documentos con formato yyyyMMddAL.
    final documentosValidos = archivos.docs.where((documento) {
      final id = documento.id;

      if (id.length != 10 || !id.endsWith('AL')) {
        return false;
      }

      final anio = int.tryParse(id.substring(0, 4));
      final mes = int.tryParse(id.substring(4, 6));
      final dia = int.tryParse(id.substring(6, 8));

      if (anio == null || mes == null || dia == null) {
        return false;
      }

      final fecha = DateTime(anio, mes, dia);

      return fecha.year == anio && fecha.month == mes && fecha.day == dia;
    }).toList();

    // Inicializar los años encontrados, incluso si tienen cero entradas.
    for (final documento in documentosValidos) {
      final anio = int.parse(documento.id.substring(0, 4));
      conteoPorAnio.putIfAbsent(anio, () => 0);
    }

    // Consultar las filas de todos los archivos en paralelo.
    final resultados = await Future.wait(
      documentosValidos.map((documento) async {
        final id = documento.id;
        final anio = int.parse(id.substring(0, 4));

        final filas = await FirebaseFirestore.instance
            .collection('ACTLOG')
            .doc(id)
            .collection('Filas')
            .get();

        int cantidadEntradas = 0;

        for (final fila in filas.docs) {
          final tipo = fila.data()['Tipo'];

          if (tipo == 'Entrada') {
            cantidadEntradas++;
          }
        }

        return MapEntry(anio, cantidadEntradas);
      }),
    );

    // Sumar las entradas de cada día a su año correspondiente.
    for (final resultado in resultados) {
      conteoPorAnio[resultado.key] =
          (conteoPorAnio[resultado.key] ?? 0) + resultado.value;
    }

    // Ordenar los años de menor a mayor.
    final anios = conteoPorAnio.keys.toList()..sort();

    final cantidades = anios.map((anio) => conteoPorAnio[anio] ?? 0).toList();

    return ResultadoTotal(
      anios: anios,
      cantidades: cantidades,
      archivosEncontrados: documentosValidos.length,
    );
  }

  // Generar las barras del gráfico.
  List<BarChartGroupData> generarBarrasPorAnio(
    List<int> anios,
    List<int> cantidades,
    double anchoBarra,
  ) {
    return List.generate(anios.length, (index) {
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: cantidades[index].toDouble(),
            width: anchoBarra,
            color: Colors.blueAccent,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    });
  }

  // Construir el gráfico.
  Widget construirGrafico({
    required List<int> anios,
    required List<int> cantidades,
    required double maxY,
    required double anchoBarra,
    required Color colorTexto,
  }) {
    return BarChart(
      BarChartData(
        borderData: FlBorderData(show: true),
        minY: 0,
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,

        gridData: FlGridData(show: true, drawVerticalLine: false),

        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),

          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),

          // Eje vertical.
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 50,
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

          // Eje horizontal: años.
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: 1,
              getTitlesWidget: (double value, TitleMeta meta) {
                final index = value.toInt();

                if (index < 0 || index >= anios.length) {
                  return const SizedBox.shrink();
                }

                return SideTitleWidget(
                  meta: meta,
                  space: 8,
                  child: Text(
                    anios[index].toString(),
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

        barGroups: generarBarrasPorAnio(anios, cantidades, anchoBarra),
      ),
      duration: const Duration(milliseconds: 250),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorTexto = Theme.of(context).colorScheme.onSurface;

    final double anchoPantalla = MediaQuery.of(context).size.width - 32;

    final double alturaPantalla = MediaQuery.of(context).size.height;

    final double alturaGrafico = (alturaPantalla * 0.55).clamp(280.0, 450.0);

    return Scaffold(
      body: Column(
        children: [
          SizedBox(height: 12),

          // Gráfico.
          Expanded(
            child: FutureBuilder<ResultadoTotal>(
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
                            snapshot.error.toString(),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final resultado = snapshot.data!;

                final anios = resultado.anios;
                final cantidades = resultado.cantidades;

                if (anios.isEmpty) {
                  return const Center(
                    child: Text('No existen archivos disponibles.'),
                  );
                }

                final double valorMaximo = cantidades
                    .reduce((a, b) => a > b ? a : b)
                    .toDouble();

                final double maxY = valorMaximo == 0 ? 10 : valorMaximo * 1.15;

                // Reservar espacio para cada año.
                final double anchoGrafico =
                    (anios.length * 80.0) > anchoPantalla
                    ? anios.length * 80.0
                    : anchoPantalla;

                double anchoBarra = 24.0;

                if (anchoGrafico / anios.length * 0.4 < 24) {
                  anchoBarra = 16.0;
                }

                // Modo de captura: gráfico completo.
                if (_modoCaptura) {
                  final double anchoCaptura = anchoGrafico + 32;

                  return SingleChildScrollView(
                    child: OverflowBox(
                      alignment: Alignment.topLeft,
                      minWidth: anchoCaptura,
                      maxWidth: anchoCaptura,
                      minHeight: alturaGrafico + 90,
                      maxHeight: alturaGrafico + 90,
                      child: RepaintBoundary(
                        key: _keyGrafico,
                        child: Container(
                          width: anchoCaptura,
                          height: alturaGrafico + 90,
                          color: Theme.of(context).scaffoldBackgroundColor,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Text(
                                'COMPARATIVA DE ALARMAS POR AÑOS',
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
                                height: alturaGrafico,
                                child: construirGrafico(
                                  anios: anios,
                                  cantidades: cantidades,
                                  maxY: maxY,
                                  anchoBarra: anchoBarra,
                                  colorTexto: colorTexto,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }

                // Modo normal: desplazamiento horizontal si es necesario.
                return SingleChildScrollView(
                  child: Container(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          'COMPARATIVA DE ALARMAS POR AÑOS',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: colorTexto,
                          ),
                        ),

                        const SizedBox(height: 20),

                        SizedBox(
                          height: alturaGrafico,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SizedBox(
                              width: anchoGrafico,
                              height: alturaGrafico,
                              child: construirGrafico(
                                anios: anios,
                                cantidades: cantidades,
                                maxY: maxY,
                                anchoBarra: anchoBarra,
                                colorTexto: colorTexto,
                              ),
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
