import 'package:app_movil_tfg_v1/model/alarma_modelo.dart';
import 'package:app_movil_tfg_v1/widgets/formulario_crear_alarmas.dart';
import 'package:app_movil_tfg_v1/widgets/formulario_archivos.dart';
<<<<<<< HEAD
import 'package:flutter/material.dart';

class CrearArchivoScreen extends StatefulWidget {
  final String usuario;
  const new({super.key, required this.usuario});
=======
import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CrearArchivoScreen extends StatefulWidget {
  const new({super.key});
>>>>>>> 988a545 (Solo faltan graficos)

  @override
  State<CrearArchivoScreen> createState() => _CrearArchivoScreenState();
}

class _CrearArchivoScreenState extends State<CrearArchivoScreen> {
<<<<<<< HEAD
=======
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

>>>>>>> 988a545 (Solo faltan graficos)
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
<<<<<<< HEAD
      appBar: AppBar(
        //elevation: 2,
        //backgroundColor: const Color.fromARGB(255, 247, 168, 168),
        title: const Text("Crear Archivo"),
        centerTitle: true,
      ),
=======
      appBar: AppBar(title: const Text("Crear Archivo"), centerTitle: true),
>>>>>>> 988a545 (Solo faltan graficos)
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Row(
                  children: [
<<<<<<< HEAD
                    const Text("Nombre del archivo:"),
=======
                    const Text(
                      "Nombre del archivo:",
                      style: TextStyle(fontWeight: .bold),
                    ),
>>>>>>> 988a545 (Solo faltan graficos)
                    const SizedBox(width: 12.0),
                    Expanded(
                      child: Text(
                        nombreArchivo,
<<<<<<< HEAD
                        style: const TextStyle(fontWeight: FontWeight.bold),
=======
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
>>>>>>> 988a545 (Solo faltan graficos)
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
<<<<<<< HEAD

                        if (resultado != null) {
                          String fechaFormateada =
                              "${resultado.fecha.day.toString().padLeft(2, '0')}/${resultado.fecha.month.toString().padLeft(2, '0')}/${resultado.fecha.year}";

                          AlarmaModelo alarmaNueva = AlarmaModelo(
                            fecha: fechaFormateada,
                            hora: resultado.hora, 
=======
                        if (!mounted) return;
                        if (resultado != null) {
                          String fechaFormateada =
                              "${resultado.fecha.day}/"
                              "${resultado.fecha.month}/"
                              "${resultado.fecha.year}";
                          AlarmaModelo alarmaNueva = AlarmaModelo(
                            fecha: fechaFormateada,
                            horaD: resultado.hora,
>>>>>>> 988a545 (Solo faltan graficos)
                            tipo: resultado.tipo,
                            descripcion: resultado.descripcion,
                          );

                          setState(() {
                            _alarmasNuevas.add(alarmaNueva);
                          });
                        }
                      },
                      label: const Text("Añadir Alarmas"),
<<<<<<< HEAD
                      //style: TextButton.styleFrom(
                        //backgroundColor: const Color.fromARGB(255, 183, 148, 250),
                        //foregroundColor: Colors.black,
                      //),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

=======
                    ),
                  ],
                ),
                const SizedBox(height: 10),
>>>>>>> 988a545 (Solo faltan graficos)
                Expanded(
                  child: _alarmasNuevas.isEmpty
                      ? const Center(
                          child: Text(
                            "No hay alertas. ¡Pulsa el botón para añadir una!",
<<<<<<< HEAD
                            style: TextStyle(color: Colors.grey, fontSize: 16),
=======
                            style: TextStyle(fontSize: 16),
>>>>>>> 988a545 (Solo faltan graficos)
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
<<<<<<< HEAD

                            return Card(
                              color: alarma.colorTarjeta, 
=======
                            return Card(
                              color: alarma.colorTarjeta,
>>>>>>> 988a545 (Solo faltan graficos)
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                  vertical: 8.0,
                                ),
                                child: Column(
                                  children: [
                                    Row(
<<<<<<< HEAD
                                      children: [
                                        const Icon(Icons.calendar_month),
                                        const SizedBox(width: 4),
                                        Text(alarma.fecha), 
                                        const SizedBox(width: 12),
                                        const Icon(Icons.timer_outlined),
                                        const SizedBox(width: 4),
                                        Text(alarma.horaTotal), 
                                        const SizedBox(width: 12),
                                        const Icon(Icons.category_outlined),
                                        const SizedBox(width: 4),
                                        Text(alarma.tipo),
                                        const SizedBox(width: 12),
=======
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
>>>>>>> 988a545 (Solo faltan graficos)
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
<<<<<<< HEAD
                                      children: [
                                        const Icon(Icons.description_outlined),
                                        const SizedBox(width: 4),
=======
                                      spacing: 4,
                                      children: [
                                        const Icon(
                                          Icons.description_outlined,
                                          color: Colors.black,
                                        ),
>>>>>>> 988a545 (Solo faltan graficos)
                                        Expanded(
                                          child: Text(
                                            alarma.descripcion,
                                            softWrap: true,
<<<<<<< HEAD
=======
                                            style: TextStyle(
                                              fontWeight: .bold,
                                              color: Colors.black,
                                            ),
>>>>>>> 988a545 (Solo faltan graficos)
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
<<<<<<< HEAD
                  onPressed: () {
                    // Guardar en firebase usando la lista organizada '_alarmasNuevas'
=======
                  onPressed: () async {
                    await guardarAlarma(
                      listaAlarmas: _alarmasNuevas,
                      nombreArchivo: nombreArchivo,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Colors.green,
                        content: Text('Archivo creado'),
                      ),
                    );
>>>>>>> 988a545 (Solo faltan graficos)
                  },
                  label: const Text("Guardar"),
                  icon: const Icon(Icons.save),
                  style: TextButton.styleFrom(
<<<<<<< HEAD
                    //backgroundColor: const Color.fromARGB(255, 183, 148, 250),
                    //foregroundColor: Colors.black,
=======
>>>>>>> 988a545 (Solo faltan graficos)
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
