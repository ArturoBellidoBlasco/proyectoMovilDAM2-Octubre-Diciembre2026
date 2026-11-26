<<<<<<< HEAD
import 'package:app_movil_tfg_v1/provider/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AjustesScreen extends StatefulWidget {
  final String usuario;
  const new({super.key, required this.usuario});
=======

import 'package:app_movil_tfg_v1/provider/theme_provider.dart';
import 'package:app_movil_tfg_v1/services/auth_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AjustesScreen extends StatefulWidget {
  const AjustesScreen({super.key});
>>>>>>> 988a545 (Solo faltan graficos)

  @override
  State<AjustesScreen> createState() => _AjustesScreenState();
}

class _AjustesScreenState extends State<AjustesScreen> {
<<<<<<< HEAD
  bool _esActivo = false;

  @override
  Widget build(BuildContext context) {
    final usuario = ModalRoute.of(context)!.settings.arguments as String;
    //TODO: Sacar el usuario del firebase

    final providerTema = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        //elevation: 2,
        //backgroundColor: const Color.fromARGB(255, 247, 168, 168),
        title: const Text("Ajustes"),
        centerTitle: true,
=======
  final _authService = AuthService();

  bool _cerrandoSesion = false;

  Future<void> _cerrarSesion() async {
    if (_cerrandoSesion) return;

    setState(() => _cerrandoSesion = true);

    try {
      await _authService.cerrarSesion();

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        'login',
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al cerrar sesión: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _cerrandoSesion = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Escucha los cambios del tema
    final providerTema = context.watch<ThemeProvider>();

    final usuario = _authService.currentUser;

    final esAnonimo = usuario?.isAnonymous ?? false;

    final nombreUsuario = usuario == null
        ? 'Sin sesión'
        : esAnonimo
            ? 'Anonimo'
            : usuario.email ?? 'Sin correo';

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajustes"),
        centerTitle: true,
        automaticallyImplyLeading: false,
>>>>>>> 988a545 (Solo faltan graficos)
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
<<<<<<< HEAD
          crossAxisAlignment: .start,
          children: [
            SwitchListTile.adaptive(
              title: Text("Cambiar a tema claro/oscuro"),
              secondary: const Icon(Icons.wb_sunny_rounded),
              //TODO: Guardar el valor del switch en la conf de usuario
              value: _esActivo,
              onChanged: (bool nuevoValor) {
                setState(() {
                  _esActivo = nuevoValor;
                  providerTema.alternarTema(nuevoValor);
                });
              },
            ),
=======
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile.adaptive(
              title: const Text("Cambiar a tema claro/oscuro"),
              secondary: const Icon(Icons.wb_sunny_rounded),
              value: providerTema.modoOscuro,
              onChanged: (bool nuevoValor) {
                context.read<ThemeProvider>().cambiarTema(nuevoValor);
              },
            ),

>>>>>>> 988a545 (Solo faltan graficos)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                spacing: 12,
                children: [
<<<<<<< HEAD
                  Icon(Icons.person),
                  Text(
                    "Usuario registrado: $usuario",
                    style: TextStyle(fontSize: 16),
=======
                  const Icon(Icons.person),
                  Text(
                    esAnonimo
                        ? "Usuario invitado:"
                        : "Usuario registrado:",
                    style: const TextStyle(fontSize: 16),
                  ),
                  Expanded(
                    child: Text(
                      nombreUsuario,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
>>>>>>> 988a545 (Solo faltan graficos)
                  ),
                ],
              ),
            ),
<<<<<<< HEAD
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextButton.icon(
                onPressed: () {
                  //TODO: Cerrar sesion
                  Navigator.pop(context);
                  Navigator.pushNamed(context, 'login');
                },
                icon: Icon(Icons.logout),
                label: Text(" Cerrar Sesión"),
                style: TextButton.styleFrom(
                 //backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.red,
                  iconSize: 20,
                  textStyle: TextStyle(fontSize: 16),
                ),
              ),
            ),
            SizedBox(height: 200),
            if (widget.usuario != "Invitado")(Center(
              child: TextButton.icon(
                onPressed: () {
                  //TODO: Generar graficos con los datos del firebase
                  Navigator.pushNamed(context, 'graficos');
                },
                icon: Icon(Icons.add_chart_outlined),
                label: Text("Generar Gráficos"),
                style: TextButton.styleFrom(
                  //backgroundColor: const Color.fromARGB(255, 99, 206, 255),
                  //foregroundColor: Colors.black,
                  iconSize: 30,
                  padding: EdgeInsets.all(12),
                  textStyle: TextStyle(fontSize: 24),
                ),
              ),
            ))
=======

            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextButton.icon(
                onPressed: _cerrandoSesion ? null : _cerrarSesion,
                icon: const Icon(Icons.logout),
                label: Text(
                  _cerrandoSesion
                      ? "Cerrando sesión..."
                      : "Cerrar Sesión",
                ),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red,
                  iconSize: 20,
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 200),

            if (_authService.esUsuarioRegistrado)
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, 'graficos');
                  },
                  icon: const Icon(Icons.add_chart_outlined),
                  label: const Text("Generar Gráficos"),
                  style: TextButton.styleFrom(
                    iconSize: 30,
                    padding: const EdgeInsets.all(12),
                    textStyle: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
>>>>>>> 988a545 (Solo faltan graficos)
          ],
        ),
      ),
    );
  }
}
