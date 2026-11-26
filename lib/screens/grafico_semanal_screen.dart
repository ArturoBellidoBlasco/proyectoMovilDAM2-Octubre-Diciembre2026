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

class GraficoSemanalScreen extends StatefulWidget {
  const GraficoSemanalScreen({super.key});

  @override
  State<GraficoSemanalScreen> createState() => _GraficoSemanalScreenState();
}

class _GraficoSemanalScreenState extends State<GraficoSemanalScreen> {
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
            text: 'Gráfico de Alarmas semanales de la prensa',
          ),
        );
      }
    } catch (e) {
      //Error al generar el archivo
    }
  }

  @override
  Widget build(BuildContext context) {
    // Generación de datos de prueba

    List<List<AlarmaModelo>> alarmasSemanales = List.generate(
      7,
      (dia) => List.generate(
        random.nextInt(150) + 1,
        (index) => AlarmaModelo(
          fecha: "${dia + 1}/11/2026",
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
    );

    Map<String, int> conteoAlarmas = {};
    for (List<AlarmaModelo> alarmasDiarias in alarmasSemanales) {
      for (var alarma in alarmasDiarias) {
        if (alarma.tipo == "Entrada") {
          conteoAlarmas[alarma.fecha] = (conteoAlarmas[alarma.fecha] ?? 0) + 1;
        }
      }
    }

    List<String> numeroAlarmasDiarias = conteoAlarmas.keys.toList();

    double valorMaximoBarra = conteoAlarmas.isNotEmpty
        ? conteoAlarmas.values.reduce(max).toDouble()
        : 10.0;

    double alturaPantalla = MediaQuery.of(context).size.height;
    double alturaGrafico = alturaPantalla * 0.65;

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              "Semana: ${numeroAlarmasDiarias.first} - ${numeroAlarmasDiarias.last}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          RepaintBoundary(
            key: _keyGrafico,
            child: Padding(
<<<<<<< HEAD
              padding: const EdgeInsets.all(16.0),
=======
              padding: const EdgeInsets.only(right: 16.0),
>>>>>>> 988a545 (Solo faltan graficos)
              child: SizedBox(
                height: alturaGrafico,
                child: BarChart(
                  BarChartData(
                    borderData: FlBorderData(show: true),
                    maxY: valorMaximoBarra,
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
                            if (index >= 0 &&
                                index < numeroAlarmasDiarias.length) {
                              return SideTitleWidget(
                                meta: meta,
                                child: Text(
                                  numeroAlarmasDiarias[index],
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
                    barGroups: generarBarras(conteoAlarmas),
                  ),
                ),
              ),
            ),
          ),
<<<<<<< HEAD
          Padding(
            padding: EdgeInsets.all(8),
            child: TextButton.icon(
              onPressed: () {
                _compartirGrafico();
              },
              label: Text("Descargar Gráfico"),
              icon: Icon(Icons.download),
            ),
=======
          TextButton.icon(
            onPressed: () {
              _compartirGrafico();
            },
            label: Text("Descargar Gráfico"),
            icon: Icon(Icons.download),
>>>>>>> 988a545 (Solo faltan graficos)
          ),
        ],
      ),
    );
  }

  List<BarChartGroupData> generarBarras(Map<String, int> conteoDescripciones) {
    List<BarChartGroupData> listaBarras = [];
    int index = 0;

    for (int cantidad in conteoDescripciones.values) {
      listaBarras.add(
        BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: cantidad.toDouble(),
              width: 30,
              color: Colors.blueAccent,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );

      index++;
    }

    return listaBarras;
  }
}
