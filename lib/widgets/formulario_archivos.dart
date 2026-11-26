<<<<<<< HEAD
import 'package:flutter/material.dart';
=======
import 'package:material_ui/material_ui.dart';
>>>>>>> 988a545 (Solo faltan graficos)

class FormularioArchivoResultado {
  final String nombre;

  FormularioArchivoResultado({
    required this.nombre,
  });
}

<<<<<<< HEAD
class PanelFormularioArchivo {
  static Future<FormularioArchivoResultado?> mostrar(
    BuildContext context,
  ) async {
    
    final TextEditingController nombreController = TextEditingController();

    final FormularioArchivoResultado? resultado =
        await showDialog<FormularioArchivoResultado>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return StatefulBuilder(
              builder: (context, setDialogState) {
                return AlertDialog(
                  title: Text(
                    'Cambiar Nombre del Archivo',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  content: SizedBox(
                    width: MediaQuery.sizeOf(context).width * 0.9,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Nombre:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          TextField(
                            controller: nombreController,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                    FilledButton(
                      onPressed: () {
                        if (nombreController.text.trim().isNotEmpty) {
                          Navigator.of(context).pop(
                            FormularioArchivoResultado(
                              nombre: nombreController.text.trim(),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Por favor, introduce un nombre de archivo',
                              ),
                            ),
                          );
                        }
                      },
                      child: const Text('Guardar'),
                    ),
                  ],
                );
              },
            );
          },
        );

    nombreController.dispose();
    return resultado;
=======

class PanelFormularioArchivo {
  static Future<FormularioArchivoResultado?> mostrar(
    BuildContext context,
  ) {
    return showDialog<FormularioArchivoResultado>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _FormularioArchivoDialog(),
    );
  }
}

class _FormularioArchivoDialog extends StatefulWidget {
  const _FormularioArchivoDialog();

  @override
  State<_FormularioArchivoDialog> createState() =>
      _FormularioArchivoDialogState();
}

class _FormularioArchivoDialogState
    extends State<_FormularioArchivoDialog> {

  late final TextEditingController nombreController;

  @override
  void initState() {
    super.initState();
    nombreController = TextEditingController();
  }

  @override
  void dispose() {
    nombreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Cambiar Nombre del Archivo',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: MediaQuery.sizeOf(context).width * 0.9,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nombre:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              TextField(
                controller: nombreController,
                maxLines: 2,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            final nombre = nombreController.text.trim();

            if (nombre.isNotEmpty) {
              Navigator.of(context).pop(
                FormularioArchivoResultado(nombre: nombre),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Por favor, introduce un nombre de archivo',
                  ),
                ),
              );
            }
          },
          child: const Text('Guardar'),
        ),
      ],
    );
>>>>>>> 988a545 (Solo faltan graficos)
  }
}
