
import 'package:material_ui/material_ui.dart';

class AlarmaModelo {
  String fecha;
  String tipo;
  String descripcion;
  Duration horaD;

  String hora = "00:00:00";
  String horaString = "00";
  String minutosString = "00";
  String segundosString = "00";

  AlarmaModelo({
    required this.fecha,
    required this.horaD,
    required this.tipo,
    required this.descripcion,
  }) {
    final horaInt = horaD.inHours;
    final minutosInt = horaD.inMinutes.remainder(60);
    final segundosInt = horaD.inSeconds.remainder(60);

    horaString = horaInt.toString().padLeft(2, '0');
    minutosString = minutosInt.toString().padLeft(2, '0');
    segundosString = segundosInt.toString().padLeft(2, '0');

    hora = "$horaString:$minutosString:$segundosString";
  }

  // Convertir datos de Firestore en AlarmaModelo
  factory AlarmaModelo.fromMap(Map<String, dynamic> data) {

    return AlarmaModelo(
      fecha: data['Fecha'].toString(),

      horaD: Duration(
        hours: int.parse(data['Hora'].toString().split(':')[0]),
        minutes: int.parse(data['Hora'].toString().split(':')[1]),
        seconds: int.parse(data['Hora'].toString().split(':')[2]),
      ),

      tipo: data['Tipo'] ?? '',
      descripcion: data['Descripción'] ?? '',
    );
  }

  Color get colorTarjeta {
    switch (tipo) {
      case 'Entrada':
        return const Color.fromARGB(255, 248, 82, 70);
      case 'Salida':
        return Colors.green;
      case 'Revisado':
        return Colors.orange;
      default:
        return Colors.white;
    }
  }
}
