import 'package:app_movil_tfg_v1/provider/theme_provider.dart';
import 'package:app_movil_tfg_v1/services/auth_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AjustesScreen extends StatefulWidget {
  const AjustesScreen({super.key});

  @override
  State<AjustesScreen> createState() => _AjustesScreenState();
}

class _AjustesScreenState extends State<AjustesScreen> {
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
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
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
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                spacing: 12,
                children: [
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
                  ),
                ],
              ),
            ),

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
          ],
        ),
      ),
    );
  }
}
