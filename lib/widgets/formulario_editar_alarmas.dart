import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

/// MENU POPUP QUE APARECE AL EDITAR UNA ALARMA

//Modelo de datos del formulario
class FormularioEditarAlarmasResultado {
  final Duration hora;
  final String tipo;
  final String descripcion;

  FormularioEditarAlarmasResultado({
    required this.hora,
    required this.tipo,
    required this.descripcion,
  });
}

class PanelFormularioEditarAlarmas {
  static Future<FormularioEditarAlarmasResultado?> mostrar(
    BuildContext context,
    String hora,
    String tipo,
    String desc,
  ) {
    return showDialog<FormularioEditarAlarmasResultado>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _FormularioEditarAlarmasDialog(
        hora: hora,
        tipo: tipo,
        desc: desc,
      ),
    );
  }
}

class _FormularioEditarAlarmasDialog extends StatefulWidget {
  final String hora;
  final String tipo;
  final String desc;

  const _FormularioEditarAlarmasDialog({
    required this.hora,
    required this.tipo,
    required this.desc,
  });

  @override
  State<_FormularioEditarAlarmasDialog> createState() =>
      _FormularioEditarAlarmasDialogState();
}

class _FormularioEditarAlarmasDialogState
    extends State<_FormularioEditarAlarmasDialog> {

  late Duration horaSeleccionada;
  late String tipoSeleccionado;
  late TextEditingController descController;

  //Al abrir el panel se cargan los datos que ya tenia la alarma que se va a editar
  @override
  void initState() {
    super.initState();

    final partes = widget.hora.split(':');

    horaSeleccionada = Duration(
      hours: int.parse(partes[0]),
      minutes: int.parse(partes[1]),
      seconds: int.parse(partes[2]),
    );

    tipoSeleccionado =
        widget.tipo.isNotEmpty ? widget.tipo : 'Entrada';

    descController = TextEditingController(text: widget.desc);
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
        'Actualizar Alarma',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: MediaQuery.sizeOf(context).width * 0.9,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(//Seleccion de hora
                height: 150,
                child: CupertinoTimerPicker(
                  mode: CupertinoTimerPickerMode.hms,
                  initialTimerDuration: horaSeleccionada,
                  onTimerDurationChanged: (newDuration) {
                    setState(() {
                      horaSeleccionada = newDuration;
                    });
                  },
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Tipo:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              //Menú de selección de tipo
              DropdownButtonFormField<String>(
                initialValue: tipoSeleccionado,
                hint: const Text('Selecciona una opción'),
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
              //Campo de texto para editar la descripcion
              TextField(
                controller: descController,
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
        TextButton(//Boton cancelar
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(//Boton guardar
          onPressed: () {
            final descripcion = descController.text.trim();

            if (descripcion.isNotEmpty) {
              Navigator.of(context).pop(
                FormularioEditarAlarmasResultado(
                  hora: horaSeleccionada,
                  tipo: tipoSeleccionado,
                  descripcion: descripcion,
                ),
              );
            } else {//En caso de que la descripción esté vacia se muestra un mensaje
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Por favor, introduce una descripción',
                  ),
                ),
              );
            }
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
