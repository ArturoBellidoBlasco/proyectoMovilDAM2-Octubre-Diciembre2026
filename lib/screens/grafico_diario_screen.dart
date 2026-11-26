import 'dart:math';
import 'dart:typed_data';

import 'package:app_movil_tfg_v1/model/alarma_modelo.dart';
<<<<<<< HEAD
import 'package:flutter/material.dart';
=======
import 'package:material_ui/material_ui.dart';
>>>>>>> 988a545 (Solo faltan graficos)
import 'dart:ui' as ui;

import 'package:share_plus/share_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

class GraficoDiarioScreen extends StatefulWidget {
  const GraficoDiarioScreen({super.key});

  @override
  State<GraficoDiarioScreen> createState() => _GraficoDiarioScreenState();
}

class _GraficoDiarioScreenState extends State<GraficoDiarioScreen> {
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
    List<AlarmaModelo> alarmasDiarias = List.generate(
      100,
      (index) => AlarmaModelo(
        fecha: "01/01/2000",
<<<<<<< HEAD
        hora: Duration.zero,
=======
        horaD: Duration.zero,
>>>>>>> 988a545 (Solo faltan graficos)
        tipo: "Entrada",
        descripcion: "Alarma número ${random.nextInt(20) + 1}",
      ),
    );

    Map<String, int> conteoDescripciones = {};
    for (var alarma in alarmasDiarias) {
      if (alarma.tipo == "Entrada") {
        conteoDescripciones[alarma.descripcion] =
            (conteoDescripciones[alarma.descripcion] ?? 0) + 1;
      }
    }

    var listaOrdenada = conteoDescripciones.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    int valorMaximo = listaOrdenada.isNotEmpty ? listaOrdenada.first.value : 1;

    return Scaffold(
      floatingActionButton: FloatingActionButton.small(
        onPressed: () async {
          _compartirGrafico();
        },
        child: const Icon(Icons.download),
      ),
      body: SingleChildScrollView(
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
                    "Día: ${alarmasDiarias.first.fecha}",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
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
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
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
                                style: TextStyle(color: Colors.blue.shade700),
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
      ),
    );
  }
}
