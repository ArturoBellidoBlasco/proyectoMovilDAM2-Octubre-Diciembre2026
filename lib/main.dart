<<<<<<< HEAD
import 'package:app_movil_tfg_v1/provider/theme_provider.dart';
import 'package:app_movil_tfg_v1/screens/screens.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
=======
import 'package:app_movil_tfg_v1/firebase_options.dart';
import 'package:app_movil_tfg_v1/provider/theme_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'screens/screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

>>>>>>> 988a545 (Solo faltan graficos)
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

<<<<<<< HEAD
  @override
  Widget build(BuildContext context) {
    final providerTema = Provider.of<ThemeProvider>(context);
=======
  /*static ThemeData _buildTheme(Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: brightness,
      ),
    );
  }*/

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<ThemeProvider, ThemeMode>(
      (provider) => provider.themeMode,
    );
>>>>>>> 988a545 (Solo faltan graficos)

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Visualización de Alarmas Prensa',
      routes: {
        '/': (context) => const LoginScreen(),
<<<<<<< HEAD
        'inicio':(context) => const PrincipalScreen(),
        'alarmas': (context) => const AlarmasScreen(),
        'graficos': (context) => const GraficosScreen(),
        'login': (context) => const LoginScreen(),
      },
=======
        'login': (context) => const LoginScreen(),
        'inicio': (context) => const PrincipalScreen(),
        'alarmas': (context) => const AlarmasScreen(),
        'graficos': (context) => const GraficosScreen(),
      },

>>>>>>> 988a545 (Solo faltan graficos)
      theme: ThemeData(
        useMaterial3: true,

        //Paleta de colores base de la app
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueAccent,
          primary: Colors.blueAccent,
          secondary: Colors.amber,
        ),

        //Estilo global de las AppBars
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
          elevation: 2,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        //Estilo global de los Textos
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          bodyLarge: TextStyle(fontSize: 16, color: Colors.black87),
          bodyMedium: TextStyle(fontSize: 14, color: Colors.black54),
        ),

        //Estilo de los TextButton y ElevatedButton
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Colors.blueAccent,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            textStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),

        //Estilo de las barras de navegación inferiores
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: Colors.blueAccent,
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ),

        //Estilo de las BottomAppBar
        bottomAppBarTheme: BottomAppBarThemeData(
          color: Colors.blueAccent,
          elevation: 2,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        // Paleta de colores base de la app para modo oscuro
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueAccent,
          brightness: Brightness.dark,
          primary: Colors.blueAccent,
          secondary: Colors.amber,
        ),

        // Estilo global de las AppBars en modo oscuro
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E1E1E),
          foregroundColor: Colors.white,
          elevation: 2,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        // Estilo global de los Textos
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          bodyLarge: TextStyle(fontSize: 16, color: Colors.white70),
          bodyMedium: TextStyle(fontSize: 14, color: Colors.white60),
        ),

        // Estilo de los TextButton y ElevatedButton en modo oscuro
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Colors.lightBlueAccent,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            textStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),

        // Estilo de las barras de navegación inferiores
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF121212),
          indicatorColor: Colors.blueAccent,
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),

        // Estilo de las BottomAppBar
        bottomAppBarTheme: const BottomAppBarThemeData(
          color: Color(0xFF1E1E1E),
          elevation: 2,
        ),
      ),
<<<<<<< HEAD
      themeMode: providerTema.esModoOscuro ? ThemeMode.dark : ThemeMode.light,    
=======
      themeMode: themeMode,
>>>>>>> 988a545 (Solo faltan graficos)
    );
  }
}
