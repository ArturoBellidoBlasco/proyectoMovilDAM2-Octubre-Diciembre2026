<<<<<<< HEAD
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const new({super.key});
=======

import 'dart:math';

import 'package:app_movil_tfg_v1/services/auth_service.dart';
import 'package:app_movil_tfg_v1/provider/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
>>>>>>> 988a545 (Solo faltan graficos)

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  final _formkey = GlobalKey<FormState>();

<<<<<<< HEAD
=======
  final _authService = AuthService();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }

  Future<bool> _signIn() async {
    if (!_formkey.currentState!.validate()) return false;

    setState(() => _isLoading = true);

    try {
      await _authService.iniciarSesion(
        email: _emailController.text.trim(),
        password: _passController.text,
      );

      // Recuperar la preferencia del usuario registrado
      await context.read<ThemeProvider>().cargarPreferencia();

      return true;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al iniciar sesión: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }

      return false;
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<bool> _signInAnonymous() async {
    setState(() => _isLoading = true);

    try {
      await _authService.iniciarSesionAnonima();

      // Los usuarios invitados utilizan el modo claro
      await context.read<ThemeProvider>().cargarPreferencia();

      return true;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al iniciar sesión: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }

      return false;
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

>>>>>>> 988a545 (Solo faltan graficos)
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
<<<<<<< HEAD
              padding: EdgeInsetsGeometry.only(top: 70),
              child: Text("INICIO DE SESIÓN", style: TextStyle(fontSize: 36)),
            ),
            SizedBox(height: 30),
            Padding(
              padding: EdgeInsets.only(left: 20, right: 20),
=======
              padding: const EdgeInsets.only(top: 70),
              child: const Text(
                "INICIO DE SESIÓN",
                style: TextStyle(fontSize: 36),
              ),
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
>>>>>>> 988a545 (Solo faltan graficos)
              child: Form(
                key: _formkey,
                child: Column(
                  children: [
                    Container(
<<<<<<< HEAD
                      padding: EdgeInsets.symmetric(
=======
                      padding: const EdgeInsets.symmetric(
>>>>>>> 988a545 (Solo faltan graficos)
                        vertical: 2.0,
                        horizontal: 30.0,
                      ),
                      decoration: BoxDecoration(
<<<<<<< HEAD
                        color: Color(0xFFEDf0f8),
=======
                        color: const Color(0xFFEDF0F8),
>>>>>>> 988a545 (Solo faltan graficos)
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: TextFormField(
                        controller: _emailController,
<<<<<<< HEAD
                        decoration: InputDecoration(
=======
                        style: const TextStyle(color: Colors.black),
                        decoration: const InputDecoration(
>>>>>>> 988a545 (Solo faltan graficos)
                          border: InputBorder.none,
                          hintText: "Email",
                          hintStyle: TextStyle(
                            color: Color(0xFFB2B7BF),
                            fontSize: 18,
                          ),
                        ),
<<<<<<< HEAD
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor  ingresa un correo';
=======
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingresa un correo';
>>>>>>> 988a545 (Solo faltan graficos)
                          }
                          if (!value.contains('@')) {
                            return 'Ingresa un email válido';
                          }
                          return null;
                        },
                      ),
                    ),
<<<<<<< HEAD
                    SizedBox(height: 30),
                    Container(
                      padding: EdgeInsets.symmetric(
=======
                    const SizedBox(height: 30),
                    Container(
                      padding: const EdgeInsets.symmetric(
>>>>>>> 988a545 (Solo faltan graficos)
                        vertical: 2.0,
                        horizontal: 30.0,
                      ),
                      decoration: BoxDecoration(
<<<<<<< HEAD
                        color: Color(0xFFEDf0f8),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: TextFormField(
                        obscureText: true,
                        controller: _passController,
                        decoration: InputDecoration(
=======
                        color: const Color(0xFFEDF0F8),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: TextFormField(
                        controller: _passController,
                        style: const TextStyle(color: Colors.black),
                        decoration: const InputDecoration(
>>>>>>> 988a545 (Solo faltan graficos)
                          border: InputBorder.none,
                          hintText: "Contraseña",
                          hintStyle: TextStyle(
                            color: Color(0xFFB2B7BF),
                            fontSize: 18,
                          ),
                        ),
<<<<<<< HEAD
=======
                        obscureText: true,
>>>>>>> 988a545 (Solo faltan graficos)
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingresa una contraseña';
                          }
                          if (value.length < 6) {
                            return 'La contraseña debe tener al menos 6 caracteres';
                          }
                          return null;
                        },
                      ),
                    ),
<<<<<<< HEAD
                    SizedBox(height: 30),
                    GestureDetector(
                      onTap: () {}, //_isLoading ? null : _signIn,
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        padding: EdgeInsets.symmetric(
=======
                    const SizedBox(height: 30),
                    GestureDetector(
                      onTap: () async {
                        if (_isLoading) return;

                        final correcto = await _signIn();

                        if (!correcto || !mounted) return;

                        debugPrint('Error al guardar la preferencia del tema: $e');
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          'inicio',
                          (route) => false,
                        );
                      },
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        padding: const EdgeInsets.symmetric(
>>>>>>> 988a545 (Solo faltan graficos)
                          vertical: 13,
                          horizontal: 30,
                        ),
                        decoration: BoxDecoration(
<<<<<<< HEAD
                          color: Color(0xFF273671),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Center(
=======
                          color: const Color(0xFF273671),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Center(
>>>>>>> 988a545 (Solo faltan graficos)
                          child: Text(
                            "Iniciar sesión con Firebase",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
<<<<<<< HEAD
                              fontWeight: .w500,
=======
                              fontWeight: FontWeight.w500,
>>>>>>> 988a545 (Solo faltan graficos)
                            ),
                          ),
                        ),
                      ),
                    ),
<<<<<<< HEAD
                    SizedBox(height: 20),
                    GestureDetector(
                      onTap: () {},
                      child: Text(
                        '¿Contraseña olvidada?',
                        style: TextStyle(
                          color: Color(0xFF8c8e98),
                          fontSize: 18,
                          fontWeight: .w500,
                        ),
                      ),
                    ),
                    SizedBox(height: 30),
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, 'inicio', arguments: "Invitado");
                        
                      }, //_isLoading ? null : _signIn,
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        padding: EdgeInsets.symmetric(
=======

                    const SizedBox(height: 30),

                    GestureDetector(
                      onTap: () async {
                        if (_isLoading) return;

                        final correcto = await _signInAnonymous();

                        if (!correcto || !mounted) return;

                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          'inicio',
                          (route) => false,
                        );
                      },
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        padding: const EdgeInsets.symmetric(
>>>>>>> 988a545 (Solo faltan graficos)
                          vertical: 13,
                          horizontal: 30,
                        ),
                        decoration: BoxDecoration(
<<<<<<< HEAD
                          color: Color(0xFF273671),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Center(
                          child: Text(
                            "Iniciar sesión como invitado",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: .w500,
=======
                          color: const Color(0xFF273671),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Center(
                          child: Text(
                            "Iniciar sesión como Invitado",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
>>>>>>> 988a545 (Solo faltan graficos)
                            ),
                          ),
                        ),
                      ),
                    ),
<<<<<<< HEAD
                    /*SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: .center,
                      children: [
                        Text(
                          '¿Aún no tienes cuenta?',
                          style: TextStyle(
                            color: Color(0xFF8c8e98),
                            fontSize: 16,
                            fontWeight: .w500,
                          ),
                        ),
                        SizedBox(width: 5),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(context, 'register');
                          },
                          child: Text(
                            'Registrar Usuario',
                            style: TextStyle(
                              color: Color(0xFF273671),
                              fontSize: 18,
                              fontWeight: .w500,
                            ),
                          ),
                        ),
                      ],
                    ),*/
=======
>>>>>>> 988a545 (Solo faltan graficos)
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
