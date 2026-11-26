<<<<<<< HEAD
import 'package:flutter/material.dart';

class ListaArchivosScreen extends StatefulWidget {
  final String usuario;
  const new({super.key, required this.usuario});
=======
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

class ListaArchivosScreen extends StatefulWidget {
  const ListaArchivosScreen({super.key});
>>>>>>> 988a545 (Solo faltan graficos)

  @override
  State<ListaArchivosScreen> createState() => _ListaArchivosScreenState();
}

class _ListaArchivosScreenState extends State<ListaArchivosScreen> {
<<<<<<< HEAD
  //TODO: TRAER FICHEROS DEL FIREBASE
  int numArchivos = 100;
  String nombreArchivo = "Archivoooo";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        //elevation: 2,
        //backgroundColor: const Color.fromARGB(255, 247, 168, 168),
        title: Text("Lista de archivos"),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.max,
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: SearchBar(
                onSubmitted: (value) {
                  //TODO: BUSCAR EN LA LISTA
                },
                hintText: "Buscar archivo",
                leading: Icon(Icons.search),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10.0,
                  mainAxisSpacing: 10.0,
                  childAspectRatio: 4.0,
                ),
                itemCount: numArchivos,
                itemBuilder: (BuildContext context, int index) {
                  return Expanded(
                    child: GestureDetector(
=======
  final TextEditingController buscadorController = TextEditingController();

  String filtro = '';

  // true = más reciente primero
  // false = más antiguo primero
  bool ordenFechaReciente = true;

  late Future<List<String>> archivosFuture;

  @override
  void initState() {
    super.initState();
    archivosFuture = obtenerArchivos();
  }

  Future<List<String>> obtenerArchivos() async {
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('ACTLOG')
        .get();

    return snapshot.docs.map((doc) => doc.id).toList();
  }

  // Convertir el nombre del archivo en una fecha
  DateTime obtenerFecha(String nombreArchivo) {
    final anio = int.parse(nombreArchivo.substring(0, 4));
    final mes = int.parse(nombreArchivo.substring(4, 6));
    final dia = int.parse(nombreArchivo.substring(6, 8));

    return DateTime(anio, mes, dia);
  }

  // Actualizar la lista
  void actualizarLista() {
    setState(() {
      archivosFuture = obtenerArchivos();
    });
  }

  @override
  void dispose() {
    buscadorController.dispose();
    super.dispose();
  }

  Future<void> confirmarEliminacion(BuildContext context, String id) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Eliminar archivo'),
          content: const Text(
            '¿Estás seguro de que quieres eliminar este archivo? '
            'Esta acción no se puede deshacer. '
            'Se eliminarán todas las alarmas que contenga el archivo.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Aceptar'),
            ),
          ],
        );
      },
    );

    if (confirmar == true) {
      await FirebaseFirestore.instance.collection('ACTLOG').doc(id).delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = FirebaseAuth.instance.currentUser;

    final esUsuarioRegistrado = usuario != null && !usuario.isAnonymous;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Lista de archivos"),
        centerTitle: true,
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // BUSCADOR Y ORDENACIÓN
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: SearchBar(
                    controller: buscadorController,
                    onChanged: (value) {
                      setState(() {
                        filtro = value.toLowerCase();
                      });
                    },
                    hintText: "Buscar archivo",
                    leading: const Icon(Icons.search),
                    constraints: const BoxConstraints(minHeight: 50),
                  ),
                ),

                // MENÚ DE ORDENACIÓN
                PopupMenuButton<String>(
                  icon: const Icon(Icons.filter_list),
                  tooltip: 'Ordenar por fecha',
                  onSelected: (String value) {
                    setState(() {
                      ordenFechaReciente = value == 'fechaReciente';
                    });
                  },
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                        const PopupMenuItem<String>(
                          value: 'fechaReciente',
                          child: Row(
                            children: [
                              Icon(Icons.calendar_month),
                              Icon(Icons.arrow_drop_up),
                              SizedBox(width: 5),
                              Text('Más reciente'),
                            ],
                          ),
                        ),
                        const PopupMenuItem<String>(
                          value: 'fechaAntigua',
                          child: Row(
                            children: [
                              Icon(Icons.calendar_month),
                              Icon(Icons.arrow_drop_down),
                              SizedBox(width: 5),
                              Text('Más antigua'),
                            ],
                          ),
                        ),
                      ],
                ),
              ],
            ),
          ),

          // LISTA DE ARCHIVOS
          Expanded(
            child: FutureBuilder<List<String>>(
              future: archivosFuture,
              builder: (context, snapshot) {
                // Cargando datos
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Error al consultar Firestore
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error al cargar los archivos:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                // Lista vacía
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text("No hay archivos disponibles"),
                  );
                }

                // FILTRAR ARCHIVOS
                final archivos = snapshot.data!
                    .where((nombre) => nombre.toLowerCase().contains(filtro))
                    .toList();

                // ORDENAR POR FECHA
                archivos.sort((a, b) {
                  final fechaA = obtenerFecha(a);
                  final fechaB = obtenerFecha(b);

                  return ordenFechaReciente
                      ? fechaB.compareTo(fechaA)
                      : fechaA.compareTo(fechaB);
                });

                // Ningún resultado de búsqueda
                if (archivos.isEmpty) {
                  return const Center(
                    child: Text("No se encontraron archivos"),
                  );
                }

                // GRID DE ARCHIVOS
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10.0,
                    mainAxisSpacing: 10.0,
                    childAspectRatio: 4.0,
                  ),

                  itemCount: archivos.length,

                  itemBuilder: (BuildContext context, int index) {
                    final nombreArchivo = archivos[index];

                    return GestureDetector(
>>>>>>> 988a545 (Solo faltan graficos)
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          'alarmas',
                          arguments: nombreArchivo,
                        );
                      },
<<<<<<< HEAD
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 26.0),
                          child: Row(
                            spacing: 4,
                            children: [
                              Icon(Icons.file_present_outlined),
                              Text(
                                "$nombreArchivo $index",
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (widget.usuario != "Invitado" && widget.usuario != "Normal")//TODO: El usuario será una cosa y los permisos otra
                                (IconButton(
                                  onPressed: () {
                                    //TODO: Eliminar objeto de la lista
                                  },
                                  icon: Icon(Icons.delete, color: Colors.red),
                                )),
=======

                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: Row(
                            children: [
                              const Icon(Icons.file_present_outlined),
                              const SizedBox(width: 8),

                              Expanded(
                                child: Text(
                                  nombreArchivo,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              // BOTÓN ELIMINAR
                              // BOTÓN ELIMINAR
                              if (esUsuarioRegistrado)
                                IconButton(
                                  onPressed: () async {
                                    await confirmarEliminacion(
                                      context,
                                      nombreArchivo,
                                    );

                                    if (!mounted) return;

                                    actualizarLista();
                                  },
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                ),
>>>>>>> 988a545 (Solo faltan graficos)
                            ],
                          ),
                        ),
                      ),
<<<<<<< HEAD
                    ),
                  );
                },
              ),
            ),
          ],
        ),
=======
                    );
                  },
                );
              },
            ),
          ),
        ],
>>>>>>> 988a545 (Solo faltan graficos)
      ),
    );
  }
}
