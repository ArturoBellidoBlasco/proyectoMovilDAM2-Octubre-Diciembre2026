import 'package:app_movil_tfg_v1/model/alarma_modelo.dart';
import 'package:app_movil_tfg_v1/widgets/formulario_crear_alarmas.dart';
import 'package:app_movil_tfg_v1/widgets/formulario_editar_alarmas.dart';
<<<<<<< HEAD
import 'package:flutter/material.dart';
=======
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
>>>>>>> 988a545 (Solo faltan graficos)

class AlarmasScreen extends StatefulWidget {
  const AlarmasScreen({super.key});

  @override
  State<AlarmasScreen> createState() => _AlarmasScreenState();
}

class _AlarmasScreenState extends State<AlarmasScreen> {
<<<<<<< HEAD
  final List<AlarmaModelo> listaAlarmas = List.generate(
    100,
    (index) => AlarmaModelo(
      fecha: "01/01/2000",
      hora: Duration.zero,
      tipo: "Entrada",
      descripcion:
          "Alarma número ${index + 1}: There is no one who loves pain itself, who seeks after it and wants to have it, simply because it is pain",
    ),
  );

  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nombreArchivo = ModalRoute.of(context)!.settings.arguments as String;
    //TODO: Conectar con firebase y traer las alarmas del fichero seleccionado
    return Scaffold(
      appBar: AppBar(title: Text("Archivo $nombreArchivo"), centerTitle: true),
      floatingActionButton: FloatingActionButton.small(
        onPressed: () async {
          final resultado = await PanelFormularioCrearAlarmas.mostrar(context);

          if (resultado != null) {
            String fechaFormateada =
                "${resultado.fecha.day.toString().padLeft(2, '0')}/${resultado.fecha.month.toString().padLeft(2, '0')}/${resultado.fecha.year}";

            AlarmaModelo alarmaNueva = AlarmaModelo(
              fecha: fechaFormateada,
              hora: resultado.hora,
              tipo: resultado.tipo,
              descripcion: resultado.descripcion,
            );

            setState(() {
              listaAlarmas.add(alarmaNueva);
            });
=======
  // CONTROLADOR DEL BUSCADOR
  final TextEditingController buscadorController = TextEditingController();

  // TEXTO INTRODUCIDO EN EL BUSCADOR
  String filtro = '';

  // FILTRO POR TIPO DE ALARMA
  String filtroTipo = 'todos';

  // ORDENACIÓN POR HORA
  String orden = 'horaAsc';

  @override
  void dispose() {
    buscadorController.dispose();
    super.dispose();
  }

  // Obtener las alarmas del archivo seleccionado
  Stream<QuerySnapshot<Map<String, dynamic>>> obtenerAlarmas(
    String nombreArchivo,
  ) {
    return FirebaseFirestore.instance
        .collection('ACTLOG')
        .doc(nombreArchivo)
        .collection('Filas')
        .snapshots();
  }

  // Convertir un documento de Firestore en un AlarmaModelo
  AlarmaModelo convertirAlarma(Map<String, dynamic> datos) {
    final String horaTexto = datos['Hora']?.toString() ?? '00:00';

    final partesHora = horaTexto.split(':');

    final hora = Duration(
      hours: int.tryParse(partesHora[0]) ?? 0,
      minutes: partesHora.length > 1 ? int.tryParse(partesHora[1]) ?? 0 : 0,
    );

    return AlarmaModelo(
      fecha: datos['Fecha']?.toString() ?? '',
      horaD: hora,
      tipo: datos['Tipo']?.toString() ?? '',
      descripcion:
          datos['Descripción']?.toString() ??
          datos['Descripcion']?.toString() ??
          '',
    );
  }

  @override
  Widget build(BuildContext context) {
    // Comprobar si el usuario es anónimo
    final bool esAnonimo =
        FirebaseAuth.instance.currentUser?.isAnonymous ?? false;

    // Nombre del documento padre (archivo seleccionado)
    final nombreArchivo = ModalRoute.of(context)!.settings.arguments as String;

    return Scaffold(
      appBar: AppBar(title: Text("Archivo $nombreArchivo"), centerTitle: true),

      // BOTÓN PARA AÑADIR ALARMAS
      floatingActionButton: esAnonimo
      ? null : FloatingActionButton.small(
        
        onPressed: () async {
          final resultado = await PanelFormularioCrearAlarmas.mostrar(context);

          if (resultado == null || !mounted) return;

          final fechaFormateada =
              "${resultado.fecha.day.toString().padLeft(2, '0')}/"
              "${resultado.fecha.month.toString().padLeft(2, '0')}/"
              "${resultado.fecha.year}";

          try {
            await FirebaseFirestore.instance
                .collection('ACTLOG')
                .doc(nombreArchivo)
                .collection('Filas')
                .add({
                  'Fecha': fechaFormateada,
                  'Hora': resultado.hora.toString(),
                  'Tipo': resultado.tipo,
                  'Descripción': resultado.descripcion,
                });

            if (!mounted) return;

            // ignore: use_build_context_synchronously
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Alarma añadida correctamente')),
            );
          } catch (e) {
            debugPrint('ERROR AÑADIENDO ALARMA: $e');

            if (!mounted) return;

            // ignore: use_build_context_synchronously
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Error al añadir la alarma')),
            );
>>>>>>> 988a545 (Solo faltan graficos)
          }
        },
        child: const Icon(Icons.add),
      ),
<<<<<<< HEAD
=======

>>>>>>> 988a545 (Solo faltan graficos)
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
<<<<<<< HEAD
=======
              // BUSCADOR Y FILTROS
>>>>>>> 988a545 (Solo faltan graficos)
              Padding(
                padding: const EdgeInsets.only(top: 8.0, bottom: 20.0),
                child: Row(
                  children: [
<<<<<<< HEAD
                    SearchBar(
                      onSubmitted: (value) {
                        //TODO: buscar en la lista de alarmas
                      },
                      hintText: "Buscar alarma",
                      leading: const Icon(Icons.search),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * 0.85,
                        minHeight: 50,
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.filter_list),
                      onSelected: (String value) {
                        //TODO: filtrar/ordenar la lista de alarmas
=======
                    // BUSCADOR
                    Expanded(
                      child: SearchBar(
                        controller: buscadorController,
                        onChanged: (value) {
                          setState(() {
                            filtro = value.toLowerCase().trim();
                          });
                        },
                        hintText: "Buscar alarma",
                        leading: const Icon(Icons.search),
                        constraints: const BoxConstraints(minHeight: 50),
                      ),
                    ),

                    const SizedBox(width: 8),

                    // MENÚ DE FILTROS Y ORDENACIÓN
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.filter_list),

                      onSelected: (String value) {
                        setState(() {
                          switch (value) {
                            // ORDENACIÓN POR HORA
                            case 'horaAsc':
                            case 'horaDes':
                              orden = value;
                              break;

                            // FILTROS POR TIPO
                            case 'tipoIn':
                              filtroTipo = 'entrada';
                              break;

                            case 'tipoOut':
                              filtroTipo = 'salida';
                              break;

                            case 'tipoRev':
                              filtroTipo = 'revisado';
                              break;

                            case 'todos':
                              filtroTipo = 'todos';
                              orden = 'horaAsc';
                              break;
                          }
                        });
>>>>>>> 988a545 (Solo faltan graficos)
                      },
                      itemBuilder: (BuildContext context) =>
                          <PopupMenuEntry<String>>[
                            const PopupMenuItem<String>(
                              value: 'horaAsc',
                              child: Row(
                                children: [
                                  Icon(Icons.timer_outlined),
                                  Icon(Icons.arrow_drop_up),
<<<<<<< HEAD
                                  Text('Ascendente'),
                                ],
                              ),
                            ),
=======
                                  Text('Hora Ascendente'),
                                ],
                              ),
                            ),

>>>>>>> 988a545 (Solo faltan graficos)
                            const PopupMenuItem<String>(
                              value: 'horaDes',
                              child: Row(
                                children: [
                                  Icon(Icons.timer_outlined),
                                  Icon(Icons.arrow_drop_down),
<<<<<<< HEAD
                                  Text('Descendente'),
                                ],
                              ),
                            ),
=======
                                  Text('Hora Descendente'),
                                ],
                              ),
                            ),

                            const PopupMenuDivider(),

>>>>>>> 988a545 (Solo faltan graficos)
                            const PopupMenuItem<String>(
                              value: 'tipoIn',
                              child: Row(
                                spacing: 4,
                                children: [
                                  Icon(Icons.category_outlined),
                                  Text('Tipo: Entrada'),
                                ],
                              ),
                            ),
<<<<<<< HEAD
=======

>>>>>>> 988a545 (Solo faltan graficos)
                            const PopupMenuItem<String>(
                              value: 'tipoOut',
                              child: Row(
                                spacing: 4,
                                children: [
                                  Icon(Icons.category_outlined),
                                  Text('Tipo: Salida'),
                                ],
                              ),
                            ),
<<<<<<< HEAD
=======

>>>>>>> 988a545 (Solo faltan graficos)
                            const PopupMenuItem<String>(
                              value: 'tipoRev',
                              child: Row(
                                spacing: 4,
                                children: [
                                  Icon(Icons.category_outlined),
                                  Text('Tipo: Revisado'),
                                ],
                              ),
                            ),
<<<<<<< HEAD
=======

                            const PopupMenuDivider(),

                            const PopupMenuItem<String>(
                              value: 'todos',
                              child: Row(
                                spacing: 4,
                                children: [
                                  Icon(Icons.filter_alt_off),
                                  Text('Limpiar filtros'),
                                ],
                              ),
                            ),
>>>>>>> 988a545 (Solo faltan graficos)
                          ],
                    ),
                  ],
                ),
              ),
<<<<<<< HEAD
              Expanded(
                child: ListView.separated(
                  itemCount: listaAlarmas.length,
                  separatorBuilder: (context, index) {
                    return Divider(
                      color: Colors.grey.shade400,
                      thickness: 1,
                      indent: 16,
                      endIndent: 16,
                    );
                  },
                  itemBuilder: (BuildContext context, int index) {
                    final alarmaActual = listaAlarmas[index];
                    return Card(
                      color: alarmaActual.colorTarjeta,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 8.0,
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () async {
                                    final resultado =
                                        await PanelFormularioEditarAlarmas.mostrar(
                                          context,
                                          alarmaActual.hora.toString(),
                                          alarmaActual.tipo,
                                          alarmaActual.descripcion,
                                        );
                                    if (resultado != null) {
                                      setState(() {
                                        alarmaActual.hora = resultado.hora;
                                        alarmaActual.tipo = resultado.tipo;
                                        alarmaActual.descripcion =
                                            resultado.descripcion;
                                      });
                                    }
                                  },
                                  icon: const Icon(Icons.edit),
                                ),
                                const Icon(Icons.calendar_month),
                                const SizedBox(width: 4),
                                Text(alarmaActual.fecha),
                                const SizedBox(width: 12),
                                const Icon(Icons.timer_outlined),
                                const SizedBox(width: 4),
                                Text(alarmaActual.horaTotal),
                                const SizedBox(width: 12),
                                const Icon(Icons.category_outlined),
                                const SizedBox(width: 4),
                                Text(alarmaActual.tipo),
                                const SizedBox(width: 12),
                              ],
                            ),
                            Row(
                              children: [
                                const Icon(Icons.description_outlined),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    alarmaActual.descripcion,
                                    softWrap: true,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
=======

              // LISTA DE ALARMAS
              Expanded(
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: obtenerAlarmas(nombreArchivo),

                  builder: (context, snapshot) {
                    // CARGANDO
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    // ERROR
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Error al cargar las alarmas: ${snapshot.error}',
                        ),
                      );
                    }

                    // SIN DATOS
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(
                        child: Text('Este archivo no contiene alarmas'),
                      );
                    }

                    // RECUPERAR DOCUMENTOS DE FIRESTORE
                    final documentos = snapshot.data!.docs;

                    // APLICAR BÚSQUEDA Y FILTROS
                    final alarmasFiltradas = documentos.where((documento) {
                      final alarma = convertirAlarma(documento.data());

                      // UNIR LOS CAMPOS PARA BUSCAR EN TODOS ELLOS
                      final textoBusqueda = [
                        alarma.fecha,
                        alarma.hora,
                        alarma.tipo,
                        alarma.descripcion,
                      ].join(' ').toLowerCase();

                      // COMPROBAR TEXTO DEL BUSCADOR
                      final coincideBusqueda = textoBusqueda.contains(filtro);

                      // COMPROBAR TIPO DE ALARMA
                      final coincideTipo =
                          filtroTipo == 'todos' ||
                          alarma.tipo.trim().toLowerCase() == filtroTipo;

                      return coincideBusqueda && coincideTipo;
                    }).toList();

                    // ORDENAR LAS ALARMAS POR HORA
                    alarmasFiltradas.sort((a, b) {
                      final alarmaA = convertirAlarma(a.data());
                      final alarmaB = convertirAlarma(b.data());

                      if (orden == 'horaAsc') {
                        return alarmaA.horaD.compareTo(alarmaB.horaD);
                      } else {
                        return alarmaB.horaD.compareTo(alarmaA.horaD);
                      }
                    });

                    // NO HAY RESULTADOS CON LOS FILTROS ACTUALES
                    if (alarmasFiltradas.isEmpty) {
                      return const Center(
                        child: Text('No se encontraron alarmas'),
                      );
                    }

                    return ListView.separated(
                      itemCount: alarmasFiltradas.length,

                      separatorBuilder: (context, index) {
                        return Divider(
                          color: Colors.grey.shade400,
                          thickness: 1,
                          indent: 16,
                          endIndent: 16,
                        );
                      },

                      itemBuilder: (BuildContext context, int index) {
                        // DOCUMENTO DE LA ALARMA ACTUAL
                        final documento = alarmasFiltradas[index];

                        // ID DEL DOCUMENTO DE ESTA ALARMA
                        final idAlarma = documento.id;

                        // DATOS DE LA ALARMA
                        final alarmaActual = convertirAlarma(documento.data());

                        return Card(
                          color: alarmaActual.colorTarjeta,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                              vertical: 8.0,
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    // BOTÓN EDITAR
                                    if (esAnonimo)
                                      IconButton(
                                        onPressed: () async {
                                          final resultado =
                                              await PanelFormularioEditarAlarmas.mostrar(
                                                context,
                                                alarmaActual.hora,
                                                alarmaActual.tipo,
                                                alarmaActual.descripcion,
                                              );

                                          if (resultado == null || !mounted) {
                                            return;
                                          }

                                          try {
                                            // ACTUALIZAR ALARMA EN FIRESTORE
                                            await FirebaseFirestore.instance
                                                .collection('ACTLOG')
                                                .doc(nombreArchivo)
                                                .collection('Filas')
                                                .doc(idAlarma)
                                                .update({
                                                  'Hora': resultado.hora
                                                      .toString(),
                                                  'Tipo': resultado.tipo,
                                                  'Descripción':
                                                      resultado.descripcion,
                                                });

                                            if (!mounted) return;

                                            // ignore: use_build_context_synchronously
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'Alarma actualizada correctamente',
                                                    ),
                                                  ),
                                                );
                                          } catch (e) {
                                            debugPrint(
                                              'ERROR EDITANDO ALARMA: $e',
                                            );

                                            if (!mounted) return;

                                            ScaffoldMessenger.of(
                                              // ignore: use_build_context_synchronously
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Error al editar la alarma',
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                        icon: const Icon(Icons.edit),
                                      ),

                                    const Icon(Icons.calendar_month),
                                    const SizedBox(width: 4),

                                    Text(
                                      alarmaActual.fecha,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(width: 12),
                                    const Icon(Icons.timer_outlined),
                                    const SizedBox(width: 4),

                                    Text(
                                      alarmaActual.hora,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(width: 12),
                                    const Icon(Icons.category_outlined),
                                    const SizedBox(width: 4),

                                    Text(
                                      alarmaActual.tipo,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),

                                // DESCRIPCIÓN
                                Row(
                                  children: [
                                    const Icon(Icons.description_outlined),
                                    const SizedBox(width: 4),

                                    Expanded(
                                      child: Text(
                                        alarmaActual.descripcion,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                        softWrap: true,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
>>>>>>> 988a545 (Solo faltan graficos)
                    );
                  },
                ),
              ),
<<<<<<< HEAD
              //const SizedBox(height: 12),
=======
>>>>>>> 988a545 (Solo faltan graficos)
            ],
          ),
        ),
      ),
    );
  }
}
