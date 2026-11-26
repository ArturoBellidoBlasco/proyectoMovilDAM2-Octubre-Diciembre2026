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

class GraficoAnualScreen extends StatefulWidget {
  const GraficoAnualScreen({super.key});

  @override
  State<GraficoAnualScreen> createState() => _GraficoAnualScreenState();
}

class _GraficoAnualScreenState extends State<GraficoAnualScreen> {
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
    // Generación de datos de prueba (Tu lógica original)
    List<List<List<AlarmaModelo>>> alarmasAnuales = List.generate(
      12,
      (mes) => List.generate(
        30,
        (dia) => List.generate(
          random.nextInt(150) + 1,
          (index) => AlarmaModelo(
            fecha: "${dia + 1}/${mes + 1}/2026",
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

    List<int> conteoPorMes = List.filled(12, 0);

    for (int mes = 0; mes < alarmasAnuales.length; mes++) {
      List<List<AlarmaModelo>> alarmasMensuales = alarmasAnuales[mes];

      for (List<AlarmaModelo> alarmasDiarias in alarmasMensuales) {
        for (AlarmaModelo alarma in alarmasDiarias) {
          if (alarma.tipo == "Entrada") {
            conteoPorMes[mes]++;
          }
        }
      }
    }

    const List<String> mesesDelAnio = [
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

    String anyo = alarmasAnuales[0][0][0].fecha.split('/').last;

    double valorMaximoBarra = conteoPorMes.reduce(max).toDouble() * 1.1;

    double anchoBarraFijo = 16.0;

    double alturaPantalla = MediaQuery.of(context).size.height;
    double alturaGrafico = alturaPantalla * 0.65;

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              "Año $anyo",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          RepaintBoundary(
            key: _keyGrafico,
            child:Padding(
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
                          if (index >= 0 && index < mesesDelAnio.length) {
                            return SideTitleWidget(
                              meta: meta,
                              child: Text(
                                mesesDelAnio[index],
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                  barGroups: generarBarras(conteoPorMes, anchoBarraFijo),
                ),
              ),
            ),
          )),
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

  List<BarChartGroupData> generarBarras(
    List<int> conteoPorMes,
    double anchoBarra,
  ) {
    List<BarChartGroupData> listaBarras = [];

    for (int i = 0; i < conteoPorMes.length; i++) {
      listaBarras.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: conteoPorMes[i].toDouble(),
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
