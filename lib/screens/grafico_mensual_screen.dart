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

class GraficoMensualScreen extends StatefulWidget {
  const GraficoMensualScreen({super.key});

  @override
  State<GraficoMensualScreen> createState() => _GraficoMensualScreenState();
}

class _GraficoMensualScreenState extends State<GraficoMensualScreen> {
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
            text: 'Gráfico de Alarmas mensuales de la prensa.',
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

    List<List<AlarmaModelo>> alarmasMensuales = List.generate(
      30,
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
    for (List<AlarmaModelo> alarmasDiarias in alarmasMensuales) {
      for (var alarma in alarmasDiarias) {
        if (alarma.tipo == "Entrada") {
          conteoAlarmas[alarma.fecha] = (conteoAlarmas[alarma.fecha] ?? 0) + 1;
        }
      }
    }

    List<String> numeroAlarmasDiarias = conteoAlarmas.keys.toList();

    String mes = numeroAlarmasDiarias[0];
    mes = mes.split('/').elementAt(1);

    switch (mes) {
      case "1":
        mes = "Enero";
        break;

      case "2":
        mes = "Febrero";
        break;

      case "3":
        mes = "Marzo";
        break;

      case "4":
        mes = "Abril";
        break;

      case "5":
        mes = "Mayo";
        break;

      case "6":
        mes = "Junio";
        break;

      case "7":
        mes = "Julio";
        break;

      case "8":
        mes = "Agosto";
        break;

      case "9":
        mes = "Septiembre";
        break;

      case "10":
        mes = "Octubre";
        break;

      case "11":
        mes = "Noviembre";
        break;

      case "12":
        mes = "Diciembre";
        break;
      default:
        mes = "No disponible";
    }

    double valorMaximoBarra = conteoAlarmas.isNotEmpty
        ? conteoAlarmas.values.reduce(max).toDouble()
        : 10.0;

    double anchoPantalla = MediaQuery.of(context).size.width - 32;

    int totalBarras = conteoAlarmas.length;
    double anchoBarraDinamico = totalBarras > 0
        ? (anchoPantalla / totalBarras) * 0.5
        : 30.0;

    if (anchoBarraDinamico > 40.0) anchoBarraDinamico = 40.0;
    if (anchoBarraDinamico < 4.0) anchoBarraDinamico = 4.0;

    double alturaPantalla = MediaQuery.of(context).size.height;
    double alturaGrafico = alturaPantalla * 0.65;

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8),
            child: Text(
              "Mes: $mes",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                                  (index + 1).toString(),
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
                    barGroups: generarBarras(conteoAlarmas, anchoBarraDinamico),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(8),
            child: TextButton.icon(
              onPressed: () {
                _compartirGrafico();
              },
              label: Text("Descargar Gráfico"),
              icon: Icon(Icons.download),
            ),
          ),
        ],
      ),
    );
  }

  List<BarChartGroupData> generarBarras(
    Map<String, int> conteoDescripciones,
    double anchoBarraDinamico,
  ) {
    List<BarChartGroupData> listaBarras = [];
    int index = 0;

    for (int cantidad in conteoDescripciones.values) {
      listaBarras.add(
        BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: cantidad.toDouble(),
              width: anchoBarraDinamico,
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
