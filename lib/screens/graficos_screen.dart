import 'package:app_movil_tfg_v1/screens/screens.dart';
import 'package:material_ui/material_ui.dart';

///Pantalla intermedia para crear el botombar

class GraficosScreen extends StatefulWidget {
  const GraficosScreen({super.key});

  @override
  State<GraficosScreen> createState() => _GraficosScreenState();
}

class _GraficosScreenState extends State<GraficosScreen> {
  int _selectedIndex = 0;

 
  final List<Widget> _screens = [
    const GraficoDiarioScreen(),
    const GraficoSemanalScreen(),
    const GraficoMensualScreen(),
    const GraficoAnualScreen(),
    const GraficoTotalScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold( 
      appBar: AppBar(title: Text("Gráficos"), centerTitle: true),
      body: _screens[_selectedIndex], 
      bottomNavigationBar: BottomNavigationBar(
        type: .fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Diario',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Semanal',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Mensual',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Anual',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Total',
          ),
        ],
      ),
    );
  }
}


