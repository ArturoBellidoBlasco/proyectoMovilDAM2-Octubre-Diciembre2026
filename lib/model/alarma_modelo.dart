<<<<<<< HEAD
import 'package:flutter/material.dart';
=======

import 'package:material_ui/material_ui.dart';
>>>>>>> 988a545 (Solo faltan graficos)

class AlarmaModelo {
  String fecha;
  String tipo;
  String descripcion;
<<<<<<< HEAD

  Duration _hora = Duration.zero;


  String horaString = "00";
  String minutosString = "00";
  String segundosString = "00";
  String horaTotal = "00:00:00";

  
  AlarmaModelo({
    required this.fecha,
    required Duration hora, 
    required this.tipo,
    required this.descripcion,
  }) {
    
    this.hora = hora;
  }

  
  Duration get hora => _hora;

  
  set hora(Duration nuevoResultado) {
    _hora = nuevoResultado;

   
    int horaInt = nuevoResultado.inHours;
    if (horaInt < 10) {
      horaString = "0$horaInt";
    } else {
      horaString = horaInt.toString();
    }

    int minutosInt = nuevoResultado.inMinutes.remainder(60);
    if (minutosInt < 10) {
      minutosString = "0$minutosInt";
    } else {
      minutosString = minutosInt.toString();
    }

    int segundosInt = nuevoResultado.inSeconds.remainder(60);
    if (segundosInt < 10) {
      segundosString = "0$segundosInt";
    } else {
      segundosString = segundosInt.toString();
    }


    horaTotal = "$horaString:$minutosString:$segundosString";
=======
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
>>>>>>> 988a545 (Solo faltan graficos)
  }

  Color get colorTarjeta {
    switch (tipo) {
      case 'Entrada':
<<<<<<< HEAD
        return Colors.red;
=======
        return const Color.fromARGB(255, 248, 82, 70);
>>>>>>> 988a545 (Solo faltan graficos)
      case 'Salida':
        return Colors.green;
      case 'Revisado':
        return Colors.orange;
      default:
        return Colors.white;
    }
  }
}
