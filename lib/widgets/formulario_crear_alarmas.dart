<<<<<<< HEAD
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class FormularioCrearAlarmasResultado {
=======

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

class FormularioCrearAlarmas {
>>>>>>> 988a545 (Solo faltan graficos)
  final DateTime fecha;
  final Duration hora;
  final String tipo;
  final String descripcion;

<<<<<<< HEAD
  FormularioCrearAlarmasResultado({
=======
  FormularioCrearAlarmas({
>>>>>>> 988a545 (Solo faltan graficos)
    required this.fecha,
    required this.hora,
    required this.tipo,
    required this.descripcion,
  });
}

class PanelFormularioCrearAlarmas {
<<<<<<< HEAD
  static Future<FormularioCrearAlarmasResultado?> mostrar(
    BuildContext context,
  ) async {
    final ahora = TimeOfDay.now();
    Duration horaDuration = Duration(
      hours: ahora.hour,
      minutes: ahora.minute,
      seconds: 0,
    );

    // Variables de estado del diálogo
    DateTime fechaSeleccionada = DateTime.now();
    Duration horaSeleccionada = horaDuration;
    String tipoSeleccionado = 'Entrada';
    final TextEditingController descController = TextEditingController();

    final FormularioCrearAlarmasResultado?
    resultado = await showDialog<FormularioCrearAlarmasResultado>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Crear Alarma',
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
                        'Fecha:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_today),
                        label: Text(
                          "${fechaSeleccionada.day}/${fechaSeleccionada.month}/${fechaSeleccionada.year}",
                        ),
                        onPressed: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: fechaSeleccionada,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setDialogState(() {
                              fechaSeleccionada = picked;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        'Hora:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 130,
                        child: CupertinoTimerPicker(
                          mode: CupertinoTimerPickerMode.hms,
                          initialTimerDuration: horaDuration,
                          onTimerDurationChanged: (Duration newDuration) {
                            horaSeleccionada = newDuration;
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        'Tipo:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      DropdownButtonFormField<String>(
                        // ignore: deprecated_member_use
                        value: tipoSeleccionado,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Entrada',
                            child: Text('Entrada'),
                          ),
                          DropdownMenuItem(
                            value: 'Salida',
                            child: Text('Salida'),
                          ),
                          DropdownMenuItem(
                            value: 'Revisado',
                            child: Text('Revisado'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => tipoSeleccionado = value);
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        'Descripción:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      TextField(
                        controller: descController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Añade una descripción...',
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
                    if (descController.text.trim().isNotEmpty) {
                      Navigator.of(context).pop(
                        FormularioCrearAlarmasResultado(
                          fecha: fechaSeleccionada,
                          hora: horaSeleccionada,
                          tipo: tipoSeleccionado,
                          descripcion: descController.text.trim(),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Por favor, introduce una descripción'),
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

    descController.dispose();
    return resultado;
=======
  static Future<FormularioCrearAlarmas?> mostrar(
    BuildContext context,
  ) {
    return showDialog<FormularioCrearAlarmas>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return const _FormularioCrearAlarmasDialog();
      },
    );
  }
}

class _FormularioCrearAlarmasDialog extends StatefulWidget {
  const _FormularioCrearAlarmasDialog();

  @override
  State<_FormularioCrearAlarmasDialog> createState() =>
      _FormularioCrearAlarmasDialogState();
}

class _FormularioCrearAlarmasDialogState
    extends State<_FormularioCrearAlarmasDialog> {

  late TextEditingController descController;

  late DateTime fechaSeleccionada;
  late Duration horaSeleccionada;

  String tipoSeleccionado = 'Entrada';

  @override
  void initState() {
    super.initState();

    descController = TextEditingController();

    fechaSeleccionada = DateTime.now();

    final ahora = TimeOfDay.now();

    horaSeleccionada = Duration(
      hours: ahora.hour,
      minutes: ahora.minute,
    );
  }

  @override
  void dispose() {
    descController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Crear Alarma',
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
                'Fecha:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 4),

              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  "${fechaSeleccionada.day}/"
                  "${fechaSeleccionada.month}/"
                  "${fechaSeleccionada.year}",
                ),

                onPressed: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: fechaSeleccionada,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );

                  if (picked != null && mounted) {
                    setState(() {
                      fechaSeleccionada = picked;
                    });
                  }
                },
              ),

              const SizedBox(height: 16),

              const Text(
                'Hora:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 4),

              SizedBox(
                height: 130,
                child: CupertinoTimerPicker(
                  mode: CupertinoTimerPickerMode.hms,
                  initialTimerDuration: horaSeleccionada,
                  onTimerDurationChanged: (Duration nuevaHora) {
                    horaSeleccionada = nuevaHora;
                  },
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Tipo:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 4),

              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: tipoSeleccionado,

                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),

                items: const [
                  DropdownMenuItem(
                    value: 'Entrada',
                    child: Text('Entrada'),
                  ),
                  DropdownMenuItem(
                    value: 'Salida',
                    child: Text('Salida'),
                  ),
                  DropdownMenuItem(
                    value: 'Revisado',
                    child: Text('Revisado'),
                  ),
                ],

                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      tipoSeleccionado = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 16),

              const Text(
                'Descripción:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 4),

              TextField(
                controller: descController,
                maxLines: 2,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Añade una descripción...',
                ),
              ),
            ],
          ),
        ),
      ),

      actions: [

        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancelar'),
        ),

        FilledButton(
          onPressed: guardarFormulario,
          child: const Text('Guardar'),
        ),
      ],
    );
  }

  void guardarFormulario() {
    if (descController.text.trim().isNotEmpty) {

      final resultado = FormularioCrearAlarmas(
        fecha: fechaSeleccionada,
        hora: horaSeleccionada,
        tipo: tipoSeleccionado,
        descripcion: descController.text.trim(),
      );

      Navigator.of(context).pop(resultado);

    } else {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Por favor, introduce una descripción',
          ),
        ),
      );
    }
>>>>>>> 988a545 (Solo faltan graficos)
  }
}
