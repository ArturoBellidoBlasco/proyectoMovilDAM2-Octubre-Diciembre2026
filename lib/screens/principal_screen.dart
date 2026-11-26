<<<<<<< HEAD
import 'package:app_movil_tfg_v1/screens/screens.dart';
import 'package:flutter/material.dart'; 
=======

import 'package:app_movil_tfg_v1/screens/screens.dart';
import 'package:app_movil_tfg_v1/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
>>>>>>> 988a545 (Solo faltan graficos)

class PrincipalScreen extends StatefulWidget {
  const PrincipalScreen({super.key});

  @override
  State<PrincipalScreen> createState() => _PrincipalScreenState();
}

class _PrincipalScreenState extends State<PrincipalScreen> {
<<<<<<< HEAD
=======
  final _authService = AuthService();

>>>>>>> 988a545 (Solo faltan graficos)
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    final usuario = ModalRoute.of(context)!.settings.arguments as String;
    final List<Map<String, dynamic>> menuOptions = [
      {
        'screen': ListaArchivosScreen(usuario: usuario),
        'item': const BottomNavigationBarItem(
          icon: Icon(Icons.folder),
          label: 'Archivos',
        ),
        'visibleParaInvitado': true,
      },
      {
        'screen': CrearArchivoScreen(usuario: usuario), 
        'item': const BottomNavigationBarItem(
          icon: Icon(Icons.add_circle_outline_rounded),
          label: 'Nuevo Archivo',
        ),
        'visibleParaInvitado': false, 
      },
      {
        'screen': AjustesScreen(usuario: usuario),
        'item': const BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          label: 'Ajustes',
        ),
        'visibleParaInvitado': true,
      },
    ];

    final opcionesFiltradas = menuOptions.where((opcion) {
      if (usuario == "Invitado") {
        return opcion['visibleParaInvitado'] == true;
      }
      
      return true; 
    }).toList();

   
    if (_selectedIndex >= opcionesFiltradas.length) {
      _selectedIndex = 0;
    }

    final List<Widget> screens = opcionesFiltradas.map((e) => e['screen'] as Widget).toList();
    final List<BottomNavigationBarItem> items = opcionesFiltradas.map((e) => e['item'] as BottomNavigationBarItem).toList();

    return Scaffold( 
      body: screens[_selectedIndex], 
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: items,
      ),
=======
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, snapshot) {

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final usuario = snapshot.data;

        // Si no hay sesión, volver al login
        if (usuario == null) {
          return const LoginScreen();
        }

        final esAnonimo = usuario.isAnonymous;

        final List<Map<String, dynamic>> menuOptions = [
          {
            'screen': const ListaArchivosScreen(),
            'item': const BottomNavigationBarItem(
              icon: Icon(Icons.folder),
              label: 'Archivos',
            ),
            'visibleParaInvitado': true,
          },
          {
            'screen': const CrearArchivoScreen(),
            'item': const BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline_rounded),
              label: 'Nuevo Archivo',
            ),
            'visibleParaInvitado': false,
          },
          {
            'screen': const AjustesScreen(),
            'item': const BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Ajustes',
            ),
            'visibleParaInvitado': true,
          },
        ];

        // Los invitados solo ven las opciones permitidas.
        // Los registrados pueden ver todas.
        final opcionesFiltradas = menuOptions.where((opcion) {
          return !esAnonimo ||
              opcion['visibleParaInvitado'] == true;
        }).toList();

        final screens = opcionesFiltradas
            .map((e) => e['screen'] as Widget)
            .toList();

        final items = opcionesFiltradas
            .map((e) => e['item'] as BottomNavigationBarItem)
            .toList();

        final selectedIndex = _selectedIndex < screens.length
            ? _selectedIndex
            : 0;

        return Scaffold(
          body: screens[selectedIndex],
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: selectedIndex,
            onTap: _onItemTapped,
            items: items,
          ),
        );
      },
>>>>>>> 988a545 (Solo faltan graficos)
    );
  }
}
