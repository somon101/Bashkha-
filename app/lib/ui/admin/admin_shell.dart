import 'package:material_ui/material_ui.dart';

import '../buyer/buyer_shell.dart' show BottomNav;
import '../buyer/tabs.dart' show ProfileBody;
import 'admin_orders.dart';
import 'admin_products.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: tab, children: [
          AdminOrders(onProducts: () => setState(() => tab = 1)),
          const AdminProducts(),
          const ProfileBody(title: 'Администратор', sub: 'Магазин «Башха»'),
        ]),
      bottomNavigationBar: SafeArea(
            top: false,
            child: BottomNav(
              tab: tab,
              onTap: (i) => setState(() => tab = i),
              items: const [
                (Icons.receipt_long_rounded, 'Заказы'),
                (Icons.inventory_2_rounded, 'Товары'),
                (Icons.person_rounded, 'Профиль'),
              ],
            ),
          ),
    );
  }
}
