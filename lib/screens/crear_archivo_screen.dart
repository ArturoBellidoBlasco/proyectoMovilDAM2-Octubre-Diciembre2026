import 'package:app_movil_tfg_v1/model/alarma_modelo.dart';
import 'package:app_movil_tfg_v1/widgets/formulario_crear_alarmas.dart';
import 'package:app_movil_tfg_v1/widgets/formulario_archivos.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CrearArchivoScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<CrearArchivoScreen> createState() => _CrearArchivoScreenState();
}

class _CrearArchivoScreenState extends State<CrearArchivoScreen> {
  Future<void> guardarAlarma({
    required List<AlarmaModelo> listaAlarmas,
    required String nombreArchivo,
  }) async {
    try {
      final db = FirebaseFirestore.instance;

      final archivoRef = db.collection('ACTLOG').doc(nombreArchivo);

      final batch = db.batch();

      batch.set(archivoRef, {
        'nombre': nombreArchivo,
        'fechaCreacion': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      for (var alarmaModelo in listaAlarmas) {
        final alarmaRef = archivoRef.collection('Filas').doc();

        batch.set(alarmaRef, {
          'Descripción': alarmaModelo.descripcion,
          'Fecha': alarmaModelo.fecha,
          'Hora': alarmaModelo.hora,
          'Tipo': alarmaModelo.tipo,
        });
      }

      await batch.commit();

      debugPrint('ARCHIVO GUARDADO CORRECTAMENTE');
    } catch (e) {
      debugPrint('ERROR GUARDANDO ALARMAS: $e');
      rethrow;
    }
  }
  late String nombreArchivo;

  final List<AlarmaModelo> _alarmasNuevas = [];

  @override
  void initState() {
    super.initState();
    nombreArchivo = nombreNuevoArchivo();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Crear Archivo"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text(
                      "Nombre del archivo:",
                      style: TextStyle(fontWeight: .bold),
                    ),
                    const SizedBox(width: 12.0),
                    Expanded(
                      child: Text(
                        nombreArchivo,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: () async {
                        final resultado = await PanelFormularioArchivo.mostrar(
                          context,
                        );
                        if (resultado?.nombre != null &&
                            resultado!.nombre.trim().isNotEmpty) {
                          setState(() {
                            nombreArchivo = resultado.nombre;
                          });
                        }
                      },
                      icon: const Icon(Icons.edit),
                      iconSize: 22,
                    ),
                  ],
                ),

                Row(
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.add_alarm),
                      onPressed: () async {
                        final resultado =
                            await PanelFormularioCrearAlarmas.mostrar(context);
                        if (!mounted) return;
                        if (resultado != null) {
                          String fechaFormateada =
                              "${resultado.fecha.day}/"
                              "${resultado.fecha.month}/"
                              "${resultado.fecha.year}";
                          AlarmaModelo alarmaNueva = AlarmaModelo(
                            fecha: fechaFormateada,
                            horaD: resultado.hora,
                            tipo: resultado.tipo,
                            descripcion: resultado.descripcion,
                          );

                          setState(() {
                            _alarmasNuevas.add(alarmaNueva);
                          });
                        }
                      },
                      label: const Text("Añadir Alarmas"),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: _alarmasNuevas.isEmpty
                      ? const Center(
                          child: Text(
                            "No hay alertas. ¡Pulsa el botón para añadir una!",
                            style: TextStyle(fontSize: 16),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _alarmasNuevas.length,
                          separatorBuilder: (context, index) {
                            return Divider(
                              color: Colors.grey.shade400,
                              thickness: 1,
                              indent: 16,
                              endIndent: 16,
                            );
                          },
                          itemBuilder: (context, index) {
                            final alarma = _alarmasNuevas[index];
                            return Card(
                              color: alarma.colorTarjeta,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                  vertical: 8.0,
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      spacing: 4,
                                      children: [
                                        const Icon(
                                          Icons.calendar_month,
                                          color: Colors.black,
                                        ),
                                        Text(
                                          alarma.fecha,
                                          style: TextStyle(
                                            fontWeight: .bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                        const Icon(
                                          Icons.timer_outlined,
                                          color: Colors.black,
                                        ),
                                        Text(
                                          alarma.hora,
                                          style: TextStyle(
                                            fontWeight: .bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                        const Icon(
                                          Icons.category_outlined,
                                          color: Colors.black,
                                        ),
                                        Text(
                                          alarma.tipo,
                                          style: TextStyle(
                                            fontWeight: .bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () {
                                            setState(() {
                                              _alarmasNuevas.removeAt(index);
                                            });
                                          },
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      spacing: 4,
                                      children: [
                                        const Icon(
                                          Icons.description_outlined,
                                          color: Colors.black,
                                        ),
                                        Expanded(
                                          child: Text(
                                            alarma.descripcion,
                                            softWrap: true,
                                            style: TextStyle(
                                              fontWeight: .bold,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () async {
                    await guardarAlarma(
                      listaAlarmas: _alarmasNuevas,
                      nombreArchivo: nombreArchivo,
                    );
                    // ignore: use_build_context_synchronously
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Colors.green,
                        content: Text('Archivo creado'),
                      ),
                    );
                  },
                  label: const Text("Guardar"),
                  icon: const Icon(Icons.save),
                  style: TextButton.styleFrom(
                    fixedSize: const Size(200, 50),
                    textStyle: const TextStyle(fontSize: 18),
                    iconSize: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String nombreNuevoArchivo() {
    String anyo = DateTime.now().year.toString();
    String mes = DateTime.now().month.toString().padLeft(2, '0');
    String dia = DateTime.now().day.toString().padLeft(2, '0');
    return "$anyo$mes${dia}AL";
  }
}
