<<<<<<< HEAD
import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  bool _esModoOscuro = false;

  bool get esModoOscuro => _esModoOscuro;

  void alternarTema(bool valor) {
    _esModoOscuro = valor;
    notifyListeners();
  }
}
=======

import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ThemeProvider extends ChangeNotifier {
  bool _modoOscuro = false;

  bool get modoOscuro => _modoOscuro;

  ThemeMode get themeMode =>
      _modoOscuro ? ThemeMode.dark : ThemeMode.light;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> cargarPreferencia() async {
    final usuario = _auth.currentUser;

    if (usuario == null || usuario.isAnonymous) {
      _modoOscuro = false;
      notifyListeners();
      return;
    }

    try {
      final documento = await _firestore
          .collection('usuarios')
          .doc(usuario.uid)
          .get();

      // Comprobar que el usuario no haya cambiado durante la consulta
      if (_auth.currentUser?.uid != usuario.uid) return;

      final datos = documento.data();

      if (datos != null && datos.containsKey('modoOscuro')) {
        _modoOscuro = datos['modoOscuro'] as bool;
        debugPrint('Error al guardar la preferencia del tema: $_modoOscuro');
      } else {
        // Preferencia inicial: modo claro
        _modoOscuro = false;

        await _firestore
            .collection('usuarios')
            .doc(usuario.uid)
            .set({
          'modoOscuro': false,
        }, SetOptions(merge: true));
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error al cargar la preferencia del tema: $e');
      _modoOscuro = false;
      notifyListeners();
    }
  }

  Future<void> cambiarTema(bool valor) async {
    _modoOscuro = valor;
    notifyListeners();

    final usuario = _auth.currentUser;

    if (usuario == null || usuario.isAnonymous) return;

    try {
      await _firestore
          .collection('usuarios')
          .doc(usuario.uid)
          .set({
        'modoOscuro': valor,
      }, SetOptions(merge: true));
      debugPrint('Error al guardar la preferencia del tema: $valor');
    } catch (e) {
      debugPrint('Error al guardar la preferencia del tema: $e');
    }
  }
}
>>>>>>> 988a545 (Solo faltan graficos)
