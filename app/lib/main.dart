import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'store.dart';
import 'theme.dart';
import 'ui/admin/admin_shell.dart';
import 'ui/buyer/buyer_shell.dart';
import 'ui/kit.dart';
import 'ui/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final store = await Store.load();
  runApp(BashkhaApp(store: store));
}

class BashkhaApp extends StatelessWidget {
  final Store store;
  const BashkhaApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) => StoreScope(
        store: store,
        child: MaterialApp(
          title: 'Башха',
          debugShowCheckedModeBanner: false,
          theme: themeFor(Pal.light),
          home: const RoleGate(),
        ),
      );
}

/// Кто вошёл, тот экран и видит.
class RoleGate extends StatelessWidget {
  const RoleGate({super.key});
  @override
  Widget build(BuildContext context) => switch (context.store.role) {
        Role.buyer => const BuyerShell(key: ValueKey('buyer')),
        Role.admin => const AdminShell(key: ValueKey('admin')),
        null => const LoginScreen(),
      };
}
