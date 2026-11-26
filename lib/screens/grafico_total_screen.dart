import 'dart:math';

import 'package:app_movil_tfg_v1/model/alarma_modelo.dart';
<<<<<<< HEAD
import 'package:flutter/material.dart';
=======
import 'package:material_ui/material_ui.dart';
>>>>>>> 988a545 (Solo faltan graficos)
import 'package:fl_chart/fl_chart.dart';

import 'dart:ui' as ui;

import 'package:share_plus/share_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

class GraficoTotalScreen extends StatefulWidget {
  const GraficoTotalScreen({super.key});

  @override
  State<GraficoTotalScreen> createState() => _GraficoTotalScreenState();
}

class _GraficoTotalScreenState extends State<GraficoTotalScreen> {
  Random random = Random();

  final GlobalKey _keyGrafico = GlobalKey();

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
            text: 'Mira el reporte de mis alarmas diarias.',
          ),
        );
      }
    } catch (e) {
      //Error al generar el archivo
    }
  }

  @override
  Widget build(BuildContext context) {
    List<List<List<AlarmaModelo>>> alarmasAnuales = List.generate(
      12,
      (mes) => List.generate(
        30,
        (dia) => List.generate(
          random.nextInt(150) + 1,
          (index) => AlarmaModelo(
            fecha: "${dia + 1}/${mes + 1}/${2023 + random.nextInt(4)}",
<<<<<<< HEAD
            hora: Duration(
=======
            horaD: Duration(
>>>>>>> 988a545 (Solo faltan graficos)
              hours: random.nextInt(24),
              minutes: random.nextInt(60),
            ),
            tipo: "Entrada",
            descripcion: "Alarma número ${random.nextInt(5) + 1}",
          ),
        ),
      ),
    );

    Map<String, int> conteoPorAnio = {};

    for (int mes = 0; mes < alarmasAnuales.length; mes++) {
      List<List<AlarmaModelo>> alarmasMensuales = alarmasAnuales[mes];

      for (List<AlarmaModelo> alarmasDiarias in alarmasMensuales) {
        for (AlarmaModelo alarma in alarmasDiarias) {
          if (alarma.tipo == "Entrada") {
            String anio = alarma.fecha.split('/').last;

            conteoPorAnio[anio] = (conteoPorAnio[anio] ?? 0) + 1;
          }
        }
      }
    }

    List<String> listaAnios = conteoPorAnio.keys.toList()..sort();

    double valorMaximoBarra = conteoPorAnio.isNotEmpty
        ? conteoPorAnio.values.reduce(max).toDouble() * 1.1
        : 10.0;

    double anchoPantalla = MediaQuery.of(context).size.width - 32;
    int totalBarras = listaAnios.length;
    double anchoBarraDinamico = totalBarras > 0
        ? (anchoPantalla / totalBarras) * 0.4
        : 30.0;

    if (anchoBarraDinamico > 40.0) anchoBarraDinamico = 40.0;
    if (anchoBarraDinamico < 15.0) anchoBarraDinamico = 15.0;

    double alturaPantalla = MediaQuery.of(context).size.height;
    double alturaGrafico = alturaPantalla * 0.65;

    return Scaffold(
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              "Comparativa por Años",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          RepaintBoundary(
            key: _keyGrafico,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                height: alturaGrafico,
                child: BarChart(
                  BarChartData(
                    borderData: FlBorderData(show: true),
                    maxY: valorMaximoBarra,
                    alignment: BarChartAlignment.spaceAround,
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          getTitlesWidget: (double value, TitleMeta meta) {
                            int index = value.toInt();
                            if (index >= 0 && index < listaAnios.length) {
                              return SideTitleWidget(
                                meta: meta,
                                child: Text(
                                  listaAnios[index],
                                  style: const TextStyle(
                                    color: Colors.black,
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
                    barGroups: generarBarrasPorAnio(
                      conteoPorAnio,
                      listaAnios,
                      anchoBarraDinamico,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextButton.icon(
              onPressed: () {
                _compartirGrafico();
              },
              label: const Text("Descargar Gráfico"),
              icon: const Icon(Icons.download),
            ),
          ),
        ],
      ),
    );
  }

  List<BarChartGroupData> generarBarrasPorAnio(
    Map<String, int> conteoPorAnio,
    List<String> listaAnios,
    double anchoBarra,
  ) {
    List<BarChartGroupData> listaBarras = [];

    for (int i = 0; i < listaAnios.length; i++) {
      String anio = listaAnios[i];
      int cantidad = conteoPorAnio[anio] ?? 0;

      listaBarras.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: cantidad.toDouble(),
              width: anchoBarra,
              color: Colors.blueAccent,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
    }

    return listaBarras;
  }
}
