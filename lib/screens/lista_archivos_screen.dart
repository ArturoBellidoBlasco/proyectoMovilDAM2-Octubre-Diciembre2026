import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

class ListaArchivosScreen extends StatefulWidget {
  const ListaArchivosScreen({super.key});

  @override
  State<ListaArchivosScreen> createState() => _ListaArchivosScreenState();
}

class _ListaArchivosScreenState extends State<ListaArchivosScreen> {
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

  //Mensaje de confirmar eliminación del archivo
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
          //Barra de busqueda 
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

                //Menú de ordenación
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

          //Lista de archivos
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

                //Lista vacía
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text("No hay archivos disponibles"),
                  );
                }

                //Filtro de archivos por nombre
                final archivos = snapshot.data!
                    .where((nombre) => nombre.toLowerCase().contains(filtro))
                    .toList();

                //Ordenación por fecha
                archivos.sort((a, b) {
                  final fechaA = obtenerFecha(a);
                  final fechaB = obtenerFecha(b);

                  return ordenFechaReciente
                      ? fechaB.compareTo(fechaA)
                      : fechaA.compareTo(fechaB);
                });

                //Ningún resultado de búsqueda
                if (archivos.isEmpty) {
                  return const Center(
                    child: Text("No se encontraron archivos"),
                  );
                }

                //Lista de archivos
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
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          'alarmas',
                          arguments: nombreArchivo,
                        );
                      },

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

                              //Boton de borrar archivo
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
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
