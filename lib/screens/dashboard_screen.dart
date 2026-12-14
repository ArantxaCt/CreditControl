import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'tarjetas_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> _cerrarSesion() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final usuario = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CreditControl'),
        backgroundColor: const Color(0xFF6750A4),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Mi resumen financiero',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Usuario: ${usuario?.email ?? "Sin identificar"}',
            ),

            const SizedBox(height: 25),

            _tarjetaResumen(
              'Total de compras',
              '\$0.00',
              Icons.shopping_cart,
              Colors.blue,
            ),

            _tarjetaResumen(
              'Total pagado',
              '\$0.00',
              Icons.check_circle,
              Colors.green,
            ),

            _tarjetaResumen(
              'Saldo pendiente',
              '\$0.00',
              Icons.account_balance_wallet,
              Colors.orange,
            ),

            const SizedBox(height: 25),

            const Text(
              'Mis operaciones',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            _botonOperacion(
              Icons.credit_card,
              'Mis tarjetas',
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TarjetasScreen(),
                  ),
                );
              },
            ),

            _botonOperacion(
              Icons.add_shopping_cart,
              'Registrar compra',
              () {},
            ),

            _botonOperacion(
              Icons.payments,
              'Registrar pago',
              () {},
            ),

            _botonOperacion(
              Icons.bar_chart,
              'Reportes',
              () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaResumen(
    String titulo,
    String monto,
    IconData icono,
    Color color,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        leading: Icon(icono, color: color, size: 35),
        title: Text(titulo),
        subtitle: Text(
          monto,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _botonOperacion(
    IconData icono,
    String titulo,
    VoidCallback accion,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icono),
        title: Text(titulo),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: accion,
      ),
    );
  }
}